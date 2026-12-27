import type { Count, Days, Report, SampleLink, Visit } from "../types.ts";

// Read-only sample data. No sample link points to a real redirect.
const dayMs = 86400000;
const today = Math.floor(Date.now() / dayMs) * dayMs;
const projects: [string, string, string, number][] = [
  ["summer-sale", "store.example/summer", "Summer collection", 38],
  ["launch", "studio.example/launch", "Product launch", 25],
  ["newsletter", "journal.example/weekly", "Weekly digest", 18],
  ["book-demo", "events.example/demo", "Live demo", 11],
  ["pricing", "studio.example/plans", "Pricing guide", 8],
];
const series = [
  420, 522, 486, 650, 728, 602, 558, 687, 834, 771, 748, 917, 1024, 845, 701,
  816, 894, 1120, 1195, 1008, 903, 960, 1129, 1274, 1160, 1087, 1242, 1374,
  1516, 1428,
];
const history: number[][] = Array.from({ length: 180 }, (_, i) => {
  const volume = series[i % 30] * (i < 150 ? 0.67 + i / 900 : 1);
  return projects.map((project, j) =>
    Math.round(
      ((volume * project[3]) / 100) * (1 + Math.sin(i * 0.89 + j * 1.6) * 0.21),
    ),
  );
});
const total = (values: number[]) => values.reduce((sum, n) => sum + n, 0);
export const demoLinks: SampleLink[] = projects.map(
  ([code, url, title], j) => ({
    code,
    url,
    title,
    clicks: total(history.map((day) => day[j])),
    daily: history.slice(-14).map((day) => day[j]),
    sample: true,
  }),
);

function distribute(
  count: number,
  names: string[],
  weights: number[],
): Count[] {
  const sum = total(weights);
  let remaining = count;
  return names
    .map((name, i) => {
      const amount =
        i === names.length - 1
          ? remaining
          : Math.floor((count * weights[i]) / sum);
      remaining -= amount;
      return { name, count: amount };
    })
    .sort((a, b) => b.count - a.count);
}
const places: [string, string, string][] = [
  ["United States", "California", "San Francisco"],
  ["United Kingdom", "England", "London"],
  ["India", "Maharashtra", "Mumbai"],
  ["Germany", "Berlin", "Berlin"],
  ["Canada", "Ontario", "Toronto"],
];

// Shown both as sites and as assistants, so the two lists agree.
const chats: Record<string, string> = {
  "chatgpt.com": "ChatGPT",
  "perplexity.ai": "Perplexity",
  "claude.ai": "Claude",
};

type SampleBreakdown = {
  links: Count[];
  devices: Count[];
  referrers: Count[];
  sources: Count[];
  campaigns: Count[];
  browsers: Count[];
  systems: Count[];
  traffic: Count[];
  assistants?: Count[];
  aiBots?: Count[];
  countries?: Count[];
  regions?: Count[];
  cities?: Count[];
};

export function sampleReport(
  code: string,
  range: Days,
  exclude: boolean,
): Report {
  const days = range === "all" ? history.length : range;
  const index = demoLinks.findIndex((link) => link.code === code);
  const period = history
    .slice(-days * 2)
    .map((day) => day.map((n, i) => (index !== -1 && index !== i ? 0 : n)));
  const bots = period.map((day) =>
    total(day.map((n) => Math.round(n * 0.024))),
  );
  const values = period.map((day) =>
    day.map((n) => (exclude ? n - Math.round(n * 0.024) : n)),
  );
  const current = values.slice(-days);
  const daily = current.map(total);
  const count = total(daily);
  // Allocate each link first so adding the drilldowns reproduces the overview.
  function split(names: string[], weights: (shift: number) => number[]) {
    const totals = names.map((name) => ({ name, count: 0 }));
    for (const j of demoLinks.keys()) {
      const amount = total(current.map((day) => day[j]));
      const shares = distribute(amount, names, weights(j * 3));
      for (const item of totals)
        item.count +=
          shares.find((row) => row.name === item.name)?.count ?? 0;
    }
    return totals.sort((a, b) => b.count - a.count);
  }
  const links = demoLinks
    .map(({ code: name }, i) => ({
      name,
      count: total(current.map((day) => day[i])),
    }))
    .filter((item) => item.count);
  const b: SampleBreakdown = {
    links,
    devices: split(["Mobile", "Desktop", "Tablet"], (shift) => [
      61 - shift,
      31 + shift,
      8,
    ]),
    referrers: split(
      [
        "instagram.com",
        "google.com",
        "",
        "linkedin.com",
        "chatgpt.com",
        "perplexity.ai",
        "claude.ai",
      ],
      (shift) => [34 - shift, 25 + shift, 19, 10, 7, 3, 2],
    ),
    sources: split(["instagram", "newsletter", "search", "partner", ""], () => [
      32, 28, 21, 13, 6,
    ]),
    campaigns: distribute(
      count,
      links.map((link) => link.name),
      links.map((link) => link.count),
    ),
    browsers: split(["Chrome", "Safari", "Firefox", "Edge"], () => [
      54, 30, 11, 5,
    ]),
    systems: split(["iOS", "Android", "Windows", "macOS"], (shift) => [
      36,
      33 - shift,
      18 + shift,
      13,
    ]),
    traffic: [
      { name: "Likely bot", count: exclude ? 0 : total(bots.slice(-days)) },
    ],
  };
  b.traffic.push({ name: "Other traffic", count: count - b.traffic[0].count });
  b.assistants = b.referrers.flatMap(({ name, count: n }) =>
    chats[name] ? [{ name: chats[name], count: n }] : [],
  );
  b.aiBots = exclude
    ? []
    : distribute(
        Math.round(b.traffic[0].count * 0.4),
        ["ChatGPT", "Claude", "Perplexity"],
        [5, 3, 2],
      );
  const placeKeys: ("countries" | "regions" | "cities")[] = [
    "countries",
    "regions",
    "cities",
  ];
  for (const [i, key] of placeKeys.entries())
    b[key] = split(
      places.map((p) => p[i]),
      () => [41, 22, 17, 12, 8],
    );
  const recent: Visit[] = Array.from({ length: 25 }, (_, i) => {
    const [country, region, city] = places[(i * 7) % 5];
    const device = ["Mobile", "Desktop", "Mobile", "Tablet", "Desktop"][i % 5];
    const link = links[i % links.length].name;
    const automated = !exclude && i === 16;
    const referrer = automated ? "" : b.referrers[i % 5].name;
    return {
      time: new Date(Date.now() - (i * i * 7 + 2) * 1000).toISOString(),
      code: link,
      device,
      os:
        device === "Desktop"
          ? "Windows"
          : device === "Tablet"
            ? "iOS"
            : "Android",
      browser: device === "Tablet" ? "Safari" : "Chrome",
      referrer,
      source: b.sources[i % 5].name,
      campaign: link,
      country,
      region,
      city,
      automated,
      ai: automated ? "ChatGPT" : (chats[referrer] ?? ""),
    };
  });
  return {
    sample: true,
    total: count,
    previous: total(values.slice(0, -days).map(total)),
    daily,
    start: new Date(today - (days - 1) * dayMs).toISOString(),
    breakdown: b,
    recent,
  };
}
