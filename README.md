# Vikunja Stats

Scripts that generate statistics about the [Vikunja](https://github.com/go-vikunja/vikunja)
project and plot them as graphs, modelled after [curl's stats](https://github.com/curl/stats).

## Graphs

![Commits](svg/commits-over-time.svg)
![Commits per month](svg/commits-per-month.svg)
![Contributors](svg/contributors-over-time.svg)
![Merged pull requests](svg/prs-merged-over-time.svg)
![Fixed and introduced security vulnerabilities](svg/vulns-per-month.svg)

A GitHub Actions workflow regenerates them on the 1st and 15th of each month.

## Usage

    make          # render all graphs into svg/
    make update   # refresh the Vikunja clone and the GitHub data, then render

The first run clones Vikunja's history into `vikunja.git` and fetches pull
requests and security advisories through `gh`, which has to be logged in.
Both are cached in `tmp/` until the next `make update`.

`devenv shell` provides gnuplot, jq, gh and make.

## How it works

Each graph has a script that prints CSV and a gnuplot file of the same name
that turns the CSV into an SVG:

    ./commits-over-time.sh vikunja.git > tmp/commits-over-time.csv
    gnuplot -c commits-over-time.plot tmp > svg/commits-over-time.svg

| Graph | Source | Shows |
|---|---|---|
| `commits-over-time` | git | Total commits, split into people and bots |
| `commits-per-month` | git | Commits per month, stacked into people and bots |
| `contributors-over-time` | git | Distinct human commit authors, counted from their first commit |
| `prs-merged-over-time` | GitHub | Pull requests merged per month, split into people, dependency bots and other bots |
| `vulns-per-month` | GitHub, git tags | Vulnerabilities per month, by the release that fixed them and the release that introduced them |

## Caveats

- Pull requests start in March 2025. Before that, Vikunja was developed on Gitea.
- A vulnerability only counts as introduced when its advisory names a first
  affected version, such as `>= 0.19.0`. Advisories that only give an upper
  bound are left out of those bars.
- Commit authors are told apart by name. Add people who committed under more
  than one name to `mailmap`, and new bot accounts to `bots.txt` (one lowercase
  regular expression per line).

## Adding a graph

Add `<name>.sh` and `<name>.plot`, a rule for `tmp/<name>.csv` in the
`Makefile`, and the name to `GRAPHS`.
