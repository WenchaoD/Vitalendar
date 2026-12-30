import XCTest

/// Takes the pictures of the app that the README shows, and checks nothing.
final class ScreenshotTests: XCTestCase {

    private let app = XCUIApplication()

    func testLight() {
        app.launch()
        takeAll("light")
    }

    func testDark() {
        app.launchArguments = ["-dark"]
        app.launch()
        takeAll("dark")
    }

    func testLargeText() {
        app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"]
        app.launch()
        take("large-text-1")
        app.swipeUp()
        take("large-text-2")
        app.buttons["Sync late data"].tap()
        app.swipeUp()
        take("large-text-3")
    }

    func testHomeScreen() {
        app.launch()
        XCUIDevice.shared.press(.home)
        let homeScreen = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        // The icon cannot be tapped until the app has finished closing.
        let icon = homeScreen.icons["Vitalendar"]
        let isShown = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: icon)
        if XCTWaiter.wait(for: [isShown], timeout: 5) != .completed {
            homeScreen.swipeLeft()
        }
        take("home-screen", of: homeScreen)
    }

    private func takeAll(_ prefix: String) {
        take("\(prefix)-1-before")
        app.buttons["Sync late data"].tap()
        take("\(prefix)-2-after")
        app.buttons["Sync late data"].tap()
        take("\(prefix)-3-repeat")
        app.buttons["Nothing new. 2 repeats ignored."].tap()
        take("\(prefix)-4-history")
        closeSheet()
        app.buttons["Simulated data"].tap()
        take("\(prefix)-5-about")
        closeSheet()
        app.collectionViews.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", "Monday, November 9")).firstMatch.tap()
        take("\(prefix)-6-zero")
        app.buttons["Next month"].tap()
        take("\(prefix)-7-not-covered")
    }

    /// The label of the system close button starts with a small letter on iOS 27.
    private func closeSheet() {
        app.buttons.matching(NSPredicate(format: "label ==[c] 'close'")).firstMatch.tap()
    }

    private func take(_ name: String, of app: XCUIApplication? = nil) {
        // Lets animations and sheets settle first.
        Thread.sleep(forTimeInterval: 1.2)
        let attachment = XCTAttachment(screenshot: (app ?? self.app).screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
