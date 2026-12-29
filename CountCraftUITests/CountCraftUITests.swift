//
//  CountCraftUITests.swift
//  CountCraftUITests
//
//  Created by Mike Schwab on 1/16/26.
//

import XCTest

final class CountCraftUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        // UI tests must launch the application that they test.
        let app = XCUIApplication()
        app.launch()

        // Use XCTAssert and related functions to verify your tests produce the correct results.
    }

    @MainActor
    func testSquaresShowNeighboringSquares() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["Squares"].firstMatch.tap()
        app.buttons["1 squared"].tap()
        XCTAssertTrue(app.staticTexts["1 times 1"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Previous square"].isEnabled)
        app.buttons["Next square"].tap()
        XCTAssertTrue(app.staticTexts["2 times 2"].waitForExistence(timeout: 3))
        app.buttons["Previous square"].tap()
        XCTAssertTrue(app.staticTexts["1 times 1"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testSquaresPracticeReachesOneHundred() {
        let app = XCUIApplication()
        app.launchArguments = ["-prefAxisMaxY-exponent", "5"]
        app.launch()
        app.buttons["Squares"].firstMatch.tap()
        let last = app.buttons["100 squared"]
        for _ in 0..<5 {
            if last.exists && last.isHittable { break }
            app.scrollViews.firstMatch.swipeUp()
        }
        XCTAssertTrue((last.value as? String)?.hasPrefix("10,000") == true)
        app.buttons["Practice"].tap()
        XCTAssertTrue(last.isHittable)
        XCTAssertFalse((last.value as? String)?.contains("10,000") == true)
        last.tap()
        XCTAssertTrue(app.buttons["10,000"].waitForExistence(timeout: 3))
        app.buttons["Show me how"].tap()
        XCTAssertTrue(app.staticTexts["100 times 100"].waitForExistence(timeout: 3))
        app.buttons["Try again"].tap()
        app.buttons["10,000"].tap()
        XCTAssertTrue(last.waitForExistence(timeout: 3))
        XCTAssertTrue((last.value as? String)?.contains("Correct") == true)
    }

    @MainActor
    func testColorCodedDigitsKeepWholeAnswerAndHintLabels() {
        let app = XCUIApplication()
        app.launchArguments = [
            "-prefColorCodedNumbers", "YES", "-prefHintsShown", "YES",
            "-prefAxisMinX-multiplication", "37", "-prefAxisMaxX-multiplication", "37",
            "-prefAxisMinY-multiplication", "3", "-prefAxisMaxY-multiplication", "3"
        ]
        app.launch()
        app.buttons["Multiply"].firstMatch.tap()
        app.buttons["Practice"].tap()
        app.buttons["3 times 37"].tap()
        XCTAssertTrue(app.buttons["111"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["37 + 37 + 37"].exists)
    }

    @MainActor
    func testLightningPreviewReturnsToTheTableWithoutTakingAnAnswer() {
        let app = XCUIApplication()
        app.launchArguments = [
            "-prefLightningFactCount", "3", "-prefLightningSecondsPerFact", "2",
            "-prefAxisMinX-multiplication", "8", "-prefAxisMaxX-multiplication", "8",
            "-prefAxisMinY-multiplication", "7", "-prefAxisMaxY-multiplication", "7"
        ]
        app.launch()
        app.buttons["Multiply"].firstMatch.tap()
        app.buttons["Preferences"].firstMatch.tap()
        XCTAssertEqual(app.steppers["Number of facts"].value as? String, "3")
        XCTAssertEqual(app.steppers["Time per fact"].value as? String, "2 seconds")
        app.buttons["Done"].firstMatch.tap()

        let preview = app.buttons["Lightning preview"].firstMatch
        let close = app.buttons["Close"].firstMatch
        let fact = app.buttons["7 times 8"].firstMatch
        let initialValue = fact.value as? String

        preview.tap()
        XCTAssertTrue(app.staticTexts["3 facts · 2 seconds each"].exists)
        app.buttons["Questions"].tap()
        let question = app.descendants(matching: .any)["What is 7 times 8?"].firstMatch
        XCTAssertTrue(question.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["Submit"].exists)
        XCTAssertFalse(app.buttons["56"].exists)
        XCTAssertFalse(app.buttons["Show me how"].exists)
        XCTAssertTrue(app.staticTexts["3 of 3"].waitForExistence(timeout: 6))
        XCTAssertTrue(close.waitForNonExistence(timeout: 4))
        XCTAssertTrue(app.buttons["Auto explanations"].waitForExistence(timeout: 3))
        XCTAssertEqual(fact.value as? String, initialValue)

        app.buttons["Practice"].tap()
        preview.tap()
        app.buttons["Explainers"].tap()
        XCTAssertTrue(app.staticTexts["7 Groups of 8"].waitForExistence(timeout: 3))
        close.tap()
        XCTAssertTrue(app.buttons["Start round"].waitForExistence(timeout: 3))
    }

    @MainActor
    func testPracticeHelpReturnsToAnEmptyQuestion() {
        let app = XCUIApplication()
        app.launchArguments = [
            "-prefAxisMinX-multiplication", "8", "-prefAxisMaxX-multiplication", "8",
            "-prefAxisMinY-multiplication", "7", "-prefAxisMaxY-multiplication", "7"
        ]
        app.launch()
        app.buttons["Multiply"].firstMatch.tap()
        app.buttons["Practice"].tap()
        app.buttons["Free Entry"].tap()
        app.buttons["7 times 8"].tap()
        app.buttons["5"].tap()
        let submit = app.buttons["Submit"]
        XCTAssertTrue(submit.isEnabled)

        app.buttons["Show me how"].tap()
        XCTAssertTrue(app.staticTexts["7 Groups of 8"].waitForExistence(timeout: 3))
        app.buttons["Try again"].tap()
        XCTAssertTrue(submit.waitForExistence(timeout: 3))
        XCTAssertFalse(submit.isEnabled)
        XCTAssertFalse(app.staticTexts["56"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
