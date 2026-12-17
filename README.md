# Wellness Journal

A native SwiftUI iPhone app prototype for gentle daily routines. It uses a light-only appearance, a muted sage palette, rounded cards, and accessible text and controls.

## Open and run

Open `WellnessJournal.xcodeproj` in Xcode, select an iPhone simulator, then build and run. The project targets iOS 17 and later.

## Included

- Today dashboard with daily completion progress and completed, upcoming, and missed routine groups.
- Routine creation with a time, repeat days, icon, and optional notification reminder.
- Calendar for browsing routines and completion status by date.
- Settings and notification permission controls with weekly local reminder notifications.
- Routine definitions and completion dates saved locally on the device.

The app enforces the light appearance in SwiftUI and the generated iOS app configuration. Notification permission is requested only when reminders are enabled.

## Notes

The included routines are sample content for the first launch. A reminder notification can be enabled from the notification settings screen after adding a routine with its reminder option selected.
