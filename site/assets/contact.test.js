// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (C) 2026 Fabrintek Engenharia Digital Ltda

import { describe, expect, test } from "bun:test";
import { readdirSync, readFileSync, statSync } from "fs";
import { join, resolve } from "path";

// security@usechirp.app is Chirp's public address for security and conduct
// reports, the one its repository gives too. Cloudflare Email Routing
// forwards it to Fabrintek, whose own address is not published here.
const SITE = resolve(import.meta.dir, "..");
const files = [];
(function walk(dir) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p);
    else if (/\.(html|js|txt)$/.test(name) && !name.endsWith(".test.js")) files.push(p);
  }
})(SITE);

describe("security contact", () => {
  test("security.txt names security@usechirp.app", () => {
    const txt = readFileSync(join(SITE, ".well-known/security.txt"), "utf8");
    expect(txt).toContain("Contact: mailto:security@usechirp.app\n");
  });

  for (const f of files) {
    test(`${f.slice(SITE.length + 1)} gives no other security address`, () => {
      const found = readFileSync(f, "utf8").match(/security@[a-z0-9.-]*[a-z0-9]/gi) || [];
      expect(found.filter(a => a !== "security@usechirp.app")).toEqual([]);
    });
  }
});
