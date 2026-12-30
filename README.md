# Vitalendar

**Vitalendar: Health Timeline** is a small iOS app that shows daily step counts on a month calendar. It explores how a calendar can handle missing, zero, late and duplicate data without misleading the reader. Built on [FSCalendar](https://github.com/WenchaoD/FSCalendar).

This is an early prototype. Development began on December 30, 2026.

**All data in the app is simulated. It does not read, store or send real health data.**

<p>
  <img src="Screenshots/before-sync.png" width="260" alt="November 17 has a dashed outline and the words No data">
  <img src="Screenshots/after-sync.png" width="260" alt="November 17 has 7,545 steps, a clock, and a tag that says 3 days late">
  <img src="Screenshots/sync-history.png" width="260" alt="The sync history lists the daily uploads, the late upload and the same upload again">
</p>

## What it does

The app opens on November 2026. Each day has a column for its steps with the count below it, and a key counts how many days are on time, late or without data. Tap a day to see its readings and when each one arrived.

Tap **Sync late data** to deliver two readings for November 17 that arrive three days late. The day changes from "No data" to 7,545 steps. It turns purple and gets a clock, and the card below says how late it was. Tap again to deliver the same readings, and nothing changes. The sync history lists every upload and what it changed.

The **Simulated data** button stays at the top of the screen. It opens a page that explains the data, the marks and the average.

## How it handles data

| Case | What happens |
| --- | --- |
| Missing | A day in the data range with no readings has a dashed outline and the words "No data". It is left out of the average. |
| Zero | A day whose readings total 0 has a flat line and shows `0`. It counts toward the average. |
| Outside the range | A day outside November 2026 shows only its number. It is not counted as missing. |
| Late | A reading counts toward the day it was measured, not the day it was received. The day is marked late when any of its readings arrived on a later calendar day. |
| Duplicate | A reading whose id is already stored is ignored. Different readings on the same day add up. |

Each mark has its own shape or symbol, so the calendar does not depend on color. VoiceOver reads the same words that the screen shows.

The time zone of the calendar passed to `StepStore` decides where one day ends and the next begins. The app uses the device's time zone.

## The code

- `Data` holds the readings and the rules. `StepStore` groups readings by day, ignores repeats, and works out which days are late or missing. `SimulatedStepData` is the made-up month and the late upload.
- `Text` holds the words for a day (`DayText`) and for an upload (`UploadText`), apart from the views so that tests can check them.
- `Views` holds the parts of the screen. `DayCell` is a custom FSCalendar cell, and `DayMark` draws the shape for a day.
- `Screens` holds the calendar, the sync history and the page about the data.

## Build and run

The repository and the Xcode project are named FSCalendarHealth. The project was built with Xcode 27.1 and targets iOS 17 or later. Open `FSCalendarHealth.xcodeproj`, choose an iPhone simulator and run. Xcode downloads FSCalendar through Swift Package Manager.

To run the tests, press Command-U in Xcode, or use the command line with the name of a simulator you have:

```sh
xcodebuild test \
  -project FSCalendarHealth.xcodeproj \
  -scheme FSCalendarHealth \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

The unit tests cover the data rules and the words. The UI tests run the app and check what the screen says before and after a sync. `ScreenshotTests` takes the pictures above.

## Known limits

- Readings are kept in memory, so synced data is gone when the app restarts.
- Duplicates are found by id only. The same steps sent under a new id are counted again.
- A stored reading cannot be corrected or deleted. A second reading with the same id is ignored even if its step count differs.
- Lateness is counted in calendar days, so a reading measured just before midnight and received just after it is one day late.
- The time zone is read at launch. If it changes while the app is running, days are not regrouped.

## Credits

This app was written with AI assistance (Claude).
