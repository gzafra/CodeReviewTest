import XCTest

final class NavigationTests: XCTestCase {
    @MainActor
    func testOpenPostAndReturnToList() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Local JSON"].waitForExistence(timeout: 10))
        let firstRow = app.buttons["post-row-1"]
        XCTAssertTrue(firstRow.waitForExistence(timeout: 10))
        firstRow.tap()

        let title = app.staticTexts["post-detail-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "A small app, clearly organized")
        XCTAssertTrue(app.staticTexts["post-detail-body"].exists)

        app.navigationBars.buttons["Posts"].tap()
        XCTAssertTrue(firstRow.waitForExistence(timeout: 10))

        // A second selection after popping must route to the new ID, with no stale detail.
        app.buttons["post-row-2"].tap()
        XCTAssertTrue(title.waitForExistence(timeout: 10))
        XCTAssertEqual(title.label, "Switch data sources with a build flag")

        app.navigationBars.buttons["Posts"].tap()
        XCTAssertTrue(firstRow.waitForExistence(timeout: 10))
    }
}
