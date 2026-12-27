export type Link = {
  code: string;
  url: string;
  clicks: number;
  created: string;
  daily: number[];
  /** Taken down for breaking the rules, so it opens a warning instead. */
  blocked: boolean;
};

export type SampleLink = {
  code: string;
  url: string;
  title: string;
  clicks: number;
  sample: true;
  daily: number[];
};

export type VisitRecord = {
  at: number;
  baseline: Record<string, number>;
  baselineAt: number;
  latest: Record<string, number>;
};

export type News = {
  since: number;
  clicks: number;
  top: { code: string; clicks: number } | null;
};

export type Tip =
  | { kind: "weekday"; day: number; share: number }
  | { kind: "source"; name: string; share: number }
  | { kind: "device"; name: string; share: number }
  | { kind: "quiet"; codes: string[] };

export type Account = {
  id: number;
  email: string;
  /** Empty for accounts made before sign-up asked for a name. */
  firstName: string;
  lastName: string;
  phone: string;
  apiEnabled: boolean;
  mcpEnabled: boolean;
};

export type Session = Account & { accessToken: string };

export type Profile = Pick<
  Account,
  "email" | "firstName" | "lastName" | "phone"
>;

export type Theme = "system" | "light" | "dark";

export type Credentials = {
  email: string;
  password: string;
};

export type SignUp = Credentials & {
  firstName: string;
  lastName: string;
  phone: string;
};

export type AuthMode = "login" | "register";

/** Pages that anyone can open, logged in or not. */
export type PublicPage = "forgot" | "reset" | "report" | "privacy";

export type ReportReason = "phishing" | "malware" | "spam" | "illegal" | "other";

export type LinkReport = {
  link: string;
  reason: ReportReason;
  details: string;
};

/** What a key may do. Only full can delete. */
export type Access = "read" | "create" | "read_create" | "full";

/** Where a key works: the API, or AI assistants through MCP. */
export type KeyKind = "api" | "mcp";

export type ApiKey = {
  id: number;
  kind: KeyKind;
  name: string;
  prefix: string;
  access: Access;
  created: string;
  lastUsed: string | null;
};

export type NewApiKey = ApiKey & { key: string };

export type NewLink = {
  url: string;
  alias?: string;
};

export type Count = {
  name: string;
  count: number;
};

export type BreakdownKey =
  | "links"
  | "referrers"
  | "sources"
  | "campaigns"
  | "devices"
  | "browsers"
  | "systems"
  | "countries"
  | "regions"
  | "cities"
  | "traffic"
  | "assistants"
  | "aiBots";

export type Visit = {
  code: string;
  time: string;
  referrer: string;
  source: string;
  campaign: string;
  device: string;
  browser: string;
  os: string;
  country: string;
  region: string;
  city: string;
  automated: boolean;
  /** The AI assistant whose bot this is, or whose chat a person came from. */
  ai: string;
};

export type Report = {
  sample?: true;
  start: string;
  daily: number[];
  total: number;
  previous: number;
  breakdown: Partial<Record<BreakdownKey, Count[]>>;
  recent: Visit[];
};

export type Days = 7 | 30 | 90 | "all";

export type ReportQuery = {
  code: string;
  days: Days;
  excludeBots: boolean;
};
