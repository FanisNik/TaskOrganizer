//
//  TaskOrganizerUITests.swift
//  TaskOrganizerUITests
//
//  Created by Theofanis Nikolaou on 3/8/25.
//

import XCTest

final class TaskOrganizerUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOpensOnThisWeek() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["This Week"].waitForExistence(timeout: 5))
    }
}
