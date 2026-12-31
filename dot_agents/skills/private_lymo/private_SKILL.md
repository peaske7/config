---
name: lymo
description: "Use the Lymo CLI to read sales call data: list calls, fetch summaries, search transcripts, inspect checklists and sales events. Trigger when the user asks about a sales call, a deal, a rep's performance, an objection, or anything in their Lymo workspace."
---
# Lymo CLI

Lymo is a sales-call review platform. The `lymo` CLI exposes the same data over the terminal — call summaries, transcripts, qualification checklists, sales events (objections / commitments / risks), and deals.

## Output flags

Every command supports two machine-readable formats:

- `--json` emits a canonical envelope: `{ ok, summary, data, meta }` (or `{ ok: false, error }`). Parse `data` for the payload.
- `--md` emits markdown suitable for dropping into your context.

Default (no flag) is human-readable and may include ANSI colour. **Always pass `--json` or `--md` when invoking from an agent.**

## Selectors

Commands that target a single call or deal accept either a UUID or the literal keyword `latest` (most recent in the active organization). Examples:

- `lymo summary latest --md`
- `lymo transcript 8b3f… --json`
- `lymo events latest --type objection --json`

## Common commands

| Command | Purpose |
| --- | --- |
| `lymo calls --limit 10 --json` | List recent calls (discover IDs). |
| `lymo summary <call> --md` | Sectioned summary of one call. |
| `lymo transcript <call> --from 2:00 --to 5:00 --md` | Transcript slice by timestamp. |
| `lymo search "<query>" --json` | Full-text search across all transcripts. `--call` / `--deal` narrow scope. |
| `lymo checklist <call> --md` | Qualification checklist evaluation. |
| `lymo events <call> --type objection --json` | Sales events on a call. |
| `lymo deals --limit 10 --json` | List deals. |
| `lymo export <call> --sections summary,checklist --format md` | Bundle multiple sections into one document. |
| `lymo whoami --json` | Confirm which user/org is active. |

## Workflow tips

- **Start broad, narrow down.** When the user asks about "the latest call", run `lymo summary latest --md` first. Drill into transcript / events only if the summary doesn't cover the question.
- **Prefer `search` over `transcript`.** Transcripts are long. `lymo search "pricing" --call latest --json` returns timestamped matches.
- **Cite timestamps.** Search and event results include `timestamp` fields — quote them so the user can jump to that moment in the call.
- **Don't paginate blindly.** Use `--limit` to keep responses small; only fetch more when the user asks.

## Output discipline (when summarizing for the user)

The CLI returns both raw enum strings (`status: "CANNOT_JUDGE"`, `eventType: "KUGI_SASHI"`, `proficiencyLevel: "TOP_PERFORMER"`) and humanized labels alongside (`statusLabel: "評価不能"`, `eventTypeLabel: "釘刺し"`, `proficiencyLabel: "模範"`). When you talk to the user:

- **Quote labels, never enum codes.** Say 「釘刺し」, not `KUGI_SASHI`. Say 「評価不能」, not `CANNOT_JUDGE`. Say 「模範レベル」, not `TOP_PERFORMER`.
- **Never cite raw event/call/deal IDs.** Don't say "event_001" or `94b6840f`. Use `#1`, `#2` (the `index` field on each event) plus a short Japanese description of the moment.
- **Anchor citations to transcript timestamps or the trigger utterance.** Each event carries a `segmentId` and a `trigger` snippet — quote the snippet, not the segment ID.
- **Render checklist items by their `itemText`, with the Japanese status label.** Don't dump the JSON. The CLI's `--md` output is already formatted this way; reuse it when possible.
- **If a label is missing (rare — schema drift), fall back to the raw enum but flag it.** Prefer "this call type isn't categorized yet" over leaking the raw string.

## Auth & errors

If a command exits with code 4 (auth) or prints `AUTH_REQUIRED`, ask the user to run `lymo login` interactively — agents cannot complete the browser flow on the user's behalf.

If a command exits with code 2 (selector), the call/deal ID was invalid or no `latest` exists yet — surface the error message verbatim.

For anything else, run `lymo doctor --json` to surface health-check details.
