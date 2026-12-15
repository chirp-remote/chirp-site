#!/usr/bin/env bash
#
# Checks the Cloudflare rulesets in .cloudflare/rulesets/ before they are
# loaded, for what a typo would cost:
#
# 1. Each file is JSON, with rules that have a ref, an expression and an
#    action, and no ref appears twice in a file.
#
# 2. The block rule cannot lock the site out of itself. Cloudflare's
#    expressions cannot be evaluated here, so this reads the strings and
#    extensions the usechirp_block_probes rule matches and fails if any path
#    the built site serves, or the status API's, contains one.
#
# Usage: scripts/check-rulesets.sh <built-site-dir>
#
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 Fabrintek Engenharia Digital Ltda
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
site="${1:?usage: check-rulesets.sh <built-site-dir>}"
fail=0

for f in "$root"/.cloudflare/rulesets/*.json; do
	if ! jq -e '(.rules | length > 0) and all(.rules[]; has("ref") and has("expression") and has("action")) and ([.rules[].ref] | length == (unique | length))' "$f" >/dev/null; then
		echo "error: ${f#"$root"/}: every rule needs a ref, an expression and an action, and refs must differ" >&2
		fail=1
	fi
done

expr="$(jq -r '.rules[] | select(.ref == "usechirp_block_probes") | .expression' "$root/.cloudflare/rulesets/waf-custom.json")"
[ -n "$expr" ] || { echo "error: waf-custom.json has no usechirp_block_probes rule" >&2; exit 1; }

# Substrings: contains "..." and ends_with(..., "...").
mapfile -t needles < <(
	grep -oE '(contains|ends_with\(http\.request\.uri\.path,) *"[^"]+"' <<<"$expr" | sed -E 's/^[^"]*"//; s/"$//')
# Extensions: the set after "extension in".
mapfile -t exts < <(
	grep -oE 'extension in \{[^}]*\}' <<<"$expr" | grep -oE '"[^"]+"' | tr -d '"')
if [ "${#needles[@]}" -eq 0 ] || [ "${#exts[@]}" -eq 0 ]; then
	echo "error: could not read the block rule's strings and extensions" >&2
	exit 1
fi

# Every path a visitor can ask for: the files of the site as URLs, their
# directory forms, and what the status page asks of its API.
paths="$(
	cd "$site"
	find . -type f | sed 's|^\./|/|'
	find . -type f -name index.html | sed 's|^\./|/|; s|index\.html$||'
	printf '%s\n' / /v1/servers /v1/servers/example/history)"

while IFS= read -r p; do
	lp="$(tr '[:upper:]' '[:lower:]' <<<"$p")"
	for n in "${needles[@]}"; do
		case "$n" in
		"~")
			[[ "$lp" == *"~" ]] && { echo "error: $p is blocked by the block rule (ends with ~)" >&2; fail=1; } ;;
		*)
			[[ "$lp" == *"$n"* ]] && { echo "error: $p is blocked by the block rule (contains $n)" >&2; fail=1; } ;;
		esac
	done
	base="${lp##*/}"
	if [[ "$base" == *.* ]]; then
		ext="${base##*.}"
		for e in "${exts[@]}"; do
			[ "$ext" = "$e" ] && { echo "error: $p is blocked by the block rule (extension $e)" >&2; fail=1; }
		done
	fi
done <<<"$paths"

if [ "$fail" -eq 0 ]; then echo "rulesets: well formed, and the block rule leaves every page and asset alone"; fi
exit "$fail"
