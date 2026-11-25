-- S.We.T.A. rider tracker. Run this once in the D1 console.
CREATE TABLE IF NOT EXISTS events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  ts INTEGER NOT NULL,          -- milliseconds since 1970, set by the server
  ih TEXT NOT NULL,             -- scrambled rider ID (salted hash of IP + browser). The IP is never stored.
  cid TEXT,                     -- random ID kept in the visitor's browser
  type TEXT NOT NULL,           -- view | station | click
  stop TEXT,                    -- station id the event happened at
  to_stop TEXT,                 -- for clicks: station id the link led to (empty for other sites)
  host TEXT,                    -- site the event came from
  path TEXT,                    -- page path, no query string
  src TEXT,                     -- strip | map
  country TEXT,                 -- two-letter country code from Cloudflare
  region TEXT,                  -- state or region name from Cloudflare
  tz TEXT,                      -- visitor timezone from Cloudflare (for local time of day)
  ref TEXT,                     -- site the visitor came from (host name only)
  dev TEXT                      -- phone | tablet | desktop, from the browser name
);
CREATE INDEX IF NOT EXISTS ev_ts ON events(ts);
CREATE INDEX IF NOT EXISTS ev_ih ON events(ih, ts);
-- Daily totals kept after detailed rows are deleted at 90 days.
CREATE TABLE IF NOT EXISTS daily (
  day TEXT NOT NULL,
  stop TEXT NOT NULL,
  views INTEGER NOT NULL,
  riders INTEGER NOT NULL,
  PRIMARY KEY (day, stop)
);
-- Download counts pulled from the Google Sheets (counts only, refreshed every 10 minutes).
CREATE TABLE IF NOT EXISTS sheets (
  name TEXT PRIMARY KEY,
  fetched INTEGER NOT NULL,
  data TEXT NOT NULL
);
-- First time each rider was seen (for new vs returning without scanning every ride).
CREATE TABLE IF NOT EXISTS riders (ih TEXT PRIMARY KEY, first INTEGER NOT NULL, last INTEGER);
CREATE INDEX IF NOT EXISTS riders_first ON riders(first);
CREATE INDEX IF NOT EXISTS riders_last ON riders(last);
-- Dashboard numbers kept for a few minutes so the dashboard reads the database once, not on every click.
CREATE TABLE IF NOT EXISTS cache (k TEXT PRIMARY KEY, at INTEGER NOT NULL, data TEXT NOT NULL);
-- One row of totals per finished Pacific day, kept for good (rider keys inside are removed after 90 days).
CREATE TABLE IF NOT EXISTS rollup (day TEXT PRIMARY KEY, data TEXT NOT NULL);
-- Bot visits filtered out of the counts, by hour (Pacific), type and bot name. Nothing else is kept.
CREATE TABLE IF NOT EXISTS bots (hour TEXT NOT NULL, kind TEXT NOT NULL, name TEXT NOT NULL, n INTEGER NOT NULL, PRIMARY KEY (hour, kind, name));
-- Bot visits with detail: full user agent, network owner, company, site and station. Bots only, never people. Kept about 13 months.
CREATE TABLE IF NOT EXISTS bothits (hour TEXT NOT NULL, kind TEXT NOT NULL, name TEXT NOT NULL, op TEXT, org TEXT NOT NULL DEFAULT '', ua TEXT NOT NULL, host TEXT NOT NULL DEFAULT '', stop TEXT NOT NULL DEFAULT '', country TEXT, n INTEGER NOT NULL, PRIMARY KEY (hour, ua, org, host, stop));
