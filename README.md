# usechirp.app

[![CodeScene Average Code Health](https://codescene.io/projects/87775/status-badges/average-code-health)](https://codescene.io/projects/87775)

The website of [Chirp](https://github.com/chirp-remote/chirp): remote help between two
people who trust each other, with nothing to install and no account.

The pages are in `site/`. `scripts/build-site.sh` assembles them into `_site/`,
adding the fonts and the icon the app embeds, fetched from the Chirp commit
`chirp-assets.lock` pins and checked against its SHA-256. The link page is tested
against the link cases Chirp keeps, at the commit `test/chirp-vectors.lock` pins.

```bash
./scripts/build-site.sh && python3 -m http.server -d _site 8000
```

```bash
./scripts/check-site.sh && (cd site && bun test) && ./scripts/test-fetch-chirp-assets.sh
```

Pushes to `main` are published to GitHub Pages and then checked against what
usechirp.app serves. [docs/website.md](docs/website.md) covers the
security headers and the checks.

## Issue and pull request titles

Every title follows `type(scope): description`. The scope is optional, in lower
case, and names the area touched. Add `!` before the colon for a breaking change.

| Type | For |
| --- | --- |
| `feat` | a new capability, or a request for one |
| `bug` | a defect report; issues only |
| `fix` | the correction of a defect; pull requests |
| `docs` | documentation; `docs(decision)` for a decision to be made |
| `refactor` | a code change with no change in behaviour |
| `perf` | a performance improvement |
| `test` | tests only |
| `build` | the build, packaging and dependencies (`build(deps)`) |
| `ci` | workflows and their actions (`ci(deps)`) |
| `style` | formatting only |
| `chore` | maintenance that fits none of the above |
| `revert` | the undoing of an earlier change |

The `PR title` check validates pull requests. Issues are not checked, so choose
the type when opening one.

## Licence

AGPL-3.0-only, as Chirp is. Copyright © 2026 Fabrintek Engenharia Digital Ltda.
Contributions follow Chirp's
[CONTRIBUTING.md](https://github.com/chirp-remote/chirp/blob/main/CONTRIBUTING.md)
and [LICENSING.md](https://github.com/chirp-remote/chirp/blob/main/LICENSING.md).
