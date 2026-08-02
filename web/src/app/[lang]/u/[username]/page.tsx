import { redirect } from "next/navigation";

/**
 * Short URL alias for tipster profiles.
 * `/u/anouar` → 301 → `/tipsters/anouar`
 *
 * Designed for SMS/WhatsApp share where short URLs are preferred.
 */
export default async function ShortProfileAlias(
  props: {
    params: Promise<{ username: string }>;
  }
) {
  const params = await props.params;
  redirect(`/tipsters/${params.username}`);
}
