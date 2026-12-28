import XCTest

/// Every screen in cream, in white and in dark, for looking at by eye (2026-12-27 layout).
extension ComeupReviewTests {
    func testCaptureLookCream() { walkLook("cream", arguments: ["-paper", "cream"]) }
    func testCaptureLookWhite() { walkLook("white", arguments: ["-paper", "white"]) }
    func testCaptureLookDark() { walkLook("dark", arguments: ["-StoryCueDark"]) }

    /// Settings really changes the page, and the choice is put back for the tests that follow.
    func testBackgroundChoiceSwitches() {
        let app = XCUIApplication()
        app.launchArguments = ["-StoryCueDemo"]
        app.launch()
        let settings = app.tabBars.buttons["Settings"].firstMatch
        guard waitForScreen(settings, named: "background: Settings tab") else { return }
        settings.tap()
        let white = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'White'")).firstMatch
        guard waitForScreen(white, named: "background: White") else { return }
        white.tap()
        attachScreenshot(of: app, named: "comeup-settings-white-chosen")
        app.terminate()
        app.launch()
        guard waitForScreen(settings, named: "background: after relaunch") else { return }
        attachScreenshot(of: app, named: "comeup-decks-white-after-relaunch")
        settings.tap()
        guard waitForScreen(white, named: "background: White after relaunch") else { return }
        XCTAssertTrue(white.isSelected, "White was not saved across a relaunch")
        let cream = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Cream'")).firstMatch
        guard waitForScreen(cream, named: "background: Cream") else { return }
        cream.tap()
        attachScreenshot(of: app, named: "comeup-settings-cream-chosen")
    }

    private func walkLook(_ look: String, arguments: [String]) {
        let app = XCUIApplication()
        app.launchArguments = ["-StoryCueDemo"] + arguments
        app.launch()

        let deck = app.descendants(matching: .any)["deck.grandparents"].firstMatch
        guard waitForScreen(deck, named: "\(look) decks") else { return }
        attachScreenshot(of: app, named: "comeup-\(look)-1-decks")
        app.swipeUp()
        attachScreenshot(of: app, named: "comeup-\(look)-2-decks-end")
        app.swipeDown()

        deck.tap()
        guard waitForScreen(app.buttons["deckStart"].firstMatch, named: "\(look) deck page") else { return }
        attachScreenshot(of: app, named: "comeup-\(look)-3-deck-page")
        app.passDeckPage()
        let confirm = app.buttons["consentConfirm"].firstMatch
        guard waitForScreen(confirm, named: "\(look) consent") else { return }
        let loaded = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: confirm)
        wait(for: [loaded], timeout: 10)
        confirm.tap()

        let record = app.buttons["recordButton"].firstMatch
        guard waitForScreen(record, named: "\(look) recorder") else { return }
        let ready = expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: record)
        wait(for: [ready], timeout: 10)
        app.buttons["Skip"].firstMatch.tap()
        attachScreenshot(of: app, named: "comeup-\(look)-4-question-2")
        app.buttons["doneButton"].firstMatch.tap()
        app.popToRoot()

        app.recordingsTab.tap()
        let session = app.descendants(matching: .any)["session.grandparents"].firstMatch
        guard waitForScreen(session, named: "\(look) Recordings") else { return }
        attachScreenshot(of: app, named: "comeup-\(look)-5-recordings")
        session.tap()
        guard waitForScreen(app.buttons["Export"].firstMatch, named: "\(look) session") else { return }
        attachScreenshot(of: app, named: "comeup-\(look)-6-session")
        app.popToRoot()
        app.tabBars.buttons["Settings"].firstMatch.tap()
        guard waitForScreen(app.navigationBars["Settings"].firstMatch, named: "\(look) settings") else { return }
        attachScreenshot(of: app, named: "comeup-\(look)-7-settings")
    }
}
