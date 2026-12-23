# usechirp.app

How the site is checked and which headers it is served with. It is published to
GitHub Pages, with Cloudflare in front.

## The headers

The site is static and served by GitHub Pages, which sets no custom headers.
Each page carries its Content-Security-Policy in a `<meta>` tag instead, and
that cannot hold `frame-ancestors`, the rule that stops another site from
framing the page. So Cloudflare's proxy sits in front of GitHub Pages and adds
the headers, from
[`.cloudflare/rulesets/response-headers.json`](../.cloudflare/rulesets/response-headers.json):

| Header | Value | Why |
| --- | --- | --- |
| `Content-Security-Policy` | the pages' policy, plus `frame-ancestors 'none'` | no framing, so no clickjacking of the link page |
| `X-Frame-Options` | `DENY` | the same, for browsers that predate `frame-ancestors` |
| `X-Content-Type-Options` | `nosniff` | a file is only ever what its type says |
| `Referrer-Policy` | `no-referrer` | as the `<meta>` tag already says |
| `Cross-Origin-Opener-Policy` | `same-origin` | a page that opens the site keeps no handle on it |
| `Cross-Origin-Resource-Policy` | `same-origin` | other sites cannot embed its files |
| `Permissions-Policy` | camera, microphone, geolocation, display capture, USB and payment off | the site needs none of them |

The status page, `/status/`, is the one exception to a single policy. It reads
the status service's API, so a second rule, `usechirp_status_csp`, replaces the
policy there with the same one plus `connect-src https://status.usechirp.app`.
Every other page, the link page above all, still connects to nothing.
`scripts/check-site.sh` fails if the two policies differ by anything else.

`Strict-Transport-Security` is sent too, and `scripts/check-live-site.sh` checks
it with the ruleset's headers.

Both policies are enforced, the header's and the `<meta>` tag's, so a page
served without Cloudflare (a misconfigured DNS, a preview) keeps every rule but
`frame-ancestors`. `scripts/check-site.sh`, run in CI, fails if the two differ
by anything else, and if `site/` uses an HTML sink: the pages require Trusted
Types, which keeps sinks out in the browsers that enforce them, and the check
keeps them out of the source for the rest.

## The checks

- `scripts/check-site.sh`, on every pull request, checks the source.
- `scripts/check-live-site.sh`, after each deploy and weekly, fetches the pages
  and scripts from usechirp.app and fails unless they match what
  `scripts/build-site.sh` makes of the repository byte for byte, with every
  header in `response-headers.json`. It also requires `www.usechirp.app` to
  redirect every path to the same path on `usechirp.app`, with the same headers.
