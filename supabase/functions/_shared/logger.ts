// v15.D7.013 - Structured logger for Edge Functions.
//
// Emits a single-line JSON log to stdout, parseable by Supabase Edge
// log shipping + Sentry breadcrumbs. Standard fields:
//
//   { ts, fn, level, event, ...meta }
//
// Use sparingly - logs are billed by line count on Supabase Pro. Hot
// paths (per-request log) should call .info; rare events (auth fail,
// idempotency hit) should call .warn or .error.

type Level = "debug" | "info" | "warn" | "error";

interface LogMeta {
  [key: string]: unknown;
}

function emit(
  level: Level,
  fn: string,
  event: string,
  meta: LogMeta = {},
): void {
  const entry = {
    ts: new Date().toISOString(),
    fn,
    level,
    event,
    ...meta,
  };
  // console.log is the only path Supabase ships to its log dashboard
  // for Edge Functions. Stringify ourselves for stable shape.
  console.log(JSON.stringify(entry));
}

export function makeLogger(fn: string) {
  return {
    debug: (event: string, meta?: LogMeta) => emit("debug", fn, event, meta),
    info: (event: string, meta?: LogMeta) => emit("info", fn, event, meta),
    warn: (event: string, meta?: LogMeta) => emit("warn", fn, event, meta),
    error: (event: string, meta?: LogMeta) => emit("error", fn, event, meta),
  };
}

export type Logger = ReturnType<typeof makeLogger>;
