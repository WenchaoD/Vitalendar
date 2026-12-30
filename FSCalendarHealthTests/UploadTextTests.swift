import XCTest
@testable import FSCalendarHealth

final class UploadTextTests: XCTestCase {

    private let calendar = Calendar.gregorian(in: "America/Los_Angeles")
    private lazy var stepData = SimulatedStepData(calendar: calendar)
    private lazy var store = StepStore(calendar: calendar, range: stepData.makeStore().range)

    func testDailyUploads() {
        let text = UploadText(store.add(stepData.readings), in: store)
        XCTAssertEqual(text.kind, .daily)
        XCTAssertEqual(text.change, "+190,723")
        XCTAssertEqual(
            text.detail,
            "26 readings, each received on the day it was measured. 4 days sent nothing."
        )
        XCTAssertEqual(text.status, "Not synced yet")
    }

    func testLateUpload() {
        let text = UploadText(store.add(stepData.lateBatch), in: store)
        XCTAssertEqual(text.kind, .late)
        XCTAssertEqual(text.change, "+7,545")
        XCTAssertEqual(
            text.detail,
            "2 readings for November 17, received 3 days late on November 20. The steps count toward November 17."
        )
        XCTAssertEqual(text.status, "2 readings added")
        XCTAssertEqual(text.statusDetail, "To Nov 17, 3 days late")
    }

    func testSameUploadAgain() {
        store.add(stepData.lateBatch)
        let text = UploadText(store.add(stepData.lateBatch), in: store)
        XCTAssertEqual(text.kind, .repeated)
        XCTAssertEqual(text.change, "No change")
        XCTAssertEqual(text.detail, "2 readings already saved. Nothing was counted twice.")
        XCTAssertEqual(text.statusDetail, "2 repeats ignored")
    }
}
