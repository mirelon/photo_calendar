# photocalendar

A command-line tool that renders a Slovak photo calendar (A3 PDF, one page per
month) with namesdays (meniny), Slovak holidays, Sundays, and birthdays from
your photos.

## Setup

    bundle install

## Usage

    bin/photocalendar -d public/uploads/calendar -y 2026 -o calendar-2026.pdf

Photos go in one directory, named `MM-DD-Name.jpg` (for example
`03-15-Jozef.jpg`), together with an optional `background.jpg` used as the
page background. `Name` may itself contain dashes.

Options:

- `-d`, `--dir PATH` — photo directory (default: `public/uploads/calendar`)
- `-y`, `--year YEAR` — year to render (default: next year)
- `-o`, `--output PATH` — output PDF path (default: `calendar-YEAR.pdf`)
- `--single-photo` / `--no-single-photo` — one centered photo per day (on by default)
- `--full-height-grid` / `--no-full-height-grid` — tall grid cells with centered month names (on by default)
