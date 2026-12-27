import assert from "node:assert/strict";
import { chromium } from "playwright";
import type { Page } from "playwright";
import { readFile } from "node:fs/promises";
import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import jsQR from "jsqr";

// Draws an image in the page and reads the QR code in it.
async function decode(page: Page, src: string) {
  const { data, size } = await page.evaluate(async (source) => {
    const image = new Image();
    image.src = source;
    await image.decode();
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = 480;
    const context = canvas.getContext("2d")!;
    context.drawImage(image, 0, 0, 480, 480);
    return {
      data: [...context.getImageData(0, 0, 480, 480).data],
      size: 480,
    };
  }, src);
  return jsQR(new Uint8ClampedArray(data), size, size)?.data;
}

async function checkQr(page: Page, url: string) {
  const open = page.getByRole("button", { name: "Show QR code", exact: true });
  await open.click();
  const dialog = page.getByRole("dialog", { name: "QR code" });
  await dialog.waitFor();
  const box = (await dialog.boundingBox())!;
  const { width, height } = page.viewportSize()!;
  assert.ok(box.x >= 0 && box.x + box.width <= width);
  assert.ok(box.y >= 0 && box.y + box.height <= height);
  const actions = (await dialog.locator(".qr-actions").boundingBox())!;
  const last = (await dialog.getByRole("button").last().boundingBox())!;
  assert.ok(last.x + last.width <= actions.x + actions.width + 0.5);
  for (const type of ["PNG", "SVG"]) {
    const waiting = page.waitForEvent("download");
    await dialog.getByRole("button", { name: "Download " + type }).click();
    const file = await waiting;
    assert.ok(file.suggestedFilename().endsWith("." + type.toLowerCase()));
    const bytes = await readFile(await file.path());
    const mime = type === "PNG" ? "image/png" : "image/svg+xml";
    const src = `data:${mime};base64,${bytes.toString("base64")}`;
    assert.equal(await decode(page, src), url);
  }
  await page.keyboard.press("Escape");
  await dialog.waitFor({ state: "detached" });
  assert.ok(await open.evaluate((el) => el === document.activeElement));
}

// The linked site. Playwright can't fake favicon requests, so this one is real.
let icon = false;
const site = createServer((request, response) => {
  response.setHeader("Cache-Control", "no-store");
  if (!icon || request.url !== "/favicon.ico") response.writeHead(404).end();
  else
    response
      .setHeader("Content-Type", "image/svg+xml")
      .end('<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32"/>');
}).listen(0, "127.0.0.1");
await new Promise((done) => site.once("listening", done));
const siteUrl = `http://127.0.0.1:${(site.address() as AddressInfo).port}/`;

const browser = await chromium.launch({
  executablePath: process.env.CHROMIUM || undefined,
});
const base = process.env.BASE_URL || "http://127.0.0.1:8080";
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
    const logOut = async () => {
      const popup = page.getByRole("dialog", { name: "Log out?" });
      const choose = (name: string) =>
        popup.getByRole("button", { name, exact: true }).click();
      await button("Log out").click();
      await choose("Cancel");
      await popup.waitFor({ state: "detached" });
      // Still logged in, so the button is there to use again.
      await button("Log out").click();
      await choose("Log out");
    };
    const link = (name: string) =>
      page.getByRole("link", { name, exact: true });
    const tab = (name: string) =>
      page.locator(".sidebar nav").getByRole("link", { name, exact: true });
    const choose = async (name: string) => {
      await button("More actions").click();
      await page.getByRole("menuitem", { name, exact: true }).click();
    };
    const at = (path: string) => page.waitForURL(base + path);
    const alias = "check-" + crypto.randomUUID().slice(0, 12);
    const destination = siteUrl + alias;
    icon = false;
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
    assert.equal(await page.locator(".clicks-total b").count(), 0);
    await page.getByText("Example report", { exact: true }).waitFor();
    assert.equal(await page.locator(".plot").count(), 1);
    assert.equal(await page.locator(".facts h3, #features h3").count(), 12);
    assert.equal(
      await page.getByText("Sample data", { exact: true }).count(),
      0,
    );
    assert.equal(
      await tab("Activity").count(),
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
    await input.fill("hello");
    await button("Shorten link").click();
    await page.getByText(/Enter a web address/).waitFor();
    assert.equal(await page.locator(".guest-results").count(), 0);
    await input.fill(destination);
    await page.getByLabel("Custom alias").fill(alias);
    await button("Shorten link").click();
    await page.getByText(/Guest history clears/).waitFor();
    assert.equal(
      await page.locator("li a").getAttribute("href"),
      base + "/" + alias,
    );
    const linkBox = (await page.locator("li a").boundingBox())!;
    const copyBox = (await button("Copy link").boundingBox())!;
    assert.ok(linkBox.x + linkBox.width <= copyBox.x);
    await button("Copy link").click();
    await page.locator('[aria-label="Copied"], li [role=alert]').waitFor();
    await checkQr(page, base + "/" + alias);
    await input.fill(destination);
    await page.getByLabel("Custom alias").fill(alias);
    await button("Shorten link").click();
    await page.getByText(/alias is taken/).waitFor();
    await page.getByLabel("Custom alias").fill(alias + "-retry");
    await button("Shorten link").click();
    await page.locator(".guest-results li").nth(1).waitFor();
    await page.reload();
    await link("Sign up").waitFor();
    assert.equal(await page.locator("li > .link-row").count(), 0);
    console.log(width, "guest passed");
    // Anyone can report a link, read the policy and ask for a new password.
    await link("Report a link").click();
    await at("/report");
    await page.getByLabel("Short link").fill(base + "/nothing-" + alias);
    await button("Send report").click();
    await page.getByText(/can’t find that link/).waitFor();
    await page.getByLabel("Short link").fill(base + "/" + alias);
    await page.getByRole("radio", { name: "Spam" }).check();
    await page.getByLabel("Details (optional)").fill("From a browser test");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await button("Send report").click();
    await page.getByRole("heading", { name: "Thanks for telling us" }).waitFor();
    await link("Privacy policy").click();
    await at("/privacy");
    assert.equal(await page.title(), "Privacy policy · Snip");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await link("Log in").click();
    await link("Forgot password?").click();
    await at("/forgot");
    await page.getByLabel("Email").fill("nobody@example.org");
    await button("Send link").click();
    await page.getByRole("heading", { name: "Check your email" }).waitFor();
    await button("try again").click();
    assert.equal(
      await page.getByLabel("Email").inputValue(),
      "nobody@example.org",
    );
    await page.goto(base + "/reset");
    await page.getByRole("heading", { name: "This link is incomplete" }).waitFor();
    // Only the part after # differs, so load the page anew.
    await page.goto("about:blank");
    await page.goto(base + "/reset#token=wrong");
    await page.getByLabel("New password").fill("a-new-password");
    await button("Save password").click();
    await page.getByText(/no longer works/).waitFor();
    const missing = await page.goto(base + "/nothing-" + alias);
    assert.equal(missing?.status(), 404);
    await page.getByRole("heading", { name: "This link doesn’t exist" }).waitFor();
    await link("Go to Snip").click();
    await link("Sign up").waitFor();
    console.log(width, "public pages passed");
    const email = alias + "@example.org";
    const password = crypto.randomUUID();
    async function fill(address: string, secret: string) {
      await page.getByLabel("Email").fill(address);
      await page.getByLabel("Password").fill(secret);
      await button("Show").click();
      assert.equal(
        await page.getByLabel("Password").getAttribute("type"),
        "text",
      );
      assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
      await page.locator(".auth-form .primary").click();
    }
    async function signUp(address: string) {
      await link("Sign up").click();
      await at("/signup");
      assert.equal(await page.title(), "Sign up · Snip");
      await page.getByLabel("First name").fill("Asha");
      await page.getByLabel("Last name").fill("Rai");
      await page.getByLabel("Phone").fill("123");
      await fill(address, password);
      await page.getByText(/7 to 15 digits/).waitFor();
      await page.getByLabel("Phone").fill("+1 (555) 010-0199");
      await page.locator(".auth-form .primary").click();
      await at("/dashboard");
    }
    async function logIn(address: string, secret: string) {
      await link("Log in").click();
      await at("/login");
      await fill(address, secret);
    }
    const total = page.locator(".clicks-total b");
    // Both pages open directly, and what was typed survives switching.
    await page.goto(base + "/login");
    await page.getByLabel("Email").fill(email);
    await link("Sign up").click();
    assert.equal(await page.getByLabel("Email").inputValue(), email);
    await page.goBack();
    await at("/login");
    // The features slide with the buttons, the dots and a swipe.
    const slide = (name: string) =>
      page.waitForFunction((title) => {
        const list = document.querySelector(".slider ul")!;
        const box = list.getBoundingClientRect();
        const item = [...list.children].find((li) =>
          li.textContent!.includes(title),
        )!;
        return Math.abs(item.getBoundingClientRect().left - box.left) < 2;
      }, name);
    const features = page.getByRole("region", { name: "What you can do with Snip" });
    assert.equal(await features.getByRole("listitem").count(), 5);
    const room = (await page.locator(".auth-aside").boundingBox())!;
    assert.ok((await features.locator(".art-qr svg").boundingBox())!.width > 120);
    const shown = (await features.boundingBox())!;
    assert.ok(shown.x >= room.x + 16);
    assert.ok(shown.x + shown.width <= room.x + room.width - 16);
    await slide("See every click");
    await button("Next feature").click();
    await slide("Links people can read");
    await button("Ask your AI assistant").click();
    await slide("Ask your AI assistant");
    await button("Next feature").click();
    await slide("See every click");
    await features
      .getByRole("list")
      .evaluate((list) => list.scrollTo({ left: list.clientWidth * 2 }));
    await page
      .locator('.slider-dots [aria-label="A QR code for every link"][aria-current]')
      .waitFor();
    await link("Snip").click();
    await at("/");
    await signUp(email);
    const start = page.getByRole("heading", { name: "Let’s get your first click" });
    await start.waitFor();
    // New accounts get steps, not zeros and empty charts.
    assert.equal(await page.locator(".clicks, .plot").count(), 0);
    await tab("Activity").click();
    await page.getByText("Your clicks will be listed here").waitFor();
    await tab("Home").click();
    await button("Explore sample data").click();
    await page.getByText("Sample data", { exact: true }).waitFor();
    await page.locator(".tips li").first().waitFor();
    assert.equal(await page.locator(".top-links li .spark").count(), 5);
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    const sampleTotal = await total.innerText();
    assert.notEqual(sampleTotal, "0");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    assert.ok((await page.locator(".clicks-plot").boundingBox())!.height >= 120);
    await page.getByLabel("Date range").selectOption("7");
    assert.notEqual(await total.innerText(), sampleTotal);
    const sampleDownload = page.waitForEvent("download");
    await button("Export CSV").click();
    assert.match((await sampleDownload).suggestedFilename(), /^snip-sample-/);
    // Every link opens on its own page.
    await page.locator(".top-links").getByText("/summer-sale").click();
    await at("/dashboard/links/summer-sale");
    await page.getByRole("heading", { name: "/summer-sale" }).waitFor();
    assert.equal(await page.locator(".top-links").count(), 0);
    await page.getByLabel("Date range").selectOption("all");
    await page.getByRole("heading", { name: "Clicks of all time" }).waitFor();
    await tab("Activity").click();
    await page.locator(".activity article").first().waitFor();
    await tab("Links").click();
    await page.locator(".sample-link").first().click();
    await at("/dashboard/links/summer-sale");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await button("All links").click();
    await at("/dashboard/links");
    await tab("Links").click();
    console.log(width, "demo passed");
    await button("Exit demo").click();
    await tab("Home").click();
    await start.waitFor();
    // Creating from Home opens the form on the Links page.
    await button("Create a link").click();
    await at("/dashboard/links");
    assert.ok(await input.evaluate((el) => el === document.activeElement));
    await input.fill(destination);
    await page.getByLabel("Custom alias").fill(alias + "-saved");
    await button("Shorten link").click();
    // The new link is shown right away, ready to copy or scan.
    const created = page.locator(".create .made");
    const savedUrl = `${base}/${alias}-saved`;
    assert.equal(
      await created.getByRole("link").getAttribute("href"),
      savedUrl,
    );
    await created.getByRole("button", { name: "Show QR code" }).click();
    await page.getByRole("dialog", { name: "QR code" }).waitFor();
    await page.keyboard.press("Escape");
    await page.getByRole("dialog", { name: "QR code" }).waitFor({
      state: "detached",
    });
    assert.ok(await created.isVisible());
    await page.locator("li > .link-row").waitFor();
    await button("New link").click();
    assert.equal(await input.count(), 0);
    // Without an icon the site's first letter stays.
    assert.equal(await page.locator("li .site").innerText(), "1");
    icon = true;
    // A refresh stays on the same page.
    await page.reload();
    await page.locator("li > .link-row").waitFor();
    await page.locator("li .site img").waitFor();
    assert.equal(await page.locator("li .site").innerText(), "");
    await tab("Home").click();
    await at("/dashboard");
    await page
      .getByRole("heading", { name: "Your link is ready to share" })
      .waitFor();
    assert.equal(await input.count(), 0);
    await button("New link").click();
    await at("/dashboard/links");
    await input.fill(destination);
    await button("Shorten link").click();
    const card = page.locator(".create .made");
    assert.match(
      (await card.getByRole("link").getAttribute("href"))!,
      /:\d+\/[\w-]{8}$/,
    );
    await card.getByRole("button", { name: "Copy link" }).waitFor();
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await button("Dismiss").click();
    assert.equal(await card.count(), 0);
    // Leave one saved link for the steps below.
    await button("Close form").click();
    await button("More actions").first().click();
    await page.getByRole("menuitem", { name: "Delete link" }).click();
    await button("Delete link").click();
    await page.locator("dialog").waitFor({ state: "detached" });
    assert.equal(await page.locator("li > .link-row").count(), 1);
    await tab("Home").click();
    await at("/dashboard");
    await page.goBack();
    await at("/dashboard/links");
    await page.locator("li > .link-row").waitFor();
    await page.goForward();
    await at("/dashboard");
    await page.goto(base + "/dashboard/nope");
    await at("/dashboard");
    await tab("Links").click();
    await page.locator("li > .link-row").waitFor();
    // The alias is the part people look for, so it must not be cut off.
    assert.ok(
      await page
        .locator(".link-main a")
        .evaluate((el) => el.scrollWidth <= el.clientWidth),
    );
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
    // The login page takes the place of the page that needs an account.
    const logInPage = page.getByRole("heading", { name: "Log in" });
    await logInPage.waitFor();
    await at("/dashboard/links");
    assert.equal(await page.locator("li > .link-row").count(), 0);
    await fill(email, "incorrect-password");
    await page.getByText(/Incorrect email/).waitFor();
    await page.getByLabel("Password").fill(password);
    await page.locator(".auth-form .primary").click();
    // The expired session kept the address, so login returns to Links.
    await page.locator("li > .link-row").waitFor();
    await at("/dashboard/links");
    await logOut();
    await link("Log in").waitFor();
    await at("/");
    await heading.waitFor();
    assert.ok(await input.isVisible());
    assert.equal(await page.locator("li > .link-row").count(), 0);
    console.log(width, "sessions passed");
    await signUp("second-" + email);
    await start.waitFor();
    assert.equal(await page.locator("li > .link-row").count(), 0);
    await logOut();
    await logIn(email, password);
    await at("/dashboard");
    await tab("Links").click();
    const url = `${base}/${alias}-saved`;
    await page.locator("li a").waitFor();
    await page
      .context()
      .grantPermissions(["clipboard-read", "clipboard-write"]);
    await button("Copy link").click();
    await button("Copied").waitFor();
    assert.equal(
      await page.evaluate(() => navigator.clipboard.readText()),
      url,
    );
    await checkQr(page, url!);
    await choose("Tag campaign");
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
      .locator("li .link-clicks")
      .filter({ hasText: /^1$/ })
      .waitFor();
    await choose("View analytics");
    await page.locator(".ranks").getByText("example.net").waitFor();
    await at(`/dashboard/links/${alias}-saved`);
    // The address from before the pages were merged still works.
    await page.goto(`${base}/dashboard/analytics?link=${alias}-saved`);
    await at(`/dashboard/links/${alias}-saved`);
    await page.locator(".ranks").getByText("example.net").waitFor();
    await page.locator(".ranks").getByText("Mobile").waitFor();
    await page.getByLabel("Date range").selectOption("7");
    await page.getByRole("heading", { name: "Clicks in the last 7 days" }).waitFor();
    await button("Campaigns").click();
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
    await page.locator(".clicks-total b").filter({ hasText: /^2$/ }).waitFor();
    await page.getByLabel("Hide bots").check();
    await page.locator(".clicks-total b").filter({ hasText: /^1$/ }).waitFor();
    await tab("Activity").click();
    await page.getByText("newsletter · summer launch").waitFor();
    await page.getByText("Safari · iOS").waitFor();
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await tab("Links").click();
    await page.getByLabel("Search links").fill("not-a-match-123");
    await page.getByText("No matching links").waitFor();
    await button("Clear search").click();
    await page.locator("li > .link-row").first().waitFor();
    await page.getByLabel("Search links").fill("");
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    console.log(width, "analytics and CSV passed");
    await tab("Home").click();
    // Come back two days later, after one more click.
    await page.evaluate((age) => {
      const record = JSON.parse(localStorage.getItem("snip-visit")!);
      record.at -= age;
      localStorage.setItem("snip-visit", JSON.stringify(record));
    }, 2 * 86400000);
    await page.request.get(tagged, { maxRedirects: 0 });
    // The second load checks that a refresh keeps the news.
    for (let load = 0; load < 2; load++) {
      await page.reload();
      await page
        .getByRole("heading", { name: "1 new click since your last visit" })
        .waitFor();
      await page.getByText(/You were last here 2 days ago/).waitFor();
    }
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await tab("Links").click();
    console.log(width, "returning visit passed");
    await page.keyboard.press("Escape");
    await button("More actions").click();
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press("Escape");
    assert.equal(await page.getByRole("menu").count(), 0);
    await choose("Delete link");
    await button("Cancel").click();
    assert.equal(await page.locator("li > .link-row").count(), 1);
    // The name opens the link's own page, which has the same actions.
    await page.locator("li a").click();
    await at(`/dashboard/links/${alias}-saved`);
    await button("More actions").click();
    const menuBox = (await page.getByRole("menu").boundingBox())!;
    assert.ok(menuBox.x >= 0 && menuBox.x + menuBox.width <= width);
    await page.keyboard.press("Escape");
    await choose("Delete link");
    await button("Delete link").click();
    await at("/dashboard/links");
    await page.getByText("No links yet").waitFor();
    assert.equal(
      (await page.request.get(url!, { maxRedirects: 0 })).status(),
      404,
    );
    // Quick search jumps anywhere from the keyboard.
    await page.keyboard.press("Control+k");
    const find = page.getByRole("combobox", { name: "Find a page or link" });
    await find.fill("activ");
    await page.keyboard.press("Enter");
    await at("/dashboard/activity");
    assert.equal(await page.locator("dialog").count(), 0);
    await button("Find a page or link").click();
    await find.fill("nothing-like-this");
    await page.getByText("Nothing found").waitFor();
    await page.keyboard.press("Escape");
    assert.equal(await page.locator("dialog").count(), 0);
    console.log(width, "library passed");
    await tab("API").click();
    await at("/dashboard/api");
    await button("Create key").click();
    await page.getByLabel("Name", { exact: true }).fill("Test script");
    await page.getByLabel("Full access").check();
    await page.locator("dialog .primary").click();
    const secret = await page.locator(".secret code").innerText();
    assert.match(secret, /^snip_/);
    await button("Copy key").click();
    assert.equal(
      await page.evaluate(() => navigator.clipboard.readText()),
      secret,
    );
    await button("Done").click();
    await page.getByText("Never used").waitFor();
    assert.ok(!(await page.content()).includes(secret));
    const call = (method: string, path: string, data?: object) =>
      page.request.fetch(base + "/api/v1" + path, {
        method,
        data,
        headers: { Authorization: "Bearer " + secret },
      });
    const made = await call("POST", "/links", {
      url: destination,
      alias: alias + "-api",
    });
    assert.equal(made.status(), 201);
    assert.equal((await made.json()).shortUrl, `${base}/${alias}-api`);
    assert.equal((await (await call("GET", "/links")).json()).links.length, 1);
    await page.reload();
    await page.getByText(/^Used /).waitFor();
    for (const name of [
      "Create a link",
      "List links",
      "Get a link",
      "Delete a link",
      "Read analytics",
    ])
      for (const language of ["cURL", "JavaScript", "Python"]) {
        await page.locator(".endpoints button", { hasText: name }).click();
        await button(language).click();
        const code = await page.getByLabel("Request").innerText();
        assert.ok(code.includes(base + "/api/v1/"), code);
        assert.equal(
          await page.evaluate(() => document.body.scrollWidth),
          width,
        );
      }
    await page.getByText("Full access").waitFor();
    // MCP is a page of its own, with its own keys.
    await tab("MCP").click();
    await at("/dashboard/mcp");
    await page.getByText("Use Snip from your AI assistant").waitFor();
    assert.equal(await page.getByText("Test script").count(), 0);
    await button("Create key").click();
    await page.getByLabel("Name", { exact: true }).fill("My assistant");
    await page.locator("dialog .primary").click();
    const assistant = await page.locator(".secret code").innerText();
    assert.match(assistant, /^snip_mcp_/);
    await button("Done").click();
    await page.getByText("My assistant").waitFor();
    const ask = (key: string) =>
      page.request.post(base + "/mcp", {
        data: { jsonrpc: "2.0", id: 1, method: "tools/list" },
        headers: {
          Authorization: "Bearer " + key,
          Accept: "application/json, text/event-stream",
        },
      });
    assert.equal((await ask(assistant)).status(), 200);
    assert.equal((await ask(secret)).status(), 403);
    // Phones pick the app from a dropdown, wider screens from a list.
    const list = page.getByRole("group", { name: "App" });
    const picker = page.getByRole("combobox", { name: "App" });
    const phone = width < 741;
    assert.equal(await picker.isVisible(), phone);
    assert.equal(await list.isVisible(), !phone);
    const apps = await (
      phone ? picker.locator("option") : list.getByRole("button")
    ).allTextContents();
    assert.equal(apps.length, 15);
    for (const app of apps) {
      if (phone) await picker.selectOption(app);
      else await list.getByRole("button", { name: app, exact: true }).click();
      await page.getByRole("heading", { name: app, exact: true }).waitFor();
      const code = await page.getByLabel("Setup").innerText();
      assert.ok(code.includes(base + "/mcp"), code);
      assert.ok(code.includes("Bearer YOUR_KEY"), code);
      if (code.startsWith("{")) JSON.parse(code);
      assert.equal(
        await page.evaluate(() => document.body.scrollWidth),
        width,
      );
    }
    console.log(width, "MCP passed");
    // Turning a switch off stops the key there, and nowhere else.
    await link("Settings").click();
    await at("/dashboard/settings");
    const flip = async (name: string, on: boolean) => {
      const control = page.getByRole("switch", { name, exact: true });
      await control.click();
      await page
        .locator(".setting-rows li", { hasText: name })
        .getByText(on ? "On" : "Off", { exact: true })
        .waitFor();
      assert.equal(await control.isChecked(), on);
    };
    await flip("API", false);
    assert.equal((await call("GET", "/links")).status(), 403);
    assert.equal(await tab("API").count(), 0);
    await tab("MCP").waitFor();
    assert.equal((await ask(assistant)).status(), 200);
    await flip("MCP", false);
    assert.equal((await ask(assistant)).status(), 403);
    assert.equal(await tab("MCP").count(), 0);
    await page.goto(base + "/dashboard/api");
    await page.getByText("API is turned off").waitFor();
    await button("Turn on API").click();
    await page.getByText("Test script").waitFor();
    assert.equal((await call("GET", "/links")).status(), 200);
    await link("Settings").click();
    await flip("MCP", true);
    // The theme holds after a reload, and before the page is drawn.
    const paper = () =>
      page.evaluate(
        () => getComputedStyle(document.querySelector(".main")!).backgroundColor,
      );
    const light = await paper();
    await page.getByRole("radio", { name: "Dark" }).check({ force: true });
    const dark = await paper();
    assert.notEqual(dark, light);
    await page.reload();
    await page.getByRole("radio", { name: "Dark" }).waitFor();
    assert.equal(await paper(), dark);
    await page.getByRole("radio", { name: "System" }).check({ force: true });
    assert.equal(await paper(), light);
    // The profile, then an email change, which needs the password.
    await page.getByLabel("First name").fill("Maya");
    await button("Save profile").click();
    await page.getByText("Profile saved").waitFor();
    if (width > 1000) await page.locator(".who").getByText("Maya Rai").waitFor();
    const moved = "moved-" + email;
    const profile = page.locator(".setting-form").first();
    await profile.getByLabel("Email").fill(moved);
    await profile.getByLabel("Current password").fill("not-my-password");
    await button("Save profile").click();
    await page.getByText("That isn’t your current password.").waitFor();
    await profile.getByLabel("Current password").fill(password);
    await button("Save profile").click();
    await page.getByText("Profile saved").waitFor();
    assert.equal(await profile.getByLabel("Current password").count(), 0);
    const secrets = page.locator(".setting-form").nth(1);
    const changed = crypto.randomUUID();
    await secrets.getByLabel("Current password").fill(password);
    await secrets.getByLabel("New password").fill(changed);
    await button("Change password").click();
    await page.getByText(/Other devices are signed out/).waitFor();
    assert.equal(await page.evaluate(() => document.body.scrollWidth), width);
    await page.reload();
    await page.getByRole("heading", { name: "Settings" }).waitFor();
    assert.equal(await page.getByLabel("Email").first().inputValue(), moved);
    for (const [secret, status] of [[password, 401], [changed, 200]] as const)
      assert.equal(
        (
          await page.request.post(base + "/api/login", {
            data: { email: moved, password: secret },
          })
        ).status(),
        status,
      );
    console.log(width, "settings passed");
    await tab("API").click();
    await button("Delete key Test script").click();
    await button("Delete key").click();
    await page.getByText("Use Snip from your own code").waitFor();
    assert.equal((await call("GET", "/links")).status(), 401);
    await logOut();
    await link("Log in").waitFor();
    await heading.waitFor();
    assert.ok(await input.isVisible());
    console.log(width, "API passed");
    await link("Log in").focus();
    await page.keyboard.press("Tab");
    await page.waitForFunction(
      () => document.activeElement?.textContent === "Sign up",
    );
    assert.notEqual(
      await link("Sign up").evaluate(
        (el) => getComputedStyle(el).outlineStyle,
      ),
      "none",
    );
    await page.keyboard.press("Enter");
    await page.waitForFunction(
      () =>
        document.activeElement instanceof HTMLInputElement &&
        document.activeElement.name === "firstName",
    );
    await page.goBack();
    await heading.waitFor();
    assert.equal(
      await link("Sign up").evaluate(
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
  site.close();
  await browser.close();
}
