export type Link = {
  code: string;
  url: string;
  clicks: number;
  created: string;
};

export type SampleLink = {
  code: string;
  url: string;
  title: string;
  clicks: number;
  sample: true;
};

export type Session = {
  accessToken: string;
  email: string;
};

export type Credentials = {
  email: string;
  password: string;
};

export type AuthMode = "login" | "register";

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
  | "traffic";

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

export type Days = 7 | 30 | 90;

export type ReportQuery = {
  code: string;
  days: Days;
  excludeBots: boolean;
};
