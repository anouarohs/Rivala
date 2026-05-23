// v18.0.2 — Country flag component backed by SVG assets mirrored from
// the Flutter app/assets/flags/svg/ bundle. Replaces emoji literals
// (🇲🇦 🇧🇷 🇫🇷 🇸🇦 🇬🇧) on the landing page so cross-platform rendering
// is identical (emoji rendering varies wildly: Apple vs Google vs Win
// vs Linux fallback).
//
// Codes follow ISO 3166-1 alpha-2 lowercase (ma, br, fr, sa, gb, ...).
// Flags must be present under web/public/flags/<code>.svg — copy from
// app/assets/flags/svg/<code>.svg as needed (255 available there).

type Props = {
  code: string;
  size?: number;
  alt?: string;
  className?: string;
};

export function Flag({ code, size = 32, alt, className = "" }: Props) {
  const c = code.toLowerCase();
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={`/flags/${c}.svg`}
      alt={alt ?? c.toUpperCase()}
      width={size}
      height={Math.round(size * 0.66)}
      className={`inline-block rounded-sm ring-1 ring-white/10 ${className}`}
      style={{ objectFit: "cover" }}
    />
  );
}
