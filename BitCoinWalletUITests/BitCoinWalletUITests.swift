//
//  BitCoinWalletUITests.swift
//  BitCoinWalletUITests
//
//  Created by Takudzwa Raisi on 2026/02/05.
//

import XCTest

final class BitCoinWalletUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSplashThenMainContentLoads() throws {
        let app = XCUIApplication()
        app.launch()

        let splash = app.otherElements["splashScreen"]
        XCTAssertTrue(splash.waitForExistence(timeout: 3))

        let main = app.otherElements["mainScreen"]
        XCTAssertTrue(main.waitForExistence(timeout: 5))

        let amountField = app.textFields["btcAmountField"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 2))

        let refresh = app.buttons["refreshButton"]
        XCTAssertTrue(refresh.exists)

        let list = app.otherElements["ratesList"]
        XCTAssertTrue(list.exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
