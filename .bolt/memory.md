# Project memory

## Product intent & audience

- Photo-calendar generator: turns a folder of photos (named `MM-DD-Name.jpg`, optional `background.jpg`) into a printable A3 calendar PDF for a chosen year.
- Includes Slovak namesdays, holidays, Sundays, and each person's photo on their day.
- Single user / personal tool; consumed as a CLI (`bin/photocalendar -d <photo-dir> -y <year> -o <output.pdf>`).

## Brand personality & voice

- N/A (developer tool; no brand surface).

## Visual design & UX direction

- Print-oriented A3 PDF; single-photo-per-page with full-height grid (options baked in).
- Calendar cell geometry: photo area ~118 × 148 pt (cell 170 pt tall minus day-number header and 1 pt gap) ≈ 4:5 portrait ratio; photos are scaled to fit while preserving aspect ratio, so non-4:5 photos get letterboxed with borders.
- Name strip: dark overlay (black at ~50% opacity) behind white photo labels, for readability over light backgrounds; applies to single-name and two-name variants.
- CLI UX: simple flag-based interface.

## Decisions, constraints & rationale

- Simplified Rails photo-calendar app into a standalone CLI tool; removed month-photo layout, database, web pages, unused helper scripts.
- `single_photo: true` and `full_height_grid: true` hardcoded; only supported modes.
- Remaining structure: CLI tool, calendar renderer, Slovak namesday list, README.
- Ruby 2.7+; Gemfile-based. Not runnable in Bolt sandbox (no Ruby) — needs test render on a real machine.
- User feedback: strip background was too light for white text → darkened to semi-transparent black. Higher opacity or solid fill available as fallback.

## Open questions & assumptions

- Unverified: tool not executed end-to-end; PDF output correctness and strip contrast on lightest backgrounds not visually confirmed.
- Assumed filename convention `MM-DD-Name.jpg` + optional `background.jpg` is stable.
- Advise users to crop photos to 4:5 (e.g. 800 × 1000 px) for borderless cells; actual rendered result not yet confirmed visually.