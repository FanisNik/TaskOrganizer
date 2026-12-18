//
//  TaskOrganizerUITestsLaunchTests.swift
//  TaskOrganizerUITests
//
//  Created by Theofanis Nikolaou on 3/8/25.
//

import XCTest

final class TaskOrganizerUITestsLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        false
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()

        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
