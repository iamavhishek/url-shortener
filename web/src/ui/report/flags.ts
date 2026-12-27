const names = new Intl.DisplayNames("en", { type: "region" });
const letters = [..."ABCDEFGHIJKLMNOPQRSTUVWXYZ"];
const flags = new Map<string, string>();
// Reports store English country names, so look up each name's ISO code once.
for (const a of letters)
  for (const b of letters) {
    const name = names.of(a + b);
    // Skips retired codes, such as DD for Germany: they have no flag.
    const retired = new Intl.Locale(`und-${a}${b}`).region !== a + b;
    if (name && name !== a + b && !retired && !flags.has(name))
      flags.set(
        name,
        String.fromCodePoint(
          ...[a, b].map((letter) => 0x1f1a5 + letter.charCodeAt(0)),
        ),
      );
  }

export const flagFor = (country: string): string => flags.get(country) ?? "";
