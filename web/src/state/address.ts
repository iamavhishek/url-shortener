/** Accepts what people type, such as "example.com/page". Null when it can't be a web address. */
export function webAddress(typed: string): string | null {
  const text = typed.trim();
  if (/^https?:\/\//i.test(text)) return URL.canParse(text) ? text : null;
  const guess = "https://" + text;
  if (/\s/.test(text) || !URL.canParse(guess)) return null;
  const { hostname, username } = new URL(guess);
  // A lone word or an email address is more likely a mistake than a site.
  return /\.[^.]/.test(hostname) && !username ? guess : null;
}
