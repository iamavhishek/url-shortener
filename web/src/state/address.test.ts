import { test } from "node:test";
import assert from "node:assert/strict";
import { webAddress } from "./address.ts";

test("addresses without https:// get it", () => {
  assert.equal(webAddress("example.com"), "https://example.com");
  assert.equal(
    webAddress(" www.example.com/a?b=c "),
    "https://www.example.com/a?b=c",
  );
  assert.equal(webAddress("example.com:8080/a"), "https://example.com:8080/a");
});

test("full addresses stay as typed", () => {
  for (const url of [
    "https://example.com/a",
    "http://localhost:3000",
    "HTTP://intranet/x",
  ])
    assert.equal(webAddress(url), url);
});

test("anything else is refused", () => {
  for (const text of [
    "",
    "hello",
    "two words.com",
    "https://",
    "javascript:alert(1)",
    "mailto:a@example.com", "a@example.com",
    "ftp://example.com",
  ])
    assert.equal(webAddress(text), null, text);
});
