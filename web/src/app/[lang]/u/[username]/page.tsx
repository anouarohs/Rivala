import { redirect } from "next/navigation";

/**
 * Short URL alias for tipster profiles.
 * `/u/anouar` → 301 → `/tipsters/anouar`
 *
 * Designed for SMS/WhatsApp share where short URLs are preferred.
 */
export default function ShortProfileAlias({
  params,
}: {
  params: { username: string };
}) {
  redirect(`/tipsters/${params.username}`);
}
