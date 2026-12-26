import assert from "node:assert/strict";
import { chromium } from "playwright";

const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM || undefined,
});
const base = "http://127.0.0.1:8080";
const widths = process.argv.slice(2).map(Number);
try {
  for (const width of widths.length ? widths : [375, 1360]) {
    const page = await browser.newPage({
      viewport: { width, height: 850 },
      reducedMotion: "reduce",
    });
    page.setDefaultTimeout(5000);
    const errors: string[] = [];
    page.on("pageerror", (err) => errors.push(err.message));
    const button = (name: string) =>
      page.getByRole("button", { name, exact: true });
    const alias = "check-" + crypto.randomUUID().slice(0, 12);
    const destination = "https://example.org/" + alias;
    const input = page.getByLabel("Long URL");
    await page.goto(base);
    const heading = page.getByRole("heading", {
      level: 1,
      name: "Short links that are easy to share",
    });
    await heading.waitFor();
    assert.ok(await heading.isVisible());
    await input.waitFor();
    assert.ok(await input.isVisible());
    assert.equal(await page.locator(".headline-count").count(), 0);
    await page.getByText("Example report", { exact: true }).waitFor();
    assert.equal(await page.locator(".plot").count(), 1);
    assert.equal(await page.locator(".facts h3, #features h3").count(), 12);
    assert.equal(
      await page.getByText("Sample data", { exact: true }).count(),
      0,
    );
    assert.equal(
      await page.getByRole("button", { name: "Overview", exact: true }).count(),
      0,
    );
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    const clipped = await page
      .locator(".tile")
      .evaluateAll((tiles) =>
        tiles.filter((tile) => tile.scrollWidth > tile.clientWidth).length,
      );
    assert.equal(clipped, 0);
    console.log(width, "home passed");
    await button("Paste from clipboard").click();
    await page.getByText(/Paste directly/).waitFor();
    await input.fill(destination);
    await page.getByLabel("Custom alias").fill(alias);
    await button("Shorten link").click();
    await page.getByText(/Guest history clears/).waitFor();
    assert.equal(
      await page.locator("li a").getAttribute("href"),
      base + "/s/" + alias,
    );
    const linkBox = (await page.locator("li a").boundingBox())!;
    const copyBox = (await button("Copy link").boundingBox())!;
    assert.ok(linkBox.x + linkBox.width <= copyBox.x);
    await button("Copy link").click();
    await page.locator('[aria-label="Copied"], li [role=alert]').waitFor();
    await input.fill(destination);
    await page.getByLabel("Custom alias").fill(alias);
    await button("Shorten link").click();
    await page.getByText(/alias is taken/).waitFor();
    await page.getByLabel("Custom alias").fill(alias + "-retry");
    await button("Shorten link").click();
    await page.locator(".guest-results li").nth(1).waitFor();
    await page.reload();
    await button("Sign up").waitFor();
    assert.equal(await page.locator("li > .link-row").count(), 0);
    console.log(width, "guest passed");
    const email = alias + "@example.org";
    const password = crypto.randomUUID();
    async function account(
      action: string,
      address: string,
      secret: string,
    ) {
      await button(action).click();
      await page.getByLabel("Email").fill(address);
      await page.getByLabel("Password").fill(secret);
      await page.locator("dialog .primary").click();
    }
    const total = page.locator(".headline-count");
    await account("Sign up", email, password);
    await page.getByText(/first saved link/).waitFor();
    assert.equal(await total.innerText(), "0");
    await button("Explore sample data").click();
    await page.getByText("Sample data", { exact: true }).waitFor();
    const sampleTotal = await total.innerText();
    assert.notEqual(sampleTotal, "0");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    assert.ok((await page.locator(".plot").boundingBox())!.height >= 160);
    await page.getByLabel("Date range").selectOption("7");
    assert.notEqual(await total.innerText(), sampleTotal);
    const sampleDownload = page.waitForEvent("download");
    await button("Export CSV").click();
    assert.match((await sampleDownload).suggestedFilename(), /^snip-sample-/);
    await button("/s/summer-sale").click();
    assert.equal(
      await page.getByLabel("Filter by link").inputValue(),
      "summer-sale",
    );
    await button("Activity").click();
    await page.locator(".activity article").first().waitFor();
    await button("Links").click();
    await page.locator(".sample-link").first().click();
    await button("Overview").click();
    console.log(width, "demo passed");
    await button("Exit demo").click();
    assert.equal(await total.innerText(), "0");
    await button("New link").click();
    await input.fill(destination);
    await button("Custom alias").click();
    await page.getByLabel("Custom alias").fill(alias + "-saved");
    await button("Shorten link").click();
    await page.locator("li > .link-row").waitFor();
    await page.reload();
    await button("Links").click();
    await page.locator("li > .link-row").waitFor();
    // Simulate a JWT expiring, then allow the real refresh and retry.
    const expire = () =>
      page.route(
        "**/api/links",
        (route) => route.fulfill({ status: 401, json: { error: "Expired" } }),
        { times: 1 },
      );
    await expire();
    const retried = page.waitForResponse(
      (r) => r.url().endsWith("/api/links") && r.status() === 200,
    );
    await button("Refresh clicks").click();
    await retried;
    await page.context().clearCookies();
    await expire();
    await button("Refresh clicks").click();
    await button("Log in").waitFor();
    assert.equal(await page.locator("li > .link-row").count(), 0);
    await account("Log in", email, "incorrect-password");
    await page.getByText(/Incorrect email/).waitFor();
    await page.getByLabel("Password").fill(password);
    await page.locator("dialog .primary").click();
    await button("Links").click();
    await page.locator("li > .link-row").waitFor();
    await button("Log out").click();
    await button("Log in").waitFor();
    await heading.waitFor();
    assert.ok(await input.isVisible());
    assert.equal(await page.locator("li > .link-row").count(), 0);
    console.log(width, "sessions passed");
    await account("Sign up", "second-" + email, password);
    await page.getByText(/first saved link/).waitFor();
    assert.equal(await page.locator("li > .link-row").count(), 0);
    await button("Log out").click();
    await account("Log in", email, password);
    await button("Links").click();
    const saved = page.locator("li a");
    await saved.waitFor();
    const url = await saved.getAttribute("href");
    await page
      .context()
      .grantPermissions(["clipboard-read", "clipboard-write"]);
    await button("Copy link").click();
    await button("Copied").waitFor();
    assert.equal(
      await page.evaluate(() => navigator.clipboard.readText()),
      url,
    );
    await button("Tag campaign").click();
    await page.getByLabel("Source", { exact: true }).fill("newsletter");
    await page.getByLabel("Campaign", { exact: true }).fill("summer launch");
    await button("Copy tagged link").click();
    await page
      .locator("dialog .primary")
      .filter({ hasText: "Copied" })
      .waitFor();
    const tagged = await page.evaluate(() => navigator.clipboard.readText());
    assert.equal(new URL(tagged).searchParams.get("utm_source"), "newsletter");
    await page.keyboard.press("Escape");
    const visit = await page.request.get(tagged, {
      maxRedirects: 0,
      headers: {
        Referer: "https://www.example.net/story?private=yes",
        "User-Agent": "Mozilla/5.0 (iPhone) Mobile Safari/605.1",
      },
    });
    assert.equal(visit.status(), 302);
    assert.equal(visit.headers().location, destination);
    await button("Refresh clicks").click();
    await page
      .locator('li [title="Clicks"]')
      .filter({ hasText: /^1$/ })
      .waitFor();
    await button("View analytics").click();
    await page.getByText("example.net", { exact: true }).waitFor();
    await page.locator(".device-key").filter({ hasText: "Mobile" }).waitFor();
    await page.getByLabel("Date range").selectOption("7");
    await page.getByText("Over 7 days").waitFor();
    await page.getByLabel("Referrers breakdown").selectOption("campaigns");
    await page.getByText("summer launch", { exact: true }).waitFor();
    const downloading = page.waitForEvent("download");
    await button("Export CSV").click();
    const file = await downloading;
    const csv = await (
      await import("node:fs/promises")
    ).readFile(await file.path(), "utf8");
    assert.ok(
      csv.includes("summer launch") &&
        csv.includes("example.net") &&
        !csv.includes("private=yes"),
    );
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await page.request.get(tagged, {
      maxRedirects: 0,
      headers: { "User-Agent": "TestBot/1.0" },
    });
    await button("Refresh clicks").click();
    await page.locator(".headline-count").filter({ hasText: /^2$/ }).waitFor();
    await page.getByLabel("Exclude likely bots").check();
    await page.locator(".headline-count").filter({ hasText: /^1$/ }).waitFor();
    await button("Activity").click();
    await page.getByText("newsletter · summer launch").waitFor();
    await page.getByText("Safari · iOS").waitFor();
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await button("Links").click();
    await page.getByLabel("Search links").fill("not-a-match-123");
    await page.getByText("No matching links").waitFor();
    await page.getByLabel("Search links").fill("");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    console.log(width, "analytics and CSV passed");
    page.once("dialog", (dialog) => dialog.accept());
    await button("Delete link").click();
    await page.getByText(/first saved link/).waitFor();
    assert.equal(
      (await page.request.get(url!, { maxRedirects: 0 })).status(),
      404,
    );
    await button("Log out").click();
    await button("Log in").waitFor();
    await heading.waitFor();
    assert.ok(await input.isVisible());
    console.log(width, "library passed");
    await button("Log in").focus();
    await page.keyboard.press("Tab");
    await page.waitForFunction(
      () => document.activeElement?.textContent === "Sign up",
    );
    assert.notEqual(
      await button("Sign up").evaluate(
        (el) => getComputedStyle(el).outlineStyle,
      ),
      "none",
    );
    await page.keyboard.press("Enter");
    await page.waitForFunction(
      () =>
        document.activeElement instanceof HTMLInputElement &&
        document.activeElement.name === "email",
    );
    await page.keyboard.press("Escape");
    await page.waitForFunction(
      () => document.activeElement?.textContent === "Sign up",
    );
    assert.equal(
      await button("Sign up").evaluate(
        (el) => getComputedStyle(el).transitionDuration,
      ),
      "0s",
    );
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    console.log(width, "keyboard passed");

    assert.deepEqual(errors, []);
    await page.close();
  }
} finally {
  await browser.close();
}
