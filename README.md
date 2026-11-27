# visit-sync-starter

Take-home exercise: build an offline-capable home-visit flow in Flutter, end to end, on a fixed AI budget.

## Setup

```bash
flutter pub get
flutter test
flutter run
```

Do not fork this repo. Click **Use this template**, create a **private** repository, and invite the person who sent you the exercise.

## What you're building

A field clinician opens the app in a patient's home. Coverage there is poor.

1. **Visit list and detail.** Show today's visits. Open one.
2. **Complete a visit.** Record vitals and a note, tap Complete.
3. **Offline.** Complete works with no network and syncs when the network returns.
4. **Exactly once.** The server never records a visit as completed twice.
5. **Durable.** Nothing is lost if the app is killed at any point.
6. **CI.** A GitHub Actions workflow that analyzes, tests and builds the app.

The backend is an in-process fake with fault switches. Read [API.md](API.md).

The brief leaves some decisions open on purpose. Make them, and write them down.

## The one fixed contract

`lib/visit_actions.dart` defines `VisitActions` and `createVisitActions`. Implement them and do not change their signatures. Your submission is run against a private test suite through that contract, using the original `lib/fake_visit_server.dart`. The suite runs under `flutter test`, so the contract must work without a device or emulator. Everything else, including the UI, state management, storage and packages, is your call.

## AI budget

You will receive an API key capped at $30. Use any AI tooling you like with it. The cap is part of the exercise: plan the work, choose models on purpose, and decide what is worth spending on. Running out is not a failure if you can account for it.

## What to submit

Within 72 hours of receiving the key:

| File or item | Contents |
|---|---|
| The private repo | Small commits that show how the work progressed |
| `PLAN.md` | Written before you spend anything: scope, open questions and your answers, order of work |
| `BUDGET.md` | Spend per phase, models used and why, what you cut, what another $30 would buy |
| `transcripts/` | Your exported AI sessions |
| A green CI run | On the default branch |
| A 3-minute recording | The offline flow working in the app, using the offline toggle |

Expected effort is 4 to 6 hours.

## What happens next

A 45-minute call. You walk through your code, change it to meet a new requirement, and review a pull request.
