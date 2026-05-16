import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

/**
 * D7.024 - Broadcast helper for EF-to-client fanout.
 * Sends a Realtime broadcast event to a channel without requiring
 * a postgres_changes subscription on the client.
 */
export async function broadcastEvent(
  channel: string,
  event: string,
  payload: Record<string, unknown>,
): Promise<void> {
  const url = Deno.env.get("SUPABASE_URL")!;
  const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const client = createClient(url, key);
  const ch = client.channel(channel);
  await ch.subscribe();
  await ch.send({ type: "broadcast", event, payload });
  await ch.unsubscribe();
}
