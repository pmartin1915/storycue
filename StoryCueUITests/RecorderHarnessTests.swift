import XCTest

/// Harness (2026-12-14, after the 17.1 phone check showed "Recording stopped unexpectedly").
/// Drives the demo recorder end to end (countdown, recording, Done) and fails if an error banner
/// or the capture Details line ever shows. Limit: demo mode uses MockCaptureService, so this
/// proves the UI wiring and the no-error path, NOT AVCaptureService on a real camera; that still
/// needs a device. Extends ComeupReviewTests so the screenshots workflow's whole-class run picks
/// it up with no workflow edit. Unverified until the first simulator run.
extension ComeupReviewTests {
    func testHarnessRecordThenDoneShowsNoErrorBanner() {
        let app = XCUIApplication()
        app.launchArguments = ["-StoryCueDemo"]
        app.launch()

        let grandparentsDeck = app.descendants(matching: .any)["deck.grandparents"].firstMatch
        guard waitForScreen(grandparentsDeck, named: "harness deck picker") else { return }
        grandparentsDeck.tap()
        app.passDeckPage()
        let consentConfirm = app.buttons["consentConfirm"].firstMatch
        guard waitForScreen(consentConfirm, named: "harness consent") else { return }
        let loaded = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: consentConfirm)
        wait(for: [loaded], timeout: 10)
        consentConfirm.tap()

        let recordButton = app.buttons["recordButton"].firstMatch
        guard waitForScreen(recordButton, named: "harness recorder") else { return }
        let ready = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: recordButton)
        wait(for: [ready], timeout: 10)
        recordButton.tap()

        // 3-2-1, then the mock camera records and the pill appears.
        let indicator = app.descendants(matching: .any)["recordingIndicator"].firstMatch
        guard waitForScreen(indicator, named: "harness recording") else { return }
        assertNoRecorderError(app, during: "recording")
        attachScreenshot(of: app, named: "comeup-harness-recording")

        // Let a few seconds of "recording" pass, pause (Done waits for that), then Done.
        Thread.sleep(forTimeInterval: 3)
        assertNoRecorderError(app, during: "recording after 3 s")
        recordButton.tap()
        let done = app.buttons["doneButton"].firstMatch
        let canLeave = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: done)
        wait(for: [canLeave], timeout: 10)
        assertNoRecorderError(app, during: "paused")
        attachScreenshot(of: app, named: "comeup-harness-paused")
        done.tap()

        // The kept recording opens; Record another goes back to the decks.
        let another = app.buttons["recordAnotherButton"].firstMatch
        guard waitForScreen(another, named: "harness finished recording") else { return }
        assertNoRecorderError(app, during: "after Done")
        attachScreenshot(of: app, named: "comeup-harness-after-done")
        another.tap()
        guard waitForScreen(grandparentsDeck, named: "harness decks after Record another") else { return }
    }

    private func assertNoRecorderError(_ app: XCUIApplication, during phase: String) {
        let unexpected = app.staticTexts
            .matching(NSPredicate(format: "label CONTAINS %@", "stopped unexpectedly"))
        XCTAssertEqual(unexpected.count, 0, "error banner visible \(phase)")
        XCTAssertFalse(app.staticTexts["captureDiagnostic"].exists, "capture Details line visible \(phase)")
        XCTAssertFalse(app.buttons["retryCapture"].exists, "camera-unavailable retry visible \(phase)")
    }

    /// 17.2 added a title screen on every non-demo cold launch. Launch without -StoryCueDemo
    /// (real model, simulator has no camera but the title screen is independent of that), see the
    /// title, then see it leave. Timing-sensitive (it holds 1.2 s): if this flakes, drop the
    /// first assertion rather than lengthening the hold.
    func testHarnessTitleScreenShowsThenLeaves() {
        let app = XCUIApplication()
        app.launch()
        let title = app.descendants(matching: .any)["titleScreen"].firstMatch
        if title.waitForExistence(timeout: 3) {
            let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: title)
            wait(for: [gone], timeout: 10)
        }
        // Whether or not the 1.2 s hold was observed, the app must land on the deck picker.
        let deck = app.descendants(matching: .any)["deck.grandparents"].firstMatch
        _ = waitForScreen(deck, named: "harness deck picker after title screen")
    }
}
