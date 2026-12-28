import SwiftUI
import XCTest
@testable import StoryCue

final class PaperTests: XCTestCase {
    /// The raw values are what is saved on people's phones.
    func testSavedNamesAreStable() {
        XCTAssertEqual(PaperChoice.key, "paper")
        XCTAssertEqual(PaperChoice.allCases.map(\.rawValue), ["cream", "white"])
    }

    func testWhiteReallyChangesThePage() {
        XCTAssertNotEqual(PaperChoice.cream.palette.page, PaperChoice.white.palette.page)
        XCTAssertNotEqual(PaperChoice.cream.palette.card, PaperChoice.white.palette.card)
        XCTAssertNotEqual(PaperChoice.cream.palette.wash, PaperChoice.white.palette.wash)
    }

    func testRecoveredCardPlural() {
        XCTAssertEqual(UICopy.recoveredCard(1), "1 answer to keep or delete")
        XCTAssertEqual(UICopy.recoveredCard(3), "3 answers to keep or delete")
    }
}
