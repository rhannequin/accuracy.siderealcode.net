# accuracy.siderealcode.net

Source of [accuracy.siderealcode.net](https://accuracy.siderealcode.net/), pages in English and French that show how close [Astronoby](https://github.com/rhannequin/astronoby) and the gems it depends on are to their references. Astronoby is compared with [Opale](https://opale.imcce.fr/), the ephemeris service of the Paris Observatory, at the root of the site. [Ephem](https://github.com/rhannequin/ruby-ephem), [iers](https://github.com/rhannequin/iers) and [Horologium](https://github.com/rhannequin/horologium) each have their own page, at `/ephem/`, `/iers/` and `/horologium/`.

Each library runs its comparison and attaches the result, `accuracy-report.json`, to each of its GitHub releases. This repository reads the reports of every release of the four libraries and renders one page per library with Ruby and ERB: the latest report in detail, and a history of the largest difference of each check in each release. Astronoby has its own template, built around positions, phases and events. The other libraries share one, which lists every quantity of every check with its reference data. The sentences of the pages live in `locales/en.yml` and `locales/fr.yml`. The build fails when the French file has no name for a check, a body, a quantity or an event of a report, so that the French pages never fall back to English, and CI builds the pages from the release reports on every pull request to catch it. It also fails on a report whose `schema_version` it does not read, or whose library has no page: when a library changes the format of its report, this repository has to learn the new one before the pages can update.

## Usage

```sh
bundle install
bundle exec rake          # tests and Standard
bundle exec rake build    # fetch the release reports and build _site
```

To build from reports that no release has yet, for example those written in local checkouts of the libraries, give their paths separated by commas:

```sh
REPORT=../astronoby/tmp/accuracy/report.json,../iers/tmp/accuracy/report.json bundle exec rake build
```

## Deployment

GitHub Actions deploys the pages to GitHub Pages on pushes to `main`, when Astronoby publishes a release, every Monday, and on demand. A library appears once one of its releases has a report. As long as no release of Astronoby has one, the root page does not exist, and the build passes and deploys nothing.

On each release, the Accuracy workflow of Astronoby sends a `release` repository dispatch here. It needs the `ACCURACY_SITE_TOKEN` secret in Astronoby: a fine-grained token with read and write access to the contents of this repository only. GitHub turns off scheduled workflows after 60 days without activity, so the Monday build is only a fallback. The other libraries do not send this dispatch, so their new releases appear at the Monday build, or when the workflow is run by hand.

In the Pages settings of this repository, the source is GitHub Actions and the custom domain is `accuracy.siderealcode.net`, with a CNAME record from that name to `rhannequin.github.io`. The pages link their styles, the other language and the other libraries with relative paths, so they also work from `rhannequin.github.io/accuracy.siderealcode.net/` before the domain is set.

## Credit

The reference data comes from OPALE, the Space Service of the Paris Observatory, under the [Licence Ouverte 2.0](https://www.etalab.gouv.fr/licence-ouverte-open-licence/).
