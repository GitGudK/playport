import XCTest

@MainActor
final class PrototypeFlowTests: XCTestCase {
    func testInstallResumeAndFinishBeaconRescue() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["PLAYPORT_TEST_LIBRARY"] = UUID().uuidString
        app.launch()

        let install = app.buttons["Install Demo"]
        XCTAssertTrue(install.waitForExistence(timeout: 15))
        install.tap()
        app.buttons["Beacon Rescue"].tap()
        checkTranscript("Which receiver do you try?", in: app)
        app.buttons["2"].tap()
        checkTranscript("lower frequency", in: app)

        app.terminate()
        app.launch()
        app.buttons["Beacon Rescue"].tap()
        checkTranscript("lower frequency", in: app)
        app.buttons["1"].tap()
        checkTranscript("confirm channel two", in: app)
        app.buttons["2"].tap()
        checkTranscript("You win!", in: app)
    }

    private func checkTranscript(_ text: String, in app: XCUIApplication) {
        let transcript = app.staticTexts.matching(identifier: "game-transcript")
            .matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
        XCTAssertTrue(transcript.waitForExistence(timeout: 10), "Missing transcript: \(text)")
    }
}
