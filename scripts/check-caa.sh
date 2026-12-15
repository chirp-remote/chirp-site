#!/usr/bin/env bash
#
# Checks that usechirp.app publishes CAA records, so only the certificate
# authorities the site uses can issue for it: Let's Encrypt (GitHub Pages),
# and Google Trust Services and SSL.com (Cloudflare's edge certificate).
# Cloudflare adds the records of its own CAs by itself once the zone has any
# CAA record, but GitHub Pages' is ours to name. A zone with none lets any CA
# issue, which is what a CAA record exists to prevent.
#
# The records are DNS, not a ruleset, so no file here holds them; see
# docs/website.md. Run weekly by site-live.yml, not on every deploy: a missing
# record is drift to fix, not a reason to hold a release.
#
# Usage: scripts/check-caa.sh
#
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 Fabrintek Engenharia Digital Ltda
set -euo pipefail

domain="${SITE_DOMAIN:-usechirp.app}"
caa="$(dig +short CAA "$domain" @1.1.1.1)"
fail=0

for want in 'issue "letsencrypt.org"' 'issue "pki.goog'; do
	if ! grep -qF "$want" <<<"$caa"; then
		echo "error: $domain has no CAA record with: $want" >&2
		fail=1
	fi
done
# Without iodef, a CA that refuses a request has no one to tell.
if ! grep -qF 'iodef "mailto:' <<<"$caa"; then
	echo "error: $domain has no CAA iodef record" >&2
	fail=1
fi
if [ "$fail" -ne 0 ]; then
	echo "$caa" >&2
	exit 1
fi
echo "$domain: CAA records name the certificate authorities in use"
