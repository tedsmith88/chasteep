# ChaSteep

ChaSteep is an iOS app for tea enthusiasts who want to brew tea (especially gongfu-style, multi-steep tea) with precision. It walks the user through selecting equipment and tea, setting brew parameters, running a steep timer, and logging tasting notes and flavor profiles afterward — plus a home screen widget showing streaks and recent sessions.

## Features

- **Guided or freeform brewing** — a "Recipe" mode with preset steep counts/durations, or a "Live" mode for manual start/stop timing
- **Multi-steep timer** — tracks each individual steep in a gongfu session, not just one brew
- **Tea Atlas** — browse tea origins by country/region
- **Journal** — past brewing sessions with tasting notes and a flavor-profile rating (a radar/rose chart, `FlavorRoseChart.swift`)
- **Community articles** — an in-app reading section for tea-related content
- **Home screen widget** — streak and last-brewed tea, kept in sync via an App Group
- **Local notifications** — alerts when a steep is ready, even if the app isn't in the foreground

## Tech stack

- Swift, SwiftUI (`@Observable` view models, no external state libraries)
- SwiftData for local persistence
- WidgetKit (separate widget extension target, `ChaSteepWidget`)
- UserNotifications for steep-completion alerts
- App Group–shared `UserDefaults` for passing data from the app to the widget

## What I built

The steep timer needed to survive the app being backgrounded, locked, or killed mid-brew — a naive "decrement a counter every second" timer breaks the moment the app stops running in the foreground. `BrewingSessionViewModel` instead anchors the timer to a `Date` (`timerEndDate`) and derives `remainingSeconds` by comparing that end date to `Date()` on demand, so the countdown is always correct regardless of how long the app was suspended. Pausing works by snapshotting the remaining seconds and clearing the end date, then recomputing a fresh end date on resume.

The other non-trivial piece is getting session data (current streak, last tea brewed) from the main app into the widget extension, which runs in a separate process and can't just read the app's in-memory state. `WidgetDataStore` writes a small `Codable` struct into a shared `UserDefaults` suite (`group.com.foverchenko.ChaSteep`) that both targets can read, so the widget reflects real data instead of a static placeholder.

The app also supports two brewing modes — a guided "Recipe" mode with preset steep counts/durations, and a freeform "Live" mode where the user starts/stops steeps manually — sharing the same underlying session model and post-session flavor-logging flow.

## Requirements

- Xcode 15+
- iOS 17+ (SwiftData requires it)

## Setup / run

1. Open `ChaSteep.xcodeproj` in Xcode.
2. Select the `ChaSteep` scheme and an iOS 17+ simulator (SwiftData requires iOS 17+).
3. Build and run. To see the widget, also run the `ChaSteepWidgetExtension` scheme and add the widget from the simulator's home screen.

> Note: the widget extension shares data via an App Group (`group.com.foverchenko.ChaSteep`). If you fork this and run it under your own Apple Developer team, you'll need to create a matching App Group in your own provisioning profile for the widget to show live data.

## Screenshots

![Onboarding welcome screen](docs/screenshots/onboarding.png)
