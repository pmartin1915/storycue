import XCTest
@testable import StoryCue

final class UICopyTests: XCTestCase {
    func testPausedBannerNonEmptyForEveryShownReason() {
        let allReasons: [SegmentEndReason] = [
            .userPause,
            .userStop,
            .hingeClosed,
            .accessoryWithdrawn,
            .audioInterruption,
            .captureInterruption(.videoDeviceInUseByAnotherClient),
            .sceneResignedActive,
            .sceneBackgrounded,
            .thermalShutdown,
            .runtimeError,
            .mediaServicesReset,
            .directionChanged,
            .segmentCapReached,
            .outputEndedUnexpectedly,
        ]
        XCTAssertEqual(allReasons.count, 14)
        for reason in allReasons where reason != .userPause && reason != .userStop {
            XCTAssertFalse(
                UICopy.pausedBanner(reason).isEmpty,
                "pausedBanner(\(reason)) must be non-empty"
            )
        }
        XCTAssertEqual(UICopy.pausedBanner(.userPause), "")
        XCTAssertEqual(UICopy.pausedBanner(.userStop), "")
    }

    func testReadAloudLineIsExact() {
        // SYNTHESIS-2026-09 Q7, byte for byte.
        XCTAssertEqual(
            UICopy.readAloudLine,
            "I understand this is being recorded, and I am ready to begin."
        )
    }

    func testNoCopyContainsTODO() {
        // The copy table is statics, not introspectable — so scan the one file that may
        // hold user-visible strings.
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // StoryCueTests/
            .deletingLastPathComponent()   // project root
            .appendingPathComponent("StoryCue/UICopy.swift")
        guard let source = try? String(contentsOf: url, encoding: .utf8) else {
            return XCTFail("could not read UICopy.swift at \(url)")
        }
        XCTAssertFalse(source.contains("TODO"), "user-visible copy must not contain TODO")
    }

    func testClipCountPlural() {
        XCTAssertEqual(UICopy.clipCount(1), "1 answer")
        XCTAssertEqual(UICopy.clipCount(2), "2 answers")
    }

    func testExportingPreparingAtZero() {
        XCTAssertEqual(UICopy.exporting(0, 0), "Preparing…")
        XCTAssertEqual(UICopy.exporting(1, 3), "Exporting 1 of 3…")
    }

    func testCompletionTitlePlural() {
        XCTAssertEqual(UICopy.completionTitle(1), "You recorded 1 answer")
        XCTAssertEqual(UICopy.completionTitle(2), "You recorded 2 answers")
        XCTAssertTrue(UICopy.completionBody(1).hasPrefix("It's saved"))
        XCTAssertTrue(UICopy.completionBody(2).hasPrefix("They're saved"))
    }

    /// The UI harness (RecorderHarnessTests) keys on this exact phrase and on the Details prefix.
    /// Unverified until a simulator run.
    func testUnexpectedStopCopyAndDetailsPrefixAreStable() {
        for reason in [SegmentEndReason.runtimeError, .mediaServicesReset, .outputEndedUnexpectedly] {
            XCTAssertTrue(UICopy.pausedBanner(reason).contains("stopped unexpectedly"), "\(reason)")
        }
        XCTAssertEqual(UICopy.captureDetails("start failed"), "Details: start failed")
    }
}
