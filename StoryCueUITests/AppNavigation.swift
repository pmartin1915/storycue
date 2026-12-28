import XCTest

/// The way around the app since the 2026-12-27 layout: tabs at the root, and a page of questions
/// between a deck and the consent card.
extension XCUIApplication {
    var recordingsTab: XCUIElement { tabBars.buttons["Recordings"].firstMatch }

    /// From a deck's page to its consent card.
    func passDeckPage() {
        let start = buttons["deckStart"].firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 10), "deck page did not appear")
        start.tap()
    }

    /// Back out to a tab's own page, where the tab bar is.
    func popToRoot() {
        for _ in 0..<4 where !recordingsTab.waitForExistence(timeout: 2) {
            navigationBars.buttons.element(boundBy: 0).tap()
        }
    }
}
