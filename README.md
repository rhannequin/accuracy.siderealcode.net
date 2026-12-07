# accuracy.siderealcode.net

Source of [accuracy.siderealcode.net](https://accuracy.siderealcode.net/), a page in English and French that compares [Astronoby](https://github.com/rhannequin/astronoby) with [Opale](https://opale.imcce.fr/), the ephemeris service of the Paris Observatory.

Astronoby runs the comparison with `rake accuracy:compare` and attaches the result, `accuracy-report.json`, to each of its GitHub releases. This repository reads the reports of every release and renders them with Ruby and ERB: the latest one in detail, and a history of the largest difference of each check in each release. The sentences of the page live in `locales/en.yml` and `locales/fr.yml`. The build fails when the French file has no name for a check, a body or an event of a report, so that the French page never falls back to English, and CI builds the page from the release reports on every pull request to catch it. It also fails on a report whose `schema_version` it does not read: when Astronoby changes the format of its report, this repository has to learn the new one before the page can update.

## Usage

```sh
bundle install
bundle exec rake          # tests and Standard
bundle exec rake build    # fetch the release reports and build _site
```

To build from reports that no release has yet, for example one written by `rake accuracy:compare` in a local checkout of Astronoby, give their paths separated by commas:

```sh
REPORT=../astronoby/tmp/accuracy/report.json bundle exec rake build
```

## Deployment

GitHub Actions deploys the page to GitHub Pages on pushes to `main`, when Astronoby publishes a release, every Monday, and on demand. As long as no release of Astronoby has a report, the build passes and deploys nothing.

On each release, the Accuracy workflow of Astronoby sends a `release` repository dispatch here. It needs the `ACCURACY_SITE_TOKEN` secret in Astronoby: a fine-grained token with read and write access to the contents of this repository only. GitHub turns off scheduled workflows after 60 days without activity, so the Monday build is only a fallback.

In the Pages settings of this repository, the source is GitHub Actions and the custom domain is `accuracy.siderealcode.net`, with a CNAME record from that name to `rhannequin.github.io`. The page links its styles and the other language with relative paths, so it also works from `rhannequin.github.io/accuracy.siderealcode.net/` before the domain is set.

## Credit

The reference data comes from OPALE, the Space Service of the Paris Observatory, under the [Licence Ouverte 2.0](https://www.etalab.gouv.fr/licence-ouverte-open-licence/).
