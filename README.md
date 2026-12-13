# While You Wait

While You Wait helps a university counselling team notice changes in students'
self-reported wellbeing while they wait for an appointment.

The app opens directly in Sam's student workspace. Use the profile menu in the
top-right to switch to Dr. Sharma's counsellor workspace. Check-ins, case
reviews, messages, and appointment offers update the shared workspace as you use
the app.

## Run

```shell
flutter pub get
flutter run -d chrome
```

## Code layout

```text
lib/
  app/                 App setup
  core/                Theme and reusable widgets
  features/
    counsellor/        Counsellor dashboard, student review and analytics
    navigation/        Workspace navigation and page selection
    settings/          Student consent preferences
    student/           Check-in, dashboard and appointment screens
    wellbeing/         Check-in model and response-pattern rules
    workspace/         Shared Riverpod state and waiting-list records
```

Riverpod keeps both workspaces in sync while the app is open. The response
pattern rules only identify changes in reported answers; they do not diagnose
or determine clinical priority. Human review remains central.

## Local workspace

This build uses locally seeded records and in-memory state. It has no sign-in,
server, external messaging, or university-system connection. Changes are shared
between the student and counsellor views during the current app session and
reset when the app restarts. A due check-in shows an in-app prompt, a reminder
appears after 24 hours, and a counsellor follow-up flag appears after 48 hours.
These are calculated locally while the app is open, not delivered as push
notifications. Urgent check-ins raise a priority flag in the counsellor
workspace, but the app does not send an external alert or contact emergency
services. Add verified local emergency contacts before showing the
urgent-support flow to students.

## Verify

```shell
flutter analyze
flutter test
```
