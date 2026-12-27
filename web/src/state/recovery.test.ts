import { test } from "node:test";
import assert from "node:assert/strict";
import { resetToken } from "./recovery.ts";

test("the reset token is read from the part after #", () => {
  assert.equal(resetToken("#token=abc-_123"), "abc-_123");
  for (const hash of ["", "#", "#token=", "#other=abc"])
    assert.equal(resetToken(hash), "", hash);
});
