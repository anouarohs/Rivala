/**
 * RGlyph — Rivala identity SVG primitives for web.
 * Mirrors app/lib/shared/identity/rivala_icons.dart.
 */

export function RCoin({ size = 24 }: { size?: number }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 64 64"
      style={{
        filter: `drop-shadow(0 ${size > 32 ? 6 : 2}px ${
          size > 32 ? 12 : 4
        }px rgba(212,175,55,.35))`,
      }}
    >
      <defs>
        <radialGradient id="rcoin-grad" cx=".30" cy=".30">
          <stop offset="0" stopColor="#FFE36A" />
          <stop offset=".55" stopColor="#F5C518" />
          <stop offset="1" stopColor="#8E6713" />
        </radialGradient>
        <linearGradient id="rcoin-rim" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="rgba(255,255,255,.7)" />
          <stop offset=".4" stopColor="rgba(255,255,255,0)" />
        </linearGradient>
      </defs>
      <circle cx="32" cy="32" r="30" fill="#5C3F0A" />
      <circle
        cx="32"
        cy="32"
        r="28"
        fill="url(#rcoin-grad)"
        stroke="#8E6713"
        strokeWidth="1"
      />
      <circle
        cx="32"
        cy="32"
        r="24"
        fill="none"
        stroke="rgba(0,0,0,.16)"
        strokeWidth="1"
      />
      <path
        d="M22 46 V18 H36 a8 8 0 0 1 0 16 H30 l10 12 H32 L23 34 H29 V26 H34 a3 3 0 0 0 0 -6 H27 V46 Z"
        fill="#5C3F0A"
      />
      <path
        d="M14 18 a 22 14 0 0 1 36 0 Z"
        fill="url(#rcoin-rim)"
        opacity=".55"
      />
    </svg>
  );
}

export function RBall({ size = 24 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 64 64">
      <defs>
        <radialGradient id="rball-bg" cx=".35" cy=".35">
          <stop offset="0" stopColor="#1A2A37" />
          <stop offset="1" stopColor="#050E12" />
        </radialGradient>
        <linearGradient id="rball-r" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#22F5C7" />
          <stop offset="1" stopColor="#1FD5FF" />
        </linearGradient>
      </defs>
      <circle
        cx="32"
        cy="32"
        r="30"
        fill="url(#rball-bg)"
        stroke="#0A0A0A"
        strokeWidth="1"
      />
      <polygon
        points="32,10 44,17 44,31 32,38 20,31 20,17"
        fill="#0A0A0A"
        opacity=".55"
      />
      <polygon
        points="11,32 17,29 22,33 22,40 16,43 10,40"
        fill="#0A0A0A"
        opacity=".55"
      />
      <polygon
        points="53,32 47,29 42,33 42,40 48,43 54,40"
        fill="#0A0A0A"
        opacity=".55"
      />
      <path
        d="M24 46 V20 H36 a8 8 0 0 1 0 16 H32 l10 10 H35 L26 36 H30 V28 H34 a3 3 0 0 0 0 -6 H28 V46 Z"
        fill="url(#rball-r)"
      />
      <ellipse cx="24" cy="18" rx="14" ry="6" fill="#fff" opacity=".10" />
    </svg>
  );
}

export function RMono({
  size = 24,
  color = "#14E7B8",
}: {
  size?: number;
  color?: string;
}) {
  return (
    <svg width={size} height={size} viewBox="0 0 64 64">
      <path
        d="M16 56 V12 H34 a12 12 0 0 1 0 24 H26 l16 20 H32 L18 38 V32 H32 a4 4 0 0 0 0 -8 H22 V56 Z"
        fill={color}
      />
    </svg>
  );
}
