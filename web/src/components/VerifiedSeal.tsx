// Teal check-seal — mirrors the Flutter app's VerificationBadgeInline so
// "verified" reads identically across web + mobile (S94 identity coherence).
// Never a raw '✓' text glyph.

export function VerifiedSeal({ size = 14 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      role="img"
      aria-label="Vérifié"
      className="shrink-0"
    >
      <path
        d="M12 2l2.4 2.1 3.1-.4 1 3 2.9 1.3-.7 3.1 2 2.4-2 2.4.7 3.1-2.9 1.3-1 3-3.1-.4L12 25l-2.4-2.1-3.1.4-1-3-2.9-1.3.7-3.1-2-2.4 2-2.4-.7-3.1 2.9-1.3 1-3 3.1.4L12 2z"
        fill="hsl(166 84% 49%)"
        transform="scale(0.92) translate(1 -0.5)"
      />
      <path
        d="M8.5 12.2l2.3 2.3 4.7-4.8"
        stroke="hsl(199 54% 5.3%)"
        strokeWidth="2.2"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}
