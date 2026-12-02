// SPDX-License-Identifier: AGPL-3.0-only
// Copyright (C) 2026 Fabrintek Engenharia Digital Ltda

import { describe, expect, test } from "bun:test";
import { createRequire } from "module";

const { metaLine } = createRequire(import.meta.url)("./status.js");

describe("the status page's line under a server's name", () => {
  test("shows operator, region and host when the API sends them", () => {
    const s = { operator: "Acme", region: "BR", url: "https://x.example.net:8443/p", behind_cdn: true };
    expect(metaLine(s, "behind a CDN")).toBe("Acme · BR · x.example.net:8443 · behind a CDN");
  });

  test("leaves out the fields the API does not send", () => {
    expect(metaLine({ id: "a" }, "cdn")).toBe("");
    expect(metaLine({ region: "BR" }, "cdn")).toBe("BR");
    expect(metaLine({ operator: "Acme" }, "cdn")).toBe("Acme");
    expect(metaLine({ behind_cdn: true }, "cdn")).toBe("cdn");
  });

  test("ignores null, empty and non-text values", () => {
    const s = { operator: null, region: "", url: 5 };
    expect(metaLine(s, "cdn")).toBe("");
  });

  test("shows an address that is not a URL as it is", () => {
    expect(metaLine({ url: "not a url" }, "cdn")).toBe("not a url");
  });

  test("an entry with only the remaining fields gives an empty line", () => {
    const s = { id: "a", kind: "node", new: false, listing: "listed", state: "up", latency_ms: 40, uptime: {} };
    expect(metaLine(s, "cdn")).toBe("");
  });
});
