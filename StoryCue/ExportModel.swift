import Foundation
import Observation

/// Drives one export screen over S3's `Exporter` (S2b spec §5). The export path never
/// deletes a segment; this model only ever discards the temp directory of its own result.
@MainActor
@Observable
final class ExportModel {
    enum Phase: Equatable {
        case choosing
        case running(done: Int, total: Int)
        case sharing(ExportResult)          // share sheet up; files in result.files
        case finished(String)               // summary copy
        case failed(String)                 // ExportFailure.userMessage
    }

    private(set) var phase: Phase = .choosing
    var unit: ExportUnit = .perClip
    let sessionID: UUID
    /// Where the last export went, so a failed one can be retried with one tap.
    private(set) var lastDestination: ExportDestination?

    private let library: Library
    private let exporter: Exporter
    private var task: Task<Void, Never>?

    init(sessionID: UUID, library: Library, exporter: Exporter) {
        self.sessionID = sessionID
        self.library = library
        self.exporter = exporter
    }

    /// Record exists, deck resolves, the manifest is non-empty, and the library allows it.
    var canExport: Bool {
        guard let record = library.record(id: sessionID),
              record.deck != nil,
              !record.manifest.isEmpty
        else { return false }
        return library.canStartExport(sessionID)
    }

    func start(_ destination: ExportDestination) {
        guard canExport else { return }
        switch phase {
        case .choosing, .finished, .failed:
            break
        case .running, .sharing:
            return
        }
        guard let record = library.record(id: sessionID), let deck = record.deck else { return }

        lastDestination = destination
        library.beginExport(sessionID)
        phase = .running(done: 0, total: 0)

        let exporter = self.exporter
        let unit = self.unit
        let entries = record.manifest
        let sessionDate = record.startedAt
        // Hops can reorder; applyProgress keeps the max and ignores anything outside .running.
        let progress: @Sendable (Int, Int) -> Void = { [weak self] done, total in
            Task { @MainActor in
                guard let self else { return }
                self.applyProgress(done: done, total: total)
            }
        }
        task = Task {
            do {
                let result = try await exporter.export(
                    entries: entries,
                    deck: deck,
                    sessionDate: sessionDate,
                    unit: unit,
                    destination: destination,
                    progress: progress
                )
                self.complete(result, destination: destination)
            } catch {
                self.fail(ExportFailure.from(error))
            }
        }
    }

    func cancel() {
        task?.cancel()
    }

    /// Re-runs a failed export to the same destination. A no-op in any other phase.
    func retry() {
        guard case .failed = phase, let lastDestination else { return }
        start(lastDestination)
    }

    /// Called when the share sheet closes (or the export sheet goes away while sharing).
    /// `completed` is UIKit's verdict: true means the user saved or shared, false means they
    /// cancelled and go back to the choices. `nil` means the sheet went away before UIKit
    /// reported: Apple runs the completion handler after the activity view controller is
    /// dismissed, so the SwiftUI binding (or onDisappear) can flip first. Wait briefly so a
    /// real verdict wins, then treat a still-silent sheet as cancelled.
    /// A no-op unless the phase is `.sharing`, so two callers can't double-discard.
    func shareDismissed(completed: Bool?) async {
        guard case .sharing = phase else { return }
        var verdict = completed
        if verdict == nil {
            try? await Task.sleep(for: .milliseconds(500))
            // Another caller may have settled the phase during the wait.
            guard case .sharing = phase else { return }
            verdict = false
        }
        guard case let .sharing(result) = phase else { return }
        if verdict == true {
            phase = .finished(summary(for: result, destination: .files))
        } else {
            phase = .choosing
        }
        library.endExport(sessionID)
        await exporter.discard(result)
    }

    private func applyProgress(done: Int, total: Int) {
        guard case let .running(seen, _) = phase else { return }
        phase = .running(done: max(seen, done), total: total)
    }

    private func complete(_ result: ExportResult, destination: ExportDestination) {
        task = nil
        switch destination {
        case .files:
            // endExport waits for shareDismissed.
            phase = .sharing(result)
        case .photos:
            phase = .finished(summary(for: result, destination: .photos))
            library.endExport(sessionID)
        }
    }

    private func fail(_ failure: ExportFailure) {
        task = nil
        phase = .failed(failure.userMessage)
        library.endExport(sessionID)
    }

    private func summary(for result: ExportResult, destination: ExportDestination) -> String {
        let count = destination == .photos ? result.savedToPhotosCount : result.files.count
        var text = UICopy.exportDone(destination: destination, count: count)
        if !result.dropped.isEmpty {
            text += " " + UICopy.droppedNote(result.dropped.count)
        }
        if !result.flaggedSegmentIDs.isEmpty {
            text += " " + UICopy.flaggedNote
        }
        return text
    }
}
