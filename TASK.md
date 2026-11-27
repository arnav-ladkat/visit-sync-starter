# Take-home task: offline home visits

Build a small Flutter feature end to end, using AI tools on a fixed budget. We want to see what you ship, how you decide what to build, and how you spend the budget.

- **Time window:** 72 hours from when you receive your API key.
- **Expected effort:** 4 to 6 hours.
- **AI budget:** one API key capped at $30.
- **Then:** a 45-minute call about your submission.

Anyone can take this on. If nobody sent it to you, use your own key, hold yourself to the same $30, and skip the steps that mention a key, an invite or a call.

## Getting started

1. On this repo, click **Use this template** and create a **private** repository. Do not fork: forks are public.
2. Invite the person who sent you this task as a collaborator.
3. Run `flutter pub get`, `flutter test` and `flutter run` to check your setup.
4. Read [API.md](API.md). The backend is a fake that runs inside the app and the tests.

## The scenario

A field clinician visits patients at home. In the home they open the app, record the patient's vitals and a note, and mark the visit complete. Mobile coverage in patients' homes is poor and often drops mid-visit.

## What to build

1. **Visit list and detail.** Show today's visits. Open one.
2. **Complete a visit.** Record vitals and a note, then tap Complete.
3. **Offline.** Complete works with no network. It syncs when the network returns.
4. **Exactly once.** The server never records a visit as completed twice.
5. **Durable.** Nothing is lost if the app is killed at any point.
6. **CI.** A GitHub Actions workflow that analyzes, tests and builds the app.

The data is invented. Treat it as real patient data.

## Decisions left to you

The brief does not cover every case. Finding the gaps is part of the task. Decide what the app does in each one and write your decision in `PLAN.md`. If something blocks you, email your question; otherwise make a call and move on.

## Fixed rules

- **Keep the contract.** `lib/visit_actions.dart` defines `VisitActions` and `createVisitActions`. Implement them. Do not change their signatures.
- **Leave the fake server alone.** Do not edit `lib/fake_visit_server.dart`. We test against the original.
- **Work under `flutter test`.** We run a private test suite through the contract. It must work without a device or an emulator.

Everything else is your choice: UI, state management, storage, packages, project structure.

## AI budget

You will receive an API key capped at $30. Use it with any AI tooling you like.

- Use only this key for AI work on the task.
- Plan before you spend. Choose models on purpose.
- Running out is not a failure if you can account for where it went.
- The key is revoked at the end of your window.

## What to submit

| Item | Contents |
|---|---|
| Your private repo | Small commits that show how the work progressed |
| `PLAN.md` | Written before you spend anything: scope, the gaps you found and your decisions, order of work |
| `BUDGET.md` | Spend per phase, models used and why, what you cut, what another $30 would buy |
| `transcripts/` | Your exported AI sessions |
| A green CI run | On the default branch |
| A 3-minute screen recording | The offline flow working in the app. The wifi icon in the app bar toggles the network |

Send the repo link and the recording link by email before your window closes.

## How we evaluate

- **Correctness under failure.** Our private tests break the network, the session and the app at awkward moments.
- **Judgement.** The gaps you found, the decisions you made, and what you chose not to build.
- **Budget.** Whether you managed the spend or the spend managed you.
- **Size.** The smallest app that meets the brief beats a larger one.
- **Ownership.** On the call you will explain your code, change it to meet a new requirement, and review a pull request. You should be able to do the first two without AI.
