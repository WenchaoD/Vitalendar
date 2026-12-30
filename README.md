# FSCalendarHealth

A small iOS app that shows daily step counts on a month calendar. It explores how a calendar can handle missing, zero, late and duplicate data without misleading the reader.

This is an early prototype. Development began on December 30, 2026.

**All data in the app is simulated. It does not read, store or send real health data.**

## What it does

The app opens on November 2026 and shows a made-up step count under each day. Tap **Sync late data** to deliver a batch of readings for November 17 that arrives three days late. The day changes from a dash to 7,545. Tapping again delivers the same batch, and the total stays the same.

## How it handles data

| Case | What happens |
| --- | --- |
| Missing | A day in the data range with no readings shows a faint dash. |
| Zero | A day whose readings total 0 shows `0`, styled like any other count. |
| Outside the range | A day outside November 2026 shows nothing. |
| Late | A reading counts toward the day it was measured, not the day it was received. |
| Duplicate | A reading whose id is already stored is ignored. Different readings on the same day add up. |

The time zone of the calendar passed to `StepStore` decides where one day ends and the next begins. The app uses the device's time zone.

The main types are:

- `StepReading`: one step count, with an id and the times it was measured and received.
- `StepStore`: totals readings by day.
- `DayEntry`: what is known about a day: outside the range, missing, or a step count.
- `SimulatedStepData`: the made-up month and the late batch.
- `CalendarViewController`: shows the store in the calendar.

## Build and run

The project was built with Xcode 27.1 and targets iOS 17 or later. Open `FSCalendarHealth.xcodeproj`, choose an iPhone simulator and run. Xcode downloads FSCalendar through Swift Package Manager.

To run the tests, press Command-U in Xcode, or use the command line with the name of a simulator you have:

```sh
xcodebuild test \
  -project FSCalendarHealth.xcodeproj \
  -scheme FSCalendarHealth \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

## Known limits

- Readings are kept in memory, so synced data is gone when the app restarts.
- Duplicates are found by id only. The same steps sent under a new id are counted again.
- A stored reading cannot be corrected or deleted. A second reading with the same id is ignored even if its step count differs.
- The time zone is read at launch. If it changes while the app is running, days are not regrouped.
- The received time is stored but not shown.
- The tests cover the data handling, not the screen.

## Credits

The calendar view is [FSCalendar](https://github.com/WenchaoD/FSCalendar). This app was written with AI assistance (Claude).
