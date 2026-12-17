# Project memory

## Product intent & audience

- Photo-calendar generator: turns a folder of photos (named `MM-DD-Name.jpg`, optional `background.jpg`) into a printable A3 calendar PDF for a chosen year.
- Includes Slovak namesdays, holidays, Sundays, and each person's photo on their day.
- Single user / personal tool; consumed as a CLI (`bin/photocalendar -d <photo-dir> -y <year> -o <output.pdf>`).

## Brand personality & voice

- N/A (developer tool; no brand surface).

## Visual design & UX direction

- Output is print-oriented A3 PDF; layout always uses single-photo-per-page and full-height grid (options baked in).
- CLI UX: simple flag-based interface.

## Decisions, constraints & rationale

- Simplified Rails photo-calendar app into a standalone command-line tool.
- `single_photo: true` and `full_height_grid: true` are the only supported modes; hardcoded, no flags.
- Removed: month-photo layout, database, web pages, unused helper scripts.
- Remaining structure: CLI tool, calendar renderer, Slovak namesday list, README.
- Ruby 2.7+ assumed; Gemfile-based (`bundle install`). Not runnable in Bolt sandbox (no Ruby) — needs test render on a real machine.
- Old "npm install" error was noise (no package.json); no fix needed.

## Open questions & assumptions

- Unverified: tool has not been executed end-to-end; PDF output correctness unconfirmed.
- Assumed photo filename convention `MM-DD-Name.jpg` with optional `background.jpg` is stable.
- Exact rendering of grid/holidays not visually validated yet.