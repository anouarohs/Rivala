/* @ds-bundle: {"format":4,"namespace":"RivalaDesignSystem_ca15d3","components":[],"sourceHashes":{"prototype/brand.jsx":"0e1335cfa474","prototype/cards.jsx":"70381a6f9e36","prototype/design-canvas.jsx":"5d0e39003628","prototype/i18n.js":"b3ec1e25a023","prototype/ios-frame.jsx":"d67eb3ffe562","prototype/screens-1.jsx":"00e4eeb46ab1","prototype/screens-2.jsx":"408cefdeb265","prototype/widgets.jsx":"0767d64857de","ui_kits/mobile_app/components.jsx":"e57b37d65924","ui_kits/mobile_app/screens.jsx":"b06e0f6c5f03"},"inlinedExternals":[],"unexposedExports":[]} */

(() => {

const __ds_ns = (window.RivalaDesignSystem_ca15d3 = window.RivalaDesignSystem_ca15d3 || {});

const __ds_scope = {};

(__ds_ns.__errors = __ds_ns.__errors || []);

// prototype/brand.jsx
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — Logo + Crest + Misc SVG primitives
// ═══════════════════════════════════════════════════════════════════

// Football + Wordmark lockup (S67-approved). Not the double-R.
function RivalaLogo({
  size = 28,
  color = 'var(--rv-primary)',
  wordmark = true,
  mono = false
}) {
  const fg = mono ? 'currentColor' : color;
  const wm = mono ? 'currentColor' : 'var(--rv-fg)';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      gap: size * 0.3
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: "0 0 32 32",
    style: {
      filter: `drop-shadow(0 0 ${size * 0.3}px ${color}55)`
    }
  }, /*#__PURE__*/React.createElement("defs", null, /*#__PURE__*/React.createElement("radialGradient", {
    id: "ballShine",
    cx: "35%",
    cy: "30%",
    r: "70%"
  }, /*#__PURE__*/React.createElement("stop", {
    offset: "0%",
    stopColor: "#1F2B36"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "100%",
    stopColor: "#050E12"
  }))), /*#__PURE__*/React.createElement("circle", {
    cx: "16",
    cy: "16",
    r: "14",
    fill: "url(#ballShine)",
    stroke: fg,
    strokeWidth: "1.5"
  }), /*#__PURE__*/React.createElement("polygon", {
    points: "16,10 21,13.6 19.1,19.4 12.9,19.4 11,13.6",
    fill: fg,
    opacity: "0.92"
  }), /*#__PURE__*/React.createElement("path", {
    d: "M16 3 L16 10 M21 13.6 L27.5 11 M19.1 19.4 L24 25 M12.9 19.4 L8 25 M11 13.6 L4.5 11",
    stroke: fg,
    strokeWidth: "1.2",
    strokeLinecap: "round",
    opacity: "0.7",
    fill: "none"
  })), wordmark && /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--f-display)',
      fontWeight: 800,
      fontSize: size * 0.95,
      letterSpacing: '-0.025em',
      color: wm,
      lineHeight: 1
    }
  }, "RIVALA"));
}

// Club crest — circular abstract glyph
function ClubCrest({
  name = 'MAR',
  color = '#D4AF37',
  size = 32
}) {
  const initials = name.slice(0, 3).toUpperCase();
  return /*#__PURE__*/React.createElement("div", {
    style: {
      width: size,
      height: size,
      borderRadius: size / 2,
      background: `radial-gradient(circle at 30% 30%, ${color}, ${color}88)`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'var(--f-display)',
      fontWeight: 800,
      fontSize: size * 0.32,
      color: '#050E12',
      letterSpacing: '-0.02em',
      boxShadow: `0 2px 8px ${color}40, inset 0 1px 0 rgba(255,255,255,0.2)`,
      border: '1.5px solid rgba(255,255,255,0.1)',
      flexShrink: 0
    }
  }, initials);
}

// Flag pill (emoji + abbrev)
function FlagPill({
  flag,
  code
}) {
  return /*#__PURE__*/React.createElement("span", {
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      gap: 4,
      fontSize: 18,
      lineHeight: 1
    }
  }, /*#__PURE__*/React.createElement("span", null, flag), code && /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--f-mono)',
      fontSize: 10,
      fontWeight: 700,
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.06em'
    }
  }, code));
}

// Division badge — hexagon with label
function DivisionBadge({
  division = 'elite',
  size = 32
}) {
  const map = {
    rookie: {
      c: '#78848F',
      bg: '#1A2330'
    },
    starter: {
      c: '#3B82F6',
      bg: '#0F1E3A'
    },
    captain: {
      c: '#10B981',
      bg: '#0A2520'
    },
    ultra: {
      c: '#A46EF0',
      bg: '#1A0E2E'
    },
    elite: {
      c: '#D4AF37',
      bg: '#1F1A0A'
    },
    legend: {
      c: '#BE123C',
      bg: '#2A0914'
    },
    icon: {
      c: '#E5E4E2',
      bg: '#1F1F1F'
    }
  };
  const d = map[division] || map.rookie;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      width: size,
      height: size * 1.1,
      position: 'relative',
      flexShrink: 0,
      filter: `drop-shadow(0 2px 4px ${d.c}40)`
    }
  }, /*#__PURE__*/React.createElement("svg", {
    viewBox: "0 0 28 32",
    width: size,
    height: size * 1.1
  }, /*#__PURE__*/React.createElement("polygon", {
    points: "14,1 26,7.5 26,24.5 14,31 2,24.5 2,7.5",
    fill: d.bg,
    stroke: d.c,
    strokeWidth: "1.4"
  }), /*#__PURE__*/React.createElement("polygon", {
    points: "14,5 22,9.5 22,22.5 14,27 6,22.5 6,9.5",
    fill: "none",
    stroke: d.c,
    strokeWidth: "0.8",
    opacity: "0.5"
  })), /*#__PURE__*/React.createElement("span", {
    style: {
      position: 'absolute',
      inset: 0,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'var(--f-display)',
      fontWeight: 800,
      fontSize: size * 0.3,
      color: d.c,
      textTransform: 'uppercase',
      letterSpacing: '0.02em'
    }
  }, division === 'rookie' ? 'R' : division === 'starter' ? 'S' : division === 'captain' ? 'C' : division === 'ultra' ? 'U' : division === 'elite' ? 'E' : division === 'legend' ? 'L' : 'I'));
}

// Verified check
function VerifiedTick({
  size = 16,
  color = 'var(--rv-accent)'
}) {
  return /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: "0 0 20 20"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M10 1.5l2 2 2.8-.3.7 2.7 2.7.7-.3 2.8 2 2-2 2 .3 2.8-2.7.7-.7 2.7-2.8-.3-2 2-2-2-2.8.3-.7-2.7-2.7-.7.3-2.8-2-2 2-2-.3-2.8 2.7-.7.7-2.7L8 3.5z",
    fill: color
  }), /*#__PURE__*/React.createElement("path", {
    d: "M6 10.2l2.8 2.8L14.5 7.5",
    stroke: "#050E12",
    strokeWidth: "2.2",
    strokeLinecap: "round",
    strokeLinejoin: "round",
    fill: "none"
  }));
}

// Coin icon
function CoinIcon({
  size = 16
}) {
  return /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: "0 0 20 20"
  }, /*#__PURE__*/React.createElement("defs", null, /*#__PURE__*/React.createElement("radialGradient", {
    id: "coinGrad",
    cx: "35%",
    cy: "30%"
  }, /*#__PURE__*/React.createElement("stop", {
    offset: "0%",
    stopColor: "#FFE066"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "60%",
    stopColor: "#F5A524"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "100%",
    stopColor: "#B87300"
  }))), /*#__PURE__*/React.createElement("circle", {
    cx: "10",
    cy: "10",
    r: "9",
    fill: "url(#coinGrad)",
    stroke: "#8B5A00",
    strokeWidth: "0.6"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "10",
    cy: "10",
    r: "6.5",
    fill: "none",
    stroke: "rgba(139,90,0,0.4)",
    strokeWidth: "0.5"
  }), /*#__PURE__*/React.createElement("text", {
    x: "10",
    y: "14",
    textAnchor: "middle",
    fontFamily: "system-ui",
    fontSize: "9",
    fontWeight: "900",
    fill: "#5A3D00"
  }, "R"));
}

// Flame icon (streaks)
function FlameIcon({
  size = 16,
  active = true
}) {
  return /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    viewBox: "0 0 20 20",
    style: {
      filter: active ? 'drop-shadow(0 0 4px #F5A524)' : 'none',
      animation: active ? 'rv-fire-flicker 1.6s ease-in-out infinite' : 'none',
      transformOrigin: 'center'
    }
  }, /*#__PURE__*/React.createElement("defs", null, /*#__PURE__*/React.createElement("linearGradient", {
    id: "flameGrad",
    x1: "0",
    y1: "100%",
    x2: "0",
    y2: "0"
  }, /*#__PURE__*/React.createElement("stop", {
    offset: "0%",
    stopColor: "#FFE066"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "45%",
    stopColor: "#F5A524"
  }), /*#__PURE__*/React.createElement("stop", {
    offset: "100%",
    stopColor: "#D93636"
  }))), /*#__PURE__*/React.createElement("path", {
    d: "M10 1 C 11 5, 15 5.5, 15 10 C 15 14, 12.5 17, 10 17 C 7.5 17, 5 14, 5 10 C 5 6.5, 7 6, 8 3 C 8.3 4.5, 10 5, 10 1Z",
    fill: active ? 'url(#flameGrad)' : '#3A4450'
  }));
}

// Live dot with pulse
function LiveDot({
  size = 8
}) {
  return /*#__PURE__*/React.createElement("span", {
    style: {
      position: 'relative',
      display: 'inline-flex',
      width: size,
      height: size
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      position: 'absolute',
      inset: 0,
      borderRadius: '50%',
      background: '#D93636',
      animation: 'rv-pulse-ring 1.6s var(--ease-out) infinite'
    }
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      position: 'relative',
      width: size,
      height: size,
      borderRadius: '50%',
      background: '#D93636',
      boxShadow: '0 0 6px #D93636',
      animation: 'rv-pulse-dot 1.6s ease-in-out infinite'
    }
  }));
}

// Progress ring (Apple Fitness-style)
function ProgressRing({
  value = 0.62,
  size = 56,
  stroke = 5,
  color = 'var(--rv-primary)',
  trackColor = 'rgba(255,255,255,0.08)',
  children
}) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const offset = c * (1 - value);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      width: size,
      height: size,
      position: 'relative',
      flexShrink: 0
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: size,
    height: size,
    style: {
      transform: 'rotate(-90deg)'
    }
  }, /*#__PURE__*/React.createElement("circle", {
    cx: size / 2,
    cy: size / 2,
    r: r,
    fill: "none",
    stroke: trackColor,
    strokeWidth: stroke
  }), /*#__PURE__*/React.createElement("circle", {
    cx: size / 2,
    cy: size / 2,
    r: r,
    fill: "none",
    stroke: color,
    strokeWidth: stroke,
    strokeDasharray: c,
    strokeDashoffset: offset,
    strokeLinecap: "round",
    style: {
      transition: 'stroke-dashoffset 600ms var(--ease-out)'
    }
  })), children && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, children));
}
Object.assign(window, {
  RivalaLogo,
  ClubCrest,
  FlagPill,
  DivisionBadge,
  VerifiedTick,
  CoinIcon,
  FlameIcon,
  LiveDot,
  ProgressRing
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/brand.jsx", error: String((e && e.message) || e) }); }

// prototype/cards.jsx
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — Match cards, tipster cards, chat bubbles, reward overlay
// ═══════════════════════════════════════════════════════════════════

// ─── MatchCard — the spine of the app ───────────────────────────────
function MatchCard({
  match,
  onTap,
  compact,
  t
}) {
  const {
    home,
    away,
    homeScore,
    awayScore,
    minute,
    status,
    kickoff,
    league,
    homeFlag,
    awayFlag,
    homeColor,
    awayColor
  } = match;
  const isLive = status === 'live';
  const isFinished = status === 'ft';
  return /*#__PURE__*/React.createElement("div", {
    className: isLive ? 'rv-live-border' : '',
    onClick: onTap,
    style: {
      position: 'relative',
      borderRadius: 18,
      cursor: 'pointer',
      transition: 'transform 160ms'
    },
    onMouseDown: e => e.currentTarget.style.transform = 'scale(0.985)',
    onMouseUp: e => e.currentTarget.style.transform = '',
    onMouseLeave: e => e.currentTarget.style.transform = ''
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      background: isLive ? 'linear-gradient(180deg, rgba(20,231,184,0.06), rgba(13,25,36,0.9))' : 'var(--rv-bg-2)',
      borderRadius: 18,
      border: isLive ? 'none' : '0.5px solid var(--rv-border)',
      padding: '13px 14px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      marginBottom: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)',
      fontWeight: 600
    }
  }, league)), isLive ? /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement(LiveDot, {
    size: 6
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 800,
      color: '#D93636',
      letterSpacing: '0.04em'
    }
  }, minute, "'")) : isFinished ? /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 10,
      fontWeight: 700,
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.1em'
    }
  }, t.ft) : /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: 'var(--rv-fg-2)'
    }
  }, kickoff)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      alignItems: 'center',
      gap: 9,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: home,
    color: homeColor,
    size: 30
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      fontWeight: 700,
      color: 'var(--rv-fg)',
      letterSpacing: '-0.01em'
    }
  }, home, " ", /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      opacity: 0.6
    }
  }, homeFlag)), !compact && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "+12 pts avg"))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6,
      padding: '4px 10px',
      background: isLive ? 'rgba(20,231,184,0.08)' : 'transparent',
      borderRadius: 8,
      minWidth: 58,
      justifyContent: 'center'
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 20,
      fontWeight: 800,
      color: isFinished || isLive ? 'var(--rv-fg)' : 'var(--rv-fg-mute)',
      letterSpacing: '-0.03em'
    }
  }, homeScore ?? '-'), /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)',
      fontSize: 14
    }
  }, ":"), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 20,
      fontWeight: 800,
      color: isFinished || isLive ? 'var(--rv-fg)' : 'var(--rv-fg-mute)',
      letterSpacing: '-0.03em'
    }
  }, awayScore ?? '-')), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      alignItems: 'center',
      gap: 9,
      minWidth: 0,
      flexDirection: 'row-reverse',
      textAlign: 'end'
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: away,
    color: awayColor,
    size: 30
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      fontWeight: 700,
      color: 'var(--rv-fg)',
      letterSpacing: '-0.01em'
    }
  }, away, " ", /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      opacity: 0.6
    }
  }, awayFlag)), !compact && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "+9 pts avg")))), !compact && /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 11,
      paddingTop: 10,
      borderTop: '0.5px solid rgba(255,255,255,0.06)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 5
    }
  }, [1.85, 3.20, 4.10].map((o, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      padding: '4px 10px',
      borderRadius: 8,
      background: 'rgba(255,255,255,0.04)',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 1,
      minWidth: 38
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 9,
      color: 'var(--rv-fg-mute)',
      fontWeight: 600
    }
  }, ['1', 'X', '2'][i]), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: 'var(--rv-fg)'
    }
  }, o.toFixed(2))))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: 'var(--rv-primary)'
    }
  }, match.predictors || '1.2K'), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "picks")))));
}

// ─── Tipster FUT-style card ─────────────────────────────────────────
function TipsterCard({
  tipster,
  onFollow,
  t
}) {
  const {
    name,
    handle,
    avatar,
    winRate,
    roi,
    followers,
    verified,
    division,
    rarity = 'elite'
  } = tipster;
  const rarityMap = {
    rookie: ['#78848F', '#1A2330'],
    elite: ['#D4AF37', '#2A2208'],
    legend: ['#BE123C', '#2A0914'],
    icon: ['#E5E4E2', '#1A1A1A']
  };
  const [c1, c2] = rarityMap[rarity] || rarityMap.elite;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      borderRadius: 20,
      padding: 2,
      background: `linear-gradient(135deg, ${c1} 0%, ${c2} 50%, ${c1}44 100%)`,
      boxShadow: `0 4px 20px ${c1}30`
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      background: `linear-gradient(180deg, ${c2} 0%, var(--rv-bg-2) 100%)`,
      borderRadius: 18,
      padding: '14px 14px 12px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 10,
      left: 14,
      right: 14,
      height: 1,
      background: `linear-gradient(90deg, transparent, ${c1}, transparent)`,
      backgroundSize: '200% 100%',
      animation: 'rv-rarity-shine 3s linear infinite'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'flex-start',
      gap: 10,
      marginBottom: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 48,
      height: 48,
      borderRadius: 14,
      background: `linear-gradient(135deg, ${c1}, ${c2})`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'var(--f-display)',
      fontWeight: 800,
      fontSize: 20,
      color: '#050E12',
      flexShrink: 0,
      boxShadow: `0 4px 12px ${c1}40, inset 0 1px 0 rgba(255,255,255,0.3)`
    }
  }, avatar), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14,
      fontWeight: 700,
      color: 'var(--rv-fg)'
    }
  }, name), verified && /*#__PURE__*/React.createElement(VerifiedTick, {
    size: 13
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)'
    }
  }, "@", handle, " \xB7 ", followers), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'inline-block',
      marginTop: 3,
      padding: '1px 6px',
      borderRadius: 4,
      fontSize: 8,
      fontWeight: 800,
      letterSpacing: '0.1em',
      textTransform: 'uppercase',
      background: `${c1}22`,
      color: c1,
      border: `0.5px solid ${c1}66`
    }
  }, rarity)), /*#__PURE__*/React.createElement(DivisionBadge, {
    division: division,
    size: 28
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(3, 1fr)',
      gap: 8,
      padding: '10px 0',
      marginBottom: 10,
      background: 'rgba(0,0,0,0.3)',
      borderRadius: 10,
      border: '0.5px solid rgba(255,255,255,0.04)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-mono",
    style: {
      fontSize: 15,
      fontWeight: 800,
      color: 'var(--rv-primary)'
    }
  }, winRate, "%"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 8.5,
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.05em'
    }
  }, t.win_rate)), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center',
      borderInline: '0.5px solid rgba(255,255,255,0.06)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-mono",
    style: {
      fontSize: 15,
      fontWeight: 800,
      color: roi > 0 ? 'var(--rv-win)' : 'var(--rv-loss)'
    }
  }, "+", roi, "%"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 8.5,
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.05em'
    }
  }, t.roi)), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 3,
      justifyContent: 'center',
      marginBottom: 3
    }
  }, 'WWWLW'.split('').map((r, i) => /*#__PURE__*/React.createElement("span", {
    key: i,
    style: {
      width: 11,
      height: 11,
      borderRadius: 3,
      background: r === 'W' ? 'var(--rv-win)' : r === 'L' ? 'var(--rv-loss)' : 'var(--rv-fg-mute)',
      fontSize: 8,
      color: '#050E12',
      fontWeight: 800,
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, r))), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 8.5,
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.05em'
    }
  }, "L5"))), /*#__PURE__*/React.createElement(BtnPrimary, {
    full: true,
    size: "sm",
    onClick: () => onFollow?.(tipster)
  }, "+ ", t.follow)));
}

// ─── Chat bubble ─────────────────────────────────────────────────────
function ChatBubble({
  msg,
  isOwn
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 8,
      marginBottom: 8,
      flexDirection: isOwn ? 'row-reverse' : 'row',
      alignItems: 'flex-end'
    }
  }, !isOwn && /*#__PURE__*/React.createElement(ClubCrest, {
    name: msg.club,
    color: msg.clubColor,
    size: 26
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      maxWidth: '72%'
    }
  }, !isOwn && /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4,
      marginBottom: 3,
      paddingInline: 10
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: 'var(--rv-fg)'
    }
  }, msg.name), /*#__PURE__*/React.createElement(DivisionBadge, {
    division: msg.division || 'captain',
    size: 12
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '9px 12px',
      background: isOwn ? 'linear-gradient(135deg, rgba(20,231,184,0.18), rgba(20,231,184,0.08))' : 'var(--rv-bg-2)',
      border: isOwn ? '0.5px solid rgba(20,231,184,0.3)' : '0.5px solid var(--rv-border)',
      borderRadius: isOwn ? '16px 16px 4px 16px' : '16px 16px 16px 4px',
      fontSize: 13,
      lineHeight: 1.35,
      color: 'var(--rv-fg)'
    }
  }, msg.text)));
}

// ─── Reward Overlay — confetti + float up ───────────────────────────
function RewardOverlay({
  amount,
  type = 'coins',
  onDone
}) {
  React.useEffect(() => {
    const t = setTimeout(() => onDone?.(), 1800);
    return () => clearTimeout(t);
  }, []);
  const confettis = Array.from({
    length: 18
  });
  const colors = ['#14E7B8', '#1FD5FF', '#A46EF0', '#F5A524', '#D4AF37'];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      zIndex: 80,
      pointerEvents: 'none',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, confettis.map((_, i) => /*#__PURE__*/React.createElement("span", {
    key: i,
    style: {
      position: 'absolute',
      top: '35%',
      left: `${50 + (Math.random() - 0.5) * 40}%`,
      width: 6,
      height: 10,
      background: colors[i % colors.length],
      borderRadius: 1,
      animation: `rv-confetti-fall ${1.2 + Math.random() * 0.8}s var(--ease-out) ${Math.random() * 0.3}s forwards`,
      animationDelay: `${Math.random() * 0.3}s`
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8,
      padding: '14px 22px',
      borderRadius: 16,
      background: 'linear-gradient(135deg, var(--rv-primary), var(--rv-accent))',
      boxShadow: '0 0 40px var(--rv-primary), 0 12px 40px rgba(0,0,0,0.5)',
      animation: 'rv-float-up 1.8s var(--ease-spring) forwards'
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 26
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--f-display)',
      fontSize: 24,
      fontWeight: 800,
      color: '#050E12',
      letterSpacing: '-0.02em'
    }
  }, "+", amount)));
}

// ─── Section Header ─────────────────────────────────────────────────
function SectionHeader({
  title,
  trailing,
  style
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: '14px 18px 8px',
      ...style
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'var(--f-display)',
      fontSize: 13,
      fontWeight: 800,
      letterSpacing: '0.06em',
      textTransform: 'uppercase',
      color: 'var(--rv-fg-2)'
    }
  }, title), trailing);
}
Object.assign(window, {
  MatchCard,
  TipsterCard,
  ChatBubble,
  RewardOverlay,
  SectionHeader
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/cards.jsx", error: String((e && e.message) || e) }); }

// prototype/design-canvas.jsx
try { (() => {
// DesignCanvas.jsx — Figma-ish design canvas wrapper
// Warm gray grid bg + Sections + Artboards + PostIt notes.
// Artboards are reorderable (grip-drag), labels/titles are inline-editable,
// and any artboard can be opened in a fullscreen focus overlay (←/→/Esc).
// State persists to a .design-canvas.state.json sidecar via the host
// bridge. No assets, no deps.
//
// Usage:
//   <DesignCanvas>
//     <DCSection id="onboarding" title="Onboarding" subtitle="First-run variants">
//       <DCArtboard id="a" label="A · Dusk" width={260} height={480}>…</DCArtboard>
//       <DCArtboard id="b" label="B · Minimal" width={260} height={480}>…</DCArtboard>
//     </DCSection>
//   </DesignCanvas>

const DC = {
  bg: '#f0eee9',
  grid: 'rgba(0,0,0,0.06)',
  label: 'rgba(60,50,40,0.7)',
  title: 'rgba(40,30,20,0.85)',
  subtitle: 'rgba(60,50,40,0.6)',
  postitBg: '#fef4a8',
  postitText: '#5a4a2a',
  font: '-apple-system, BlinkMacSystemFont, "Segoe UI", system-ui, sans-serif'
};

// One-time CSS injection (classes are dc-prefixed so they don't collide with
// the hosted design's own styles).
if (typeof document !== 'undefined' && !document.getElementById('dc-styles')) {
  const s = document.createElement('style');
  s.id = 'dc-styles';
  s.textContent = ['.dc-editable{cursor:text;outline:none;white-space:nowrap;border-radius:3px;padding:0 2px;margin:0 -2px}', '.dc-editable:focus{background:#fff;box-shadow:0 0 0 1.5px #c96442}', '[data-dc-slot]{transition:transform .18s cubic-bezier(.2,.7,.3,1)}', '[data-dc-slot].dc-dragging{transition:none;z-index:10;pointer-events:none}', '[data-dc-slot].dc-dragging .dc-card{box-shadow:0 12px 40px rgba(0,0,0,.25),0 0 0 2px #c96442;transform:scale(1.02)}', '.dc-card{transition:box-shadow .15s,transform .15s}', '.dc-card *{scrollbar-width:none}', '.dc-card *::-webkit-scrollbar{display:none}', '.dc-labelrow{display:flex;align-items:center;gap:4px;height:24px}', '.dc-grip{cursor:grab;display:flex;align-items:center;padding:5px 4px;border-radius:4px;transition:background .12s}', '.dc-grip:hover{background:rgba(0,0,0,.08)}', '.dc-grip:active{cursor:grabbing}', '.dc-labeltext{cursor:pointer;border-radius:4px;padding:3px 6px;display:flex;align-items:center;transition:background .12s}', '.dc-labeltext:hover{background:rgba(0,0,0,.05)}', '.dc-expand{position:absolute;bottom:100%;right:0;margin-bottom:5px;z-index:2;opacity:0;transition:opacity .12s,background .12s;', '  width:22px;height:22px;border-radius:5px;border:none;cursor:pointer;padding:0;', '  background:transparent;color:rgba(60,50,40,.7);display:flex;align-items:center;justify-content:center}', '.dc-expand:hover{background:rgba(0,0,0,.06);color:#2a251f}', '[data-dc-slot]:hover .dc-expand{opacity:1}'].join('\n');
  document.head.appendChild(s);
}
const DCCtx = React.createContext(null);

// ─────────────────────────────────────────────────────────────
// DesignCanvas — stateful wrapper around the pan/zoom viewport.
// Owns runtime state (per-section order, renamed titles/labels, focused
// artboard). Order/titles/labels persist to a .design-canvas.state.json
// sidecar next to the HTML. Reads go via plain fetch() so the saved
// arrangement is visible anywhere the HTML + sidecar are served together
// (omelette preview, direct link, downloaded zip). Writes go through the
// host's window.omelette bridge — editing requires the omelette runtime.
// Focus is ephemeral.
// ─────────────────────────────────────────────────────────────
const DC_STATE_FILE = '.design-canvas.state.json';
function DesignCanvas({
  children,
  minScale,
  maxScale,
  style
}) {
  const [state, setState] = React.useState({
    sections: {},
    focus: null
  });
  // Hold rendering until the sidecar read settles so the saved order/titles
  // appear on first paint (no source-order flash). didRead gates writes until
  // the read settles so the empty initial state can't clobber a slow read;
  // skipNextWrite suppresses the one echo-write that would otherwise follow
  // hydration.
  const [ready, setReady] = React.useState(false);
  const didRead = React.useRef(false);
  const skipNextWrite = React.useRef(false);
  React.useEffect(() => {
    let off = false;
    fetch('./' + DC_STATE_FILE).then(r => r.ok ? r.json() : null).then(saved => {
      if (off || !saved || !saved.sections) return;
      skipNextWrite.current = true;
      setState(s => ({
        ...s,
        sections: saved.sections
      }));
    }).catch(() => {}).finally(() => {
      didRead.current = true;
      if (!off) setReady(true);
    });
    const t = setTimeout(() => {
      if (!off) setReady(true);
    }, 150);
    return () => {
      off = true;
      clearTimeout(t);
    };
  }, []);
  React.useEffect(() => {
    if (!didRead.current) return;
    if (skipNextWrite.current) {
      skipNextWrite.current = false;
      return;
    }
    const t = setTimeout(() => {
      window.omelette?.writeFile(DC_STATE_FILE, JSON.stringify({
        sections: state.sections
      })).catch(() => {});
    }, 250);
    return () => clearTimeout(t);
  }, [state.sections]);

  // Build registries synchronously from children so FocusOverlay can read
  // them in the same render. Only direct DCSection > DCArtboard children are
  // walked — wrapping them in other elements opts out of focus/reorder.
  const registry = {}; // slotId -> { sectionId, artboard }
  const sectionMeta = {}; // sectionId -> { title, subtitle, slotIds[] }
  const sectionOrder = [];
  React.Children.forEach(children, sec => {
    if (!sec || sec.type !== DCSection) return;
    const sid = sec.props.id ?? sec.props.title;
    if (!sid) return;
    sectionOrder.push(sid);
    const persisted = state.sections[sid] || {};
    const srcIds = [];
    React.Children.forEach(sec.props.children, ab => {
      if (!ab || ab.type !== DCArtboard) return;
      const aid = ab.props.id ?? ab.props.label;
      if (!aid) return;
      registry[`${sid}/${aid}`] = {
        sectionId: sid,
        artboard: ab
      };
      srcIds.push(aid);
    });
    const kept = (persisted.order || []).filter(k => srcIds.includes(k));
    sectionMeta[sid] = {
      title: persisted.title ?? sec.props.title,
      subtitle: sec.props.subtitle,
      slotIds: [...kept, ...srcIds.filter(k => !kept.includes(k))]
    };
  });
  const api = React.useMemo(() => ({
    state,
    section: id => state.sections[id] || {},
    patchSection: (id, p) => setState(s => ({
      ...s,
      sections: {
        ...s.sections,
        [id]: {
          ...s.sections[id],
          ...(typeof p === 'function' ? p(s.sections[id] || {}) : p)
        }
      }
    })),
    setFocus: slotId => setState(s => ({
      ...s,
      focus: slotId
    }))
  }), [state]);

  // Esc exits focus; any outside pointerdown commits an in-progress rename.
  React.useEffect(() => {
    const onKey = e => {
      if (e.key === 'Escape') api.setFocus(null);
    };
    const onPd = e => {
      const ae = document.activeElement;
      if (ae && ae.isContentEditable && !ae.contains(e.target)) ae.blur();
    };
    document.addEventListener('keydown', onKey);
    document.addEventListener('pointerdown', onPd, true);
    return () => {
      document.removeEventListener('keydown', onKey);
      document.removeEventListener('pointerdown', onPd, true);
    };
  }, [api]);
  return /*#__PURE__*/React.createElement(DCCtx.Provider, {
    value: api
  }, /*#__PURE__*/React.createElement(DCViewport, {
    minScale: minScale,
    maxScale: maxScale,
    style: style
  }, ready && children), state.focus && registry[state.focus] && /*#__PURE__*/React.createElement(DCFocusOverlay, {
    entry: registry[state.focus],
    sectionMeta: sectionMeta,
    sectionOrder: sectionOrder
  }));
}

// ─────────────────────────────────────────────────────────────
// DCViewport — transform-based pan/zoom (internal)
//
// Input mapping (Figma-style):
//   • trackpad pinch  → zoom   (ctrlKey wheel; Safari gesture* events)
//   • trackpad scroll → pan    (two-finger)
//   • mouse wheel     → zoom   (notched; distinguished from trackpad scroll)
//   • middle-drag / primary-drag-on-bg → pan
//
// Transform state lives in a ref and is written straight to the DOM
// (translate3d + will-change) so wheel ticks don't go through React —
// keeps pans at 60fps on dense canvases.
// ─────────────────────────────────────────────────────────────
function DCViewport({
  children,
  minScale = 0.1,
  maxScale = 8,
  style = {}
}) {
  const vpRef = React.useRef(null);
  const worldRef = React.useRef(null);
  const tf = React.useRef({
    x: 0,
    y: 0,
    scale: 1
  });
  const apply = React.useCallback(() => {
    const {
      x,
      y,
      scale
    } = tf.current;
    const el = worldRef.current;
    if (el) el.style.transform = `translate3d(${x}px, ${y}px, 0) scale(${scale})`;
  }, []);
  React.useEffect(() => {
    const vp = vpRef.current;
    if (!vp) return;
    const zoomAt = (cx, cy, factor) => {
      const r = vp.getBoundingClientRect();
      const px = cx - r.left,
        py = cy - r.top;
      const t = tf.current;
      const next = Math.min(maxScale, Math.max(minScale, t.scale * factor));
      const k = next / t.scale;
      // keep the world point under the cursor fixed
      t.x = px - (px - t.x) * k;
      t.y = py - (py - t.y) * k;
      t.scale = next;
      apply();
    };

    // Mouse-wheel vs trackpad-scroll heuristic. A physical wheel sends
    // line-mode deltas (Firefox) or large integer pixel deltas with no X
    // component (Chrome/Safari, typically multiples of 100/120). Trackpad
    // two-finger scroll sends small/fractional pixel deltas, often with
    // non-zero deltaX. ctrlKey is set by the browser for trackpad pinch.
    const isMouseWheel = e => e.deltaMode !== 0 || e.deltaX === 0 && Number.isInteger(e.deltaY) && Math.abs(e.deltaY) >= 40;
    const onWheel = e => {
      e.preventDefault();
      if (isGesturing) return; // Safari: gesture* owns the pinch — discard concurrent wheels
      if (e.ctrlKey) {
        // trackpad pinch (or explicit ctrl+wheel)
        zoomAt(e.clientX, e.clientY, Math.exp(-e.deltaY * 0.01));
      } else if (isMouseWheel(e)) {
        // notched mouse wheel — fixed-ratio step per click
        zoomAt(e.clientX, e.clientY, Math.exp(-Math.sign(e.deltaY) * 0.18));
      } else {
        // trackpad two-finger scroll — pan
        tf.current.x -= e.deltaX;
        tf.current.y -= e.deltaY;
        apply();
      }
    };

    // Safari sends native gesture* events for trackpad pinch with a smooth
    // e.scale; preferring these over the ctrl+wheel fallback gives a much
    // better feel there. No-ops on other browsers. Safari also fires
    // ctrlKey wheel events during the same pinch — isGesturing makes
    // onWheel drop those entirely so they neither zoom nor pan.
    let gsBase = 1;
    let isGesturing = false;
    const onGestureStart = e => {
      e.preventDefault();
      isGesturing = true;
      gsBase = tf.current.scale;
    };
    const onGestureChange = e => {
      e.preventDefault();
      zoomAt(e.clientX, e.clientY, gsBase * e.scale / tf.current.scale);
    };
    const onGestureEnd = e => {
      e.preventDefault();
      isGesturing = false;
    };

    // Drag-pan: middle button anywhere, or primary button on canvas
    // background (anything that isn't an artboard or an inline editor).
    let drag = null;
    const onPointerDown = e => {
      const onBg = !e.target.closest('[data-dc-slot], .dc-editable');
      if (!(e.button === 1 || e.button === 0 && onBg)) return;
      e.preventDefault();
      vp.setPointerCapture(e.pointerId);
      drag = {
        id: e.pointerId,
        lx: e.clientX,
        ly: e.clientY
      };
      vp.style.cursor = 'grabbing';
    };
    const onPointerMove = e => {
      if (!drag || e.pointerId !== drag.id) return;
      tf.current.x += e.clientX - drag.lx;
      tf.current.y += e.clientY - drag.ly;
      drag.lx = e.clientX;
      drag.ly = e.clientY;
      apply();
    };
    const onPointerUp = e => {
      if (!drag || e.pointerId !== drag.id) return;
      vp.releasePointerCapture(e.pointerId);
      drag = null;
      vp.style.cursor = '';
    };
    vp.addEventListener('wheel', onWheel, {
      passive: false
    });
    vp.addEventListener('gesturestart', onGestureStart, {
      passive: false
    });
    vp.addEventListener('gesturechange', onGestureChange, {
      passive: false
    });
    vp.addEventListener('gestureend', onGestureEnd, {
      passive: false
    });
    vp.addEventListener('pointerdown', onPointerDown);
    vp.addEventListener('pointermove', onPointerMove);
    vp.addEventListener('pointerup', onPointerUp);
    vp.addEventListener('pointercancel', onPointerUp);
    return () => {
      vp.removeEventListener('wheel', onWheel);
      vp.removeEventListener('gesturestart', onGestureStart);
      vp.removeEventListener('gesturechange', onGestureChange);
      vp.removeEventListener('gestureend', onGestureEnd);
      vp.removeEventListener('pointerdown', onPointerDown);
      vp.removeEventListener('pointermove', onPointerMove);
      vp.removeEventListener('pointerup', onPointerUp);
      vp.removeEventListener('pointercancel', onPointerUp);
    };
  }, [apply, minScale, maxScale]);
  const gridSvg = `url("data:image/svg+xml,%3Csvg width='120' height='120' xmlns='http://www.w3.org/2000/svg'%3E%3Cpath d='M120 0H0v120' fill='none' stroke='${encodeURIComponent(DC.grid)}' stroke-width='1'/%3E%3C/svg%3E")`;
  return /*#__PURE__*/React.createElement("div", {
    ref: vpRef,
    className: "design-canvas",
    style: {
      height: '100vh',
      width: '100vw',
      background: DC.bg,
      overflow: 'hidden',
      overscrollBehavior: 'none',
      touchAction: 'none',
      position: 'relative',
      fontFamily: DC.font,
      boxSizing: 'border-box',
      ...style
    }
  }, /*#__PURE__*/React.createElement("div", {
    ref: worldRef,
    style: {
      position: 'absolute',
      top: 0,
      left: 0,
      transformOrigin: '0 0',
      willChange: 'transform',
      width: 'max-content',
      minWidth: '100%',
      minHeight: '100%',
      padding: '60px 0 80px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: -6000,
      backgroundImage: gridSvg,
      backgroundSize: '120px 120px',
      pointerEvents: 'none',
      zIndex: -1
    }
  }), children));
}

// ─────────────────────────────────────────────────────────────
// DCSection — editable title + h-row of artboards in persisted order
// ─────────────────────────────────────────────────────────────
function DCSection({
  id,
  title,
  subtitle,
  children,
  gap = 48
}) {
  const ctx = React.useContext(DCCtx);
  const sid = id ?? title;
  const all = React.Children.toArray(children);
  const artboards = all.filter(c => c && c.type === DCArtboard);
  const rest = all.filter(c => !(c && c.type === DCArtboard));
  const srcOrder = artboards.map(a => a.props.id ?? a.props.label);
  const sec = ctx && sid && ctx.section(sid) || {};
  const order = React.useMemo(() => {
    const kept = (sec.order || []).filter(k => srcOrder.includes(k));
    return [...kept, ...srcOrder.filter(k => !kept.includes(k))];
  }, [sec.order, srcOrder.join('|')]);
  const byId = Object.fromEntries(artboards.map(a => [a.props.id ?? a.props.label, a]));
  return /*#__PURE__*/React.createElement("div", {
    "data-dc-section": sid,
    style: {
      marginBottom: 80,
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 60px 56px'
    }
  }, /*#__PURE__*/React.createElement(DCEditable, {
    tag: "div",
    value: sec.title ?? title,
    onChange: v => ctx && sid && ctx.patchSection(sid, {
      title: v
    }),
    style: {
      fontSize: 28,
      fontWeight: 600,
      color: DC.title,
      letterSpacing: -0.4,
      marginBottom: 6,
      display: 'inline-block'
    }
  }), subtitle && /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 16,
      color: DC.subtitle
    }
  }, subtitle)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap,
      padding: '0 60px',
      alignItems: 'flex-start',
      width: 'max-content'
    }
  }, order.map(k => /*#__PURE__*/React.createElement(DCArtboardFrame, {
    key: k,
    sectionId: sid,
    artboard: byId[k],
    order: order,
    label: (sec.labels || {})[k] ?? byId[k].props.label,
    onRename: v => ctx && ctx.patchSection(sid, x => ({
      labels: {
        ...x.labels,
        [k]: v
      }
    })),
    onReorder: next => ctx && ctx.patchSection(sid, {
      order: next
    }),
    onFocus: () => ctx && ctx.setFocus(`${sid}/${k}`)
  }))), rest);
}

// DCArtboard — marker; rendered by DCArtboardFrame via DCSection.
function DCArtboard() {
  return null;
}
function DCArtboardFrame({
  sectionId,
  artboard,
  label,
  order,
  onRename,
  onReorder,
  onFocus
}) {
  const {
    id: rawId,
    label: rawLabel,
    width = 260,
    height = 480,
    children,
    style = {}
  } = artboard.props;
  const id = rawId ?? rawLabel;
  const ref = React.useRef(null);

  // Live drag-reorder: dragged card sticks to cursor; siblings slide into
  // their would-be slots in real time via transforms. DOM order only
  // changes on drop.
  const onGripDown = e => {
    e.preventDefault();
    e.stopPropagation();
    const me = ref.current;
    // translateX is applied in local (pre-scale) space but pointer deltas and
    // getBoundingClientRect().left are screen-space — divide by the viewport's
    // current scale so the dragged card tracks the cursor at any zoom level.
    const scale = me.getBoundingClientRect().width / me.offsetWidth || 1;
    const peers = Array.from(document.querySelectorAll(`[data-dc-section="${sectionId}"] [data-dc-slot]`));
    const homes = peers.map(el => ({
      el,
      id: el.dataset.dcSlot,
      x: el.getBoundingClientRect().left
    }));
    const slotXs = homes.map(h => h.x);
    const startIdx = order.indexOf(id);
    const startX = e.clientX;
    let liveOrder = order.slice();
    me.classList.add('dc-dragging');
    const layout = () => {
      for (const h of homes) {
        if (h.id === id) continue;
        const slot = liveOrder.indexOf(h.id);
        h.el.style.transform = `translateX(${(slotXs[slot] - h.x) / scale}px)`;
      }
    };
    const move = ev => {
      const dx = ev.clientX - startX;
      me.style.transform = `translateX(${dx / scale}px)`;
      const cur = homes[startIdx].x + dx;
      let nearest = 0,
        best = Infinity;
      for (let i = 0; i < slotXs.length; i++) {
        const d = Math.abs(slotXs[i] - cur);
        if (d < best) {
          best = d;
          nearest = i;
        }
      }
      if (liveOrder.indexOf(id) !== nearest) {
        liveOrder = order.filter(k => k !== id);
        liveOrder.splice(nearest, 0, id);
        layout();
      }
    };
    const up = () => {
      document.removeEventListener('pointermove', move);
      document.removeEventListener('pointerup', up);
      const finalSlot = liveOrder.indexOf(id);
      me.classList.remove('dc-dragging');
      me.style.transform = `translateX(${(slotXs[finalSlot] - homes[startIdx].x) / scale}px)`;
      // After the settle transition, kill transitions + clear transforms +
      // commit the reorder in the same frame so there's no visual snap-back.
      setTimeout(() => {
        for (const h of homes) {
          h.el.style.transition = 'none';
          h.el.style.transform = '';
        }
        if (liveOrder.join('|') !== order.join('|')) onReorder(liveOrder);
        requestAnimationFrame(() => requestAnimationFrame(() => {
          for (const h of homes) h.el.style.transition = '';
        }));
      }, 180);
    };
    document.addEventListener('pointermove', move);
    document.addEventListener('pointerup', up);
  };
  return /*#__PURE__*/React.createElement("div", {
    ref: ref,
    "data-dc-slot": id,
    style: {
      position: 'relative',
      flexShrink: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "dc-labelrow",
    style: {
      position: 'absolute',
      bottom: '100%',
      left: -4,
      marginBottom: 4,
      color: DC.label
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "dc-grip",
    onPointerDown: onGripDown,
    title: "Drag to reorder"
  }, /*#__PURE__*/React.createElement("svg", {
    width: "9",
    height: "13",
    viewBox: "0 0 9 13",
    fill: "currentColor"
  }, /*#__PURE__*/React.createElement("circle", {
    cx: "2",
    cy: "2",
    r: "1.1"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "7",
    cy: "2",
    r: "1.1"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "2",
    cy: "6.5",
    r: "1.1"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "7",
    cy: "6.5",
    r: "1.1"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "2",
    cy: "11",
    r: "1.1"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "7",
    cy: "11",
    r: "1.1"
  }))), /*#__PURE__*/React.createElement("div", {
    className: "dc-labeltext",
    onClick: onFocus,
    title: "Click to focus"
  }, /*#__PURE__*/React.createElement(DCEditable, {
    value: label,
    onChange: onRename,
    onClick: e => e.stopPropagation(),
    style: {
      fontSize: 15,
      fontWeight: 500,
      color: DC.label,
      lineHeight: 1
    }
  }))), /*#__PURE__*/React.createElement("button", {
    className: "dc-expand",
    onClick: onFocus,
    onPointerDown: e => e.stopPropagation(),
    title: "Focus"
  }, /*#__PURE__*/React.createElement("svg", {
    width: "12",
    height: "12",
    viewBox: "0 0 12 12",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.6",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M7 1h4v4M5 11H1V7M11 1L7.5 4.5M1 11l3.5-3.5"
  }))), /*#__PURE__*/React.createElement("div", {
    className: "dc-card",
    style: {
      borderRadius: 2,
      boxShadow: '0 1px 3px rgba(0,0,0,.08),0 4px 16px rgba(0,0,0,.06)',
      overflow: 'hidden',
      width,
      height,
      background: '#fff',
      ...style
    }
  }, children || /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      color: '#bbb',
      fontSize: 13,
      fontFamily: DC.font
    }
  }, id)));
}

// Inline rename — commits on blur or Enter.
function DCEditable({
  value,
  onChange,
  style,
  tag = 'span',
  onClick
}) {
  const T = tag;
  return /*#__PURE__*/React.createElement(T, {
    className: "dc-editable",
    contentEditable: true,
    suppressContentEditableWarning: true,
    onClick: onClick,
    onPointerDown: e => e.stopPropagation(),
    onBlur: e => onChange && onChange(e.currentTarget.textContent),
    onKeyDown: e => {
      if (e.key === 'Enter') {
        e.preventDefault();
        e.currentTarget.blur();
      }
    },
    style: style
  }, value);
}

// ─────────────────────────────────────────────────────────────
// Focus mode — overlay one artboard; ←/→ within section, ↑/↓ across
// sections, Esc or backdrop click to exit.
// ─────────────────────────────────────────────────────────────
function DCFocusOverlay({
  entry,
  sectionMeta,
  sectionOrder
}) {
  const ctx = React.useContext(DCCtx);
  const {
    sectionId,
    artboard
  } = entry;
  const sec = ctx.section(sectionId);
  const meta = sectionMeta[sectionId];
  const peers = meta.slotIds;
  const aid = artboard.props.id ?? artboard.props.label;
  const idx = peers.indexOf(aid);
  const secIdx = sectionOrder.indexOf(sectionId);
  const go = d => {
    const n = peers[(idx + d + peers.length) % peers.length];
    if (n) ctx.setFocus(`${sectionId}/${n}`);
  };
  const goSection = d => {
    const ns = sectionOrder[(secIdx + d + sectionOrder.length) % sectionOrder.length];
    const first = sectionMeta[ns] && sectionMeta[ns].slotIds[0];
    if (first) ctx.setFocus(`${ns}/${first}`);
  };
  React.useEffect(() => {
    const k = e => {
      if (e.key === 'ArrowLeft') {
        e.preventDefault();
        go(-1);
      }
      if (e.key === 'ArrowRight') {
        e.preventDefault();
        go(1);
      }
      if (e.key === 'ArrowUp') {
        e.preventDefault();
        goSection(-1);
      }
      if (e.key === 'ArrowDown') {
        e.preventDefault();
        goSection(1);
      }
    };
    document.addEventListener('keydown', k);
    return () => document.removeEventListener('keydown', k);
  });
  const {
    width = 260,
    height = 480,
    children
  } = artboard.props;
  const [vp, setVp] = React.useState({
    w: window.innerWidth,
    h: window.innerHeight
  });
  React.useEffect(() => {
    const r = () => setVp({
      w: window.innerWidth,
      h: window.innerHeight
    });
    window.addEventListener('resize', r);
    return () => window.removeEventListener('resize', r);
  }, []);
  const scale = Math.max(0.1, Math.min((vp.w - 200) / width, (vp.h - 260) / height, 2));
  const [ddOpen, setDd] = React.useState(false);
  const Arrow = ({
    dir,
    onClick
  }) => /*#__PURE__*/React.createElement("button", {
    onClick: e => {
      e.stopPropagation();
      onClick();
    },
    style: {
      position: 'absolute',
      top: '50%',
      [dir]: 28,
      transform: 'translateY(-50%)',
      border: 'none',
      background: 'rgba(255,255,255,.08)',
      color: 'rgba(255,255,255,.9)',
      width: 44,
      height: 44,
      borderRadius: 22,
      fontSize: 18,
      cursor: 'pointer',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      transition: 'background .15s'
    },
    onMouseEnter: e => e.currentTarget.style.background = 'rgba(255,255,255,.18)',
    onMouseLeave: e => e.currentTarget.style.background = 'rgba(255,255,255,.08)'
  }, /*#__PURE__*/React.createElement("svg", {
    width: "18",
    height: "18",
    viewBox: "0 0 18 18",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "2",
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: dir === 'left' ? 'M11 3L5 9l6 6' : 'M7 3l6 6-6 6'
  })));

  // Portal to body so position:fixed is the real viewport regardless of any
  // transform on DesignCanvas's ancestors (including the canvas zoom itself).
  return ReactDOM.createPortal(/*#__PURE__*/React.createElement("div", {
    onClick: () => ctx.setFocus(null),
    onWheel: e => e.preventDefault(),
    style: {
      position: 'fixed',
      inset: 0,
      zIndex: 100,
      background: 'rgba(24,20,16,.6)',
      backdropFilter: 'blur(14px)',
      fontFamily: DC.font,
      color: '#fff'
    }
  }, /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    style: {
      position: 'absolute',
      top: 0,
      left: 0,
      right: 0,
      height: 72,
      display: 'flex',
      alignItems: 'flex-start',
      padding: '16px 20px 0',
      gap: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement("button", {
    onClick: () => setDd(o => !o),
    style: {
      border: 'none',
      background: 'transparent',
      color: '#fff',
      cursor: 'pointer',
      padding: '6px 8px',
      borderRadius: 6,
      textAlign: 'left',
      fontFamily: 'inherit'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 18,
      fontWeight: 600,
      letterSpacing: -0.3
    }
  }, meta.title), /*#__PURE__*/React.createElement("svg", {
    width: "11",
    height: "11",
    viewBox: "0 0 11 11",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "1.8",
    strokeLinecap: "round",
    style: {
      opacity: .7
    }
  }, /*#__PURE__*/React.createElement("path", {
    d: "M2 4l3.5 3.5L9 4"
  }))), meta.subtitle && /*#__PURE__*/React.createElement("span", {
    style: {
      display: 'block',
      fontSize: 13,
      opacity: .6,
      fontWeight: 400,
      marginTop: 2
    }
  }, meta.subtitle)), ddOpen && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: '100%',
      left: 0,
      marginTop: 4,
      background: '#2a251f',
      borderRadius: 8,
      boxShadow: '0 8px 32px rgba(0,0,0,.4)',
      padding: 4,
      minWidth: 200,
      zIndex: 10
    }
  }, sectionOrder.map(sid => /*#__PURE__*/React.createElement("button", {
    key: sid,
    onClick: () => {
      setDd(false);
      const f = sectionMeta[sid].slotIds[0];
      if (f) ctx.setFocus(`${sid}/${f}`);
    },
    style: {
      display: 'block',
      width: '100%',
      textAlign: 'left',
      border: 'none',
      cursor: 'pointer',
      background: sid === sectionId ? 'rgba(255,255,255,.1)' : 'transparent',
      color: '#fff',
      padding: '8px 12px',
      borderRadius: 5,
      fontSize: 14,
      fontWeight: sid === sectionId ? 600 : 400,
      fontFamily: 'inherit'
    }
  }, sectionMeta[sid].title)))), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }), /*#__PURE__*/React.createElement("button", {
    onClick: () => ctx.setFocus(null),
    onMouseEnter: e => e.currentTarget.style.background = 'rgba(255,255,255,.12)',
    onMouseLeave: e => e.currentTarget.style.background = 'transparent',
    style: {
      border: 'none',
      background: 'transparent',
      color: 'rgba(255,255,255,.7)',
      width: 32,
      height: 32,
      borderRadius: 16,
      fontSize: 20,
      cursor: 'pointer',
      lineHeight: 1,
      transition: 'background .12s'
    }
  }, "\xD7")), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 64,
      bottom: 56,
      left: 100,
      right: 100,
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    style: {
      width: width * scale,
      height: height * scale,
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width,
      height,
      transform: `scale(${scale})`,
      transformOrigin: 'top left',
      background: '#fff',
      borderRadius: 2,
      overflow: 'hidden',
      boxShadow: '0 20px 80px rgba(0,0,0,.4)'
    }
  }, children || /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      color: '#bbb'
    }
  }, aid))), /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    style: {
      fontSize: 14,
      fontWeight: 500,
      opacity: .85,
      textAlign: 'center'
    }
  }, (sec.labels || {})[aid] ?? artboard.props.label, /*#__PURE__*/React.createElement("span", {
    style: {
      opacity: .5,
      marginLeft: 10,
      fontVariantNumeric: 'tabular-nums'
    }
  }, idx + 1, " / ", peers.length))), /*#__PURE__*/React.createElement(Arrow, {
    dir: "left",
    onClick: () => go(-1)
  }), /*#__PURE__*/React.createElement(Arrow, {
    dir: "right",
    onClick: () => go(1)
  }), /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    style: {
      position: 'absolute',
      bottom: 20,
      left: '50%',
      transform: 'translateX(-50%)',
      display: 'flex',
      gap: 8
    }
  }, peers.map((p, i) => /*#__PURE__*/React.createElement("button", {
    key: p,
    onClick: () => ctx.setFocus(`${sectionId}/${p}`),
    style: {
      border: 'none',
      padding: 0,
      cursor: 'pointer',
      width: 6,
      height: 6,
      borderRadius: 3,
      background: i === idx ? '#fff' : 'rgba(255,255,255,.3)'
    }
  })))), document.body);
}

// ─────────────────────────────────────────────────────────────
// Post-it — absolute-positioned sticky note
// ─────────────────────────────────────────────────────────────
function DCPostIt({
  children,
  top,
  left,
  right,
  bottom,
  rotate = -2,
  width = 180
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top,
      left,
      right,
      bottom,
      width,
      background: DC.postitBg,
      padding: '14px 16px',
      fontFamily: '"Comic Sans MS", "Marker Felt", "Segoe Print", cursive',
      fontSize: 14,
      lineHeight: 1.4,
      color: DC.postitText,
      boxShadow: '0 2px 8px rgba(0,0,0,0.12), 0 1px 2px rgba(0,0,0,0.08)',
      transform: `rotate(${rotate}deg)`,
      zIndex: 5
    }
  }, children);
}
Object.assign(window, {
  DesignCanvas,
  DCSection,
  DCArtboard,
  DCPostIt
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/design-canvas.jsx", error: String((e && e.message) || e) }); }

// prototype/i18n.js
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — i18n strings (EN primary · FR · AR)
// ═══════════════════════════════════════════════════════════════════

const RV_I18N = {
  en: {
    dir: 'ltr',
    code: 'EN',
    // brand
    tagline: 'Football · Between Rivals',
    // onboarding
    ob1_title: 'Live scores\nthat feel alive.',
    ob1_body: 'Every goal, every card, every substitution — in real time with xG and momentum.',
    ob2_title: 'Predict.\nEarn coins.\nClimb divisions.',
    ob2_body: 'Virtual coins only. No real money. Pure skill-based ranking.',
    ob3_title: 'Rival fans.\nOne arena.',
    ob3_body: 'Follow verified tipsters, join match chat, and prove you know ball.',
    continue: 'Continue',
    get_started: 'Get Started',
    skip: 'Skip',
    age_gate: 'I\'m 18 or older · I agree to Terms & Privacy',
    // tabs
    tab_home: 'Home',
    tab_matches: 'Matches',
    tab_tipsters: 'Tipsters',
    tab_chat: 'Chat',
    tab_profile: 'Profile',
    // home
    live_now: 'Live Now',
    today: 'Today',
    tomorrow: 'Tomorrow',
    country_war: 'Country War · WC2026',
    ma_vs_br: 'Morocco vs Brazil',
    coins: 'Coins',
    xp: 'XP',
    streak: 'Streak',
    day: 'day',
    days: 'days',
    // match
    predict_this: 'Predict This Match',
    kickoff_in: 'Kick-off in',
    live: 'LIVE',
    ft: 'FT',
    ht: 'HT',
    tab_overview: 'Overview',
    tab_stats: 'Stats',
    tab_lineups: 'Lineups',
    tab_chat_t: 'Chat',
    momentum: 'Momentum',
    xg: 'Expected Goals',
    possession: 'Possession',
    ai_analyst: 'AI Analyst',
    ai_tip: 'Morocco press high — Brazil dropping to 48% possession. Historically when Brazil < 50%, under 2.5 hits 67%.',
    // prediction
    your_pick: 'Your Pick',
    pick_home: 'Home',
    pick_draw: 'Draw',
    pick_away: 'Away',
    stake: 'Stake',
    potential: 'Potential',
    odds: 'Odds',
    confirm_prediction: 'Lock In Prediction',
    prediction_locked: 'Locked In',
    predict_hint: 'Tap a pick then slide your stake',
    virtual_disclaimer: 'Virtual coins only · No real money · 18+',
    // tipsters
    tipsters_title: 'Tipsters',
    verified: 'Verified',
    trending: 'Trending',
    new_tip: 'New',
    top_roi: 'Top ROI',
    follow: 'Follow',
    following: 'Following',
    win_rate: 'Win Rate',
    roi: 'ROI',
    last_30: 'Last 30',
    // chat
    chat_placeholder: 'Say something...',
    react: 'React',
    send: 'Send',
    match_chat: 'Match Chat',
    online: 'online',
    // leaderboard
    leaderboard: 'Leaderboard',
    this_week: 'This Week',
    season: 'Season',
    all_time: 'All Time',
    your_rank: 'Your Rank',
    // profile
    stats: 'Stats',
    achievements: 'Achievements',
    predictions: 'Predictions',
    wins: 'Wins',
    losses: 'Losses',
    division: 'Division',
    xp_to_next: 'XP to',
    // store
    store: 'Store',
    coin_packs: 'Coin Packs',
    wc_pack: 'WC2026 Nations',
    best_value: 'Best Value',
    open_pack: 'Open Pack',
    buy: 'Buy',
    // missions
    missions: 'Missions',
    daily: 'Daily',
    weekly: 'Weekly',
    claim: 'Claim',
    // rewards
    you_earned: 'You Earned',
    coins_won: 'Coins',
    // common
    back: 'Back',
    close: 'Close',
    share: 'Share',
    dismiss: 'Dismiss',
    // divisions
    rookie: 'Rookie',
    starter: 'Starter',
    captain: 'Captain',
    ultra: 'Ultra',
    elite: 'Elite',
    legend: 'Legend',
    icon: 'Icon'
  },
  fr: {
    dir: 'ltr',
    code: 'FR',
    tagline: 'Le foot · entre rivaux',
    ob1_title: 'Des scores en direct\nqui vibrent.',
    ob1_body: 'Chaque but, chaque carton, chaque changement — en temps réel avec xG et momentum.',
    ob2_title: 'Prédis.\nGagne des coins.\nMonte les divisions.',
    ob2_body: 'Coins virtuels uniquement. Zéro argent réel. Classement 100% skill.',
    ob3_title: 'Des fans rivaux.\nUne seule arène.',
    ob3_body: 'Suis les tipsters vérifiés, rejoins les chats de match, prouve que tu connais le foot.',
    continue: 'Continuer',
    get_started: 'Commencer',
    skip: 'Passer',
    age_gate: 'J\'ai 18 ans ou plus · J\'accepte les CGU et la Confidentialité',
    tab_home: 'Accueil',
    tab_matches: 'Matchs',
    tab_tipsters: 'Tipsters',
    tab_chat: 'Chat',
    tab_profile: 'Profil',
    live_now: 'En direct',
    today: 'Aujourd\'hui',
    tomorrow: 'Demain',
    country_war: 'Guerre des Nations · WC2026',
    ma_vs_br: 'Maroc vs Brésil',
    coins: 'Coins',
    xp: 'XP',
    streak: 'Série',
    day: 'jour',
    days: 'jours',
    predict_this: 'Prédire ce match',
    kickoff_in: 'Coup d\'envoi dans',
    live: 'DIRECT',
    ft: 'FT',
    ht: 'MT',
    tab_overview: 'Aperçu',
    tab_stats: 'Stats',
    tab_lineups: 'Compos',
    tab_chat_t: 'Chat',
    momentum: 'Momentum',
    xg: 'Buts attendus',
    possession: 'Possession',
    ai_analyst: 'Analyste IA',
    ai_tip: 'Le Maroc presse haut — le Brésil tombe à 48% de possession. Historiquement quand le Brésil < 50%, le moins de 2.5 sort à 67%.',
    your_pick: 'Ton choix',
    pick_home: 'Domicile',
    pick_draw: 'Nul',
    pick_away: 'Extérieur',
    stake: 'Mise',
    potential: 'Potentiel',
    odds: 'Cote',
    confirm_prediction: 'Valider la prédiction',
    prediction_locked: 'Validé',
    predict_hint: 'Touche un choix puis glisse ta mise',
    virtual_disclaimer: 'Coins virtuels uniquement · Aucun argent réel · 18+',
    tipsters_title: 'Tipsters',
    verified: 'Vérifié',
    trending: 'Tendance',
    new_tip: 'Nouveau',
    top_roi: 'Top ROI',
    follow: 'Suivre',
    following: 'Suivi',
    win_rate: 'Taux de victoire',
    roi: 'ROI',
    last_30: '30 derniers',
    chat_placeholder: 'Écris un message...',
    react: 'Réagir',
    send: 'Envoyer',
    match_chat: 'Chat du match',
    online: 'en ligne',
    leaderboard: 'Classement',
    this_week: 'Cette semaine',
    season: 'Saison',
    all_time: 'Tout',
    your_rank: 'Ton rang',
    stats: 'Stats',
    achievements: 'Succès',
    predictions: 'Prédictions',
    wins: 'Victoires',
    losses: 'Défaites',
    division: 'Division',
    xp_to_next: 'XP vers',
    store: 'Boutique',
    coin_packs: 'Packs de coins',
    wc_pack: 'Nations WC2026',
    best_value: 'Meilleur prix',
    open_pack: 'Ouvrir',
    buy: 'Acheter',
    missions: 'Missions',
    daily: 'Quotidien',
    weekly: 'Hebdo',
    claim: 'Réclamer',
    you_earned: 'Tu as gagné',
    coins_won: 'Coins',
    back: 'Retour',
    close: 'Fermer',
    share: 'Partager',
    dismiss: 'OK',
    rookie: 'Rookie',
    starter: 'Starter',
    captain: 'Capitaine',
    ultra: 'Ultra',
    elite: 'Élite',
    legend: 'Légende',
    icon: 'Icône'
  },
  ar: {
    dir: 'rtl',
    code: 'AR',
    tagline: 'كرة القدم · بين المتنافسين',
    ob1_title: 'نتائج مباشرة\nتنبض بالحياة.',
    ob1_body: 'كل هدف، كل بطاقة، كل تبديل — في الزمن الحقيقي مع xG والزخم.',
    ob2_title: 'توقّع.\nاربح نقاطاً.\nتقدّم في الدرجات.',
    ob2_body: 'نقاط افتراضية فقط. لا أموال حقيقية. ترتيب قائم على المهارة.',
    ob3_title: 'مشجعون متنافسون.\nحلبة واحدة.',
    ob3_body: 'تابع أفضل المحللين، انضم لدردشة المباريات، أثبت أنك تعرف الكرة.',
    continue: 'متابعة',
    get_started: 'ابدأ',
    skip: 'تخطّي',
    age_gate: 'عمري 18 سنة أو أكثر · أوافق على الشروط والخصوصية',
    tab_home: 'الرئيسية',
    tab_matches: 'المباريات',
    tab_tipsters: 'المحللون',
    tab_chat: 'دردشة',
    tab_profile: 'ملفي',
    live_now: 'مباشر',
    today: 'اليوم',
    tomorrow: 'غداً',
    country_war: 'حرب الأمم · كأس العالم 2026',
    ma_vs_br: 'المغرب × البرازيل',
    coins: 'نقاط',
    xp: 'خبرة',
    streak: 'سلسلة',
    day: 'يوم',
    days: 'أيام',
    predict_this: 'توقّع هذه المباراة',
    kickoff_in: 'الانطلاق بعد',
    live: 'مباشر',
    ft: 'ن.ن',
    ht: 'ش1',
    tab_overview: 'نظرة',
    tab_stats: 'إحصاءات',
    tab_lineups: 'التشكيلة',
    tab_chat_t: 'دردشة',
    momentum: 'الزخم',
    xg: 'الأهداف المتوقعة',
    possession: 'الاستحواذ',
    ai_analyst: 'محلل الذكاء الاصطناعي',
    ai_tip: 'المغرب يضغط عالياً — البرازيل تنخفض إلى 48٪ استحواذ. تاريخياً عند انخفاض البرازيل تحت 50٪، أقل من 2.5 يتحقق بنسبة 67٪.',
    your_pick: 'توقّعك',
    pick_home: 'الفريق الأول',
    pick_draw: 'تعادل',
    pick_away: 'الضيف',
    stake: 'الرهان',
    potential: 'المحتمل',
    odds: 'الاحتمال',
    confirm_prediction: 'تأكيد التوقّع',
    prediction_locked: 'مؤكّد',
    predict_hint: 'اختر ثم مرّر رهانك',
    virtual_disclaimer: 'نقاط افتراضية فقط · لا أموال حقيقية · 18+',
    tipsters_title: 'المحللون',
    verified: 'موثّق',
    trending: 'رائج',
    new_tip: 'جديد',
    top_roi: 'أفضل عائد',
    follow: 'متابعة',
    following: 'تتابع',
    win_rate: 'نسبة الفوز',
    roi: 'العائد',
    last_30: 'آخر 30',
    chat_placeholder: 'اكتب رسالة...',
    react: 'تفاعل',
    send: 'إرسال',
    match_chat: 'دردشة المباراة',
    online: 'متصل',
    leaderboard: 'الترتيب',
    this_week: 'هذا الأسبوع',
    season: 'الموسم',
    all_time: 'كل الوقت',
    your_rank: 'ترتيبك',
    stats: 'إحصاءات',
    achievements: 'إنجازات',
    predictions: 'توقعات',
    wins: 'فوز',
    losses: 'خسارة',
    division: 'الدرجة',
    xp_to_next: 'خبرة إلى',
    store: 'المتجر',
    coin_packs: 'حزم النقاط',
    wc_pack: 'أمم 2026',
    best_value: 'أفضل قيمة',
    open_pack: 'افتح',
    buy: 'شراء',
    missions: 'المهام',
    daily: 'يومي',
    weekly: 'أسبوعي',
    claim: 'استلم',
    you_earned: 'لقد ربحت',
    coins_won: 'نقطة',
    back: 'رجوع',
    close: 'إغلاق',
    share: 'شارك',
    dismiss: 'تمام',
    rookie: 'مبتدئ',
    starter: 'ناشئ',
    captain: 'قائد',
    ultra: 'ألترا',
    elite: 'نخبة',
    legend: 'أسطورة',
    icon: 'أيقونة'
  }
};
window.RV_I18N = RV_I18N;
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/i18n.js", error: String((e && e.message) || e) }); }

// prototype/ios-frame.jsx
try { (() => {
// iOS.jsx — Simplified iOS 26 (Liquid Glass) device frame
// Based on the iOS 26 UI Kit + Figma status bar spec. No assets, no deps.
// Exports: IOSDevice, IOSStatusBar, IOSNavBar, IOSGlassPill, IOSList, IOSListRow, IOSKeyboard

// ─────────────────────────────────────────────────────────────
// Status bar
// ─────────────────────────────────────────────────────────────
function IOSStatusBar({
  dark = false,
  time = '9:41'
}) {
  const c = dark ? '#fff' : '#000';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 154,
      alignItems: 'center',
      justifyContent: 'center',
      padding: '21px 24px 19px',
      boxSizing: 'border-box',
      position: 'relative',
      zIndex: 20,
      width: '100%'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      height: 22,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      paddingTop: 1.5
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: '-apple-system, "SF Pro", system-ui',
      fontWeight: 590,
      fontSize: 17,
      lineHeight: '22px',
      color: c
    }
  }, time)), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      height: 22,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 7,
      paddingTop: 1,
      paddingRight: 1
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "19",
    height: "12",
    viewBox: "0 0 19 12"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "0",
    y: "7.5",
    width: "3.2",
    height: "4.5",
    rx: "0.7",
    fill: c
  }), /*#__PURE__*/React.createElement("rect", {
    x: "4.8",
    y: "5",
    width: "3.2",
    height: "7",
    rx: "0.7",
    fill: c
  }), /*#__PURE__*/React.createElement("rect", {
    x: "9.6",
    y: "2.5",
    width: "3.2",
    height: "9.5",
    rx: "0.7",
    fill: c
  }), /*#__PURE__*/React.createElement("rect", {
    x: "14.4",
    y: "0",
    width: "3.2",
    height: "12",
    rx: "0.7",
    fill: c
  })), /*#__PURE__*/React.createElement("svg", {
    width: "17",
    height: "12",
    viewBox: "0 0 17 12"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M8.5 3.2C10.8 3.2 12.9 4.1 14.4 5.6L15.5 4.5C13.7 2.7 11.2 1.5 8.5 1.5C5.8 1.5 3.3 2.7 1.5 4.5L2.6 5.6C4.1 4.1 6.2 3.2 8.5 3.2Z",
    fill: c
  }), /*#__PURE__*/React.createElement("path", {
    d: "M8.5 6.8C9.9 6.8 11.1 7.3 12 8.2L13.1 7.1C11.8 5.9 10.2 5.1 8.5 5.1C6.8 5.1 5.2 5.9 3.9 7.1L5 8.2C5.9 7.3 7.1 6.8 8.5 6.8Z",
    fill: c
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "8.5",
    cy: "10.5",
    r: "1.5",
    fill: c
  })), /*#__PURE__*/React.createElement("svg", {
    width: "27",
    height: "13",
    viewBox: "0 0 27 13"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "0.5",
    y: "0.5",
    width: "23",
    height: "12",
    rx: "3.5",
    stroke: c,
    strokeOpacity: "0.35",
    fill: "none"
  }), /*#__PURE__*/React.createElement("rect", {
    x: "2",
    y: "2",
    width: "20",
    height: "9",
    rx: "2",
    fill: c
  }), /*#__PURE__*/React.createElement("path", {
    d: "M25 4.5V8.5C25.8 8.2 26.5 7.2 26.5 6.5C26.5 5.8 25.8 4.8 25 4.5Z",
    fill: c,
    fillOpacity: "0.4"
  }))));
}

// ─────────────────────────────────────────────────────────────
// Liquid glass pill — blur + tint + shine
// ─────────────────────────────────────────────────────────────
function IOSGlassPill({
  children,
  dark = false,
  style = {}
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: 44,
      minWidth: 44,
      borderRadius: 9999,
      position: 'relative',
      overflow: 'hidden',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      boxShadow: dark ? '0 2px 6px rgba(0,0,0,0.35), 0 6px 16px rgba(0,0,0,0.2)' : '0 1px 3px rgba(0,0,0,0.07), 0 3px 10px rgba(0,0,0,0.06)',
      ...style
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      borderRadius: 9999,
      backdropFilter: 'blur(12px) saturate(180%)',
      WebkitBackdropFilter: 'blur(12px) saturate(180%)',
      background: dark ? 'rgba(120,120,128,0.28)' : 'rgba(255,255,255,0.5)'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      borderRadius: 9999,
      boxShadow: dark ? 'inset 1.5px 1.5px 1px rgba(255,255,255,0.15), inset -1px -1px 1px rgba(255,255,255,0.08)' : 'inset 1.5px 1.5px 1px rgba(255,255,255,0.7), inset -1px -1px 1px rgba(255,255,255,0.4)',
      border: dark ? '0.5px solid rgba(255,255,255,0.15)' : '0.5px solid rgba(0,0,0,0.06)'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      zIndex: 1,
      display: 'flex',
      alignItems: 'center',
      padding: '0 4px'
    }
  }, children));
}

// ─────────────────────────────────────────────────────────────
// Navigation bar — glass pills + large title
// ─────────────────────────────────────────────────────────────
function IOSNavBar({
  title = 'Title',
  dark = false,
  trailingIcon = true
}) {
  const muted = dark ? 'rgba(255,255,255,0.6)' : '#404040';
  const text = dark ? '#fff' : '#000';
  const pillIcon = content => /*#__PURE__*/React.createElement(IOSGlassPill, {
    dark: dark
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 36,
      height: 36,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, content));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 10,
      paddingTop: 62,
      paddingBottom: 10,
      position: 'relative',
      zIndex: 5
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: '0 16px'
    }
  }, pillIcon(/*#__PURE__*/React.createElement("svg", {
    width: "12",
    height: "20",
    viewBox: "0 0 12 20",
    fill: "none",
    style: {
      marginLeft: -1
    }
  }, /*#__PURE__*/React.createElement("path", {
    d: "M10 2L2 10l8 8",
    stroke: muted,
    strokeWidth: "2.5",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }))), trailingIcon && pillIcon(/*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "6",
    viewBox: "0 0 22 6"
  }, /*#__PURE__*/React.createElement("circle", {
    cx: "3",
    cy: "3",
    r: "2.5",
    fill: muted
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "11",
    cy: "3",
    r: "2.5",
    fill: muted
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "19",
    cy: "3",
    r: "2.5",
    fill: muted
  })))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 16px',
      fontFamily: '-apple-system, system-ui',
      fontSize: 34,
      fontWeight: 700,
      lineHeight: '41px',
      color: text,
      letterSpacing: 0.4
    }
  }, title));
}

// ─────────────────────────────────────────────────────────────
// Grouped list (inset card, r:26) + row (52px)
// ─────────────────────────────────────────────────────────────
function IOSListRow({
  title,
  detail,
  icon,
  chevron = true,
  isLast = false,
  dark = false
}) {
  const text = dark ? '#fff' : '#000';
  const sec = dark ? 'rgba(235,235,245,0.6)' : 'rgba(60,60,67,0.6)';
  const ter = dark ? 'rgba(235,235,245,0.3)' : 'rgba(60,60,67,0.3)';
  const sep = dark ? 'rgba(84,84,88,0.65)' : 'rgba(60,60,67,0.12)';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      minHeight: 52,
      padding: '0 16px',
      position: 'relative',
      fontFamily: '-apple-system, system-ui',
      fontSize: 17,
      letterSpacing: -0.43
    }
  }, icon && /*#__PURE__*/React.createElement("div", {
    style: {
      width: 30,
      height: 30,
      borderRadius: 7,
      background: icon,
      marginRight: 12,
      flexShrink: 0
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      color: text
    }
  }, title), detail && /*#__PURE__*/React.createElement("span", {
    style: {
      color: sec,
      marginRight: 6
    }
  }, detail), chevron && /*#__PURE__*/React.createElement("svg", {
    width: "8",
    height: "14",
    viewBox: "0 0 8 14",
    style: {
      flexShrink: 0
    }
  }, /*#__PURE__*/React.createElement("path", {
    d: "M1 1l6 6-6 6",
    stroke: ter,
    strokeWidth: "2",
    fill: "none",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  })), !isLast && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      bottom: 0,
      right: 0,
      left: icon ? 58 : 16,
      height: 0.5,
      background: sep
    }
  }));
}
function IOSList({
  header,
  children,
  dark = false
}) {
  const hc = dark ? 'rgba(235,235,245,0.6)' : 'rgba(60,60,67,0.6)';
  const bg = dark ? '#1C1C1E' : '#fff';
  return /*#__PURE__*/React.createElement("div", null, header && /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: '-apple-system, system-ui',
      fontSize: 13,
      color: hc,
      textTransform: 'uppercase',
      padding: '8px 36px 6px',
      letterSpacing: -0.08
    }
  }, header), /*#__PURE__*/React.createElement("div", {
    style: {
      background: bg,
      borderRadius: 26,
      margin: '0 16px',
      overflow: 'hidden'
    }
  }, children));
}

// ─────────────────────────────────────────────────────────────
// Device frame
// ─────────────────────────────────────────────────────────────
function IOSDevice({
  children,
  width = 402,
  height = 874,
  dark = false,
  title,
  keyboard = false
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      width,
      height,
      borderRadius: 48,
      overflow: 'hidden',
      position: 'relative',
      background: dark ? '#000' : '#F2F2F7',
      boxShadow: '0 40px 80px rgba(0,0,0,0.18), 0 0 0 1px rgba(0,0,0,0.12)',
      fontFamily: '-apple-system, system-ui, sans-serif',
      WebkitFontSmoothing: 'antialiased'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 11,
      left: '50%',
      transform: 'translateX(-50%)',
      width: 126,
      height: 37,
      borderRadius: 24,
      background: '#000',
      zIndex: 50
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 0,
      left: 0,
      right: 0,
      zIndex: 10
    }
  }, /*#__PURE__*/React.createElement(IOSStatusBar, {
    dark: dark
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column'
    }
  }, title !== undefined && /*#__PURE__*/React.createElement(IOSNavBar, {
    title: title,
    dark: dark
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      overflow: 'auto'
    }
  }, children), keyboard && /*#__PURE__*/React.createElement(IOSKeyboard, {
    dark: dark
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      bottom: 0,
      left: 0,
      right: 0,
      zIndex: 60,
      height: 34,
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'flex-end',
      paddingBottom: 8,
      pointerEvents: 'none'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 139,
      height: 5,
      borderRadius: 100,
      background: dark ? 'rgba(255,255,255,0.7)' : 'rgba(0,0,0,0.25)'
    }
  })));
}

// ─────────────────────────────────────────────────────────────
// Keyboard — iOS 26 liquid glass
// ─────────────────────────────────────────────────────────────
function IOSKeyboard({
  dark = false
}) {
  const glyph = dark ? 'rgba(255,255,255,0.7)' : '#595959';
  const sugg = dark ? 'rgba(255,255,255,0.6)' : '#333';
  const keyBg = dark ? 'rgba(255,255,255,0.22)' : 'rgba(255,255,255,0.85)';

  // special-key icons
  const icons = {
    shift: /*#__PURE__*/React.createElement("svg", {
      width: "19",
      height: "17",
      viewBox: "0 0 19 17"
    }, /*#__PURE__*/React.createElement("path", {
      d: "M9.5 1L1 9.5h4.5V16h8V9.5H18L9.5 1z",
      fill: glyph
    })),
    del: /*#__PURE__*/React.createElement("svg", {
      width: "23",
      height: "17",
      viewBox: "0 0 23 17"
    }, /*#__PURE__*/React.createElement("path", {
      d: "M7 1h13a2 2 0 012 2v11a2 2 0 01-2 2H7l-6-7.5L7 1z",
      fill: "none",
      stroke: glyph,
      strokeWidth: "1.6",
      strokeLinejoin: "round"
    }), /*#__PURE__*/React.createElement("path", {
      d: "M10 5l7 7M17 5l-7 7",
      stroke: glyph,
      strokeWidth: "1.6",
      strokeLinecap: "round"
    })),
    ret: /*#__PURE__*/React.createElement("svg", {
      width: "20",
      height: "14",
      viewBox: "0 0 20 14"
    }, /*#__PURE__*/React.createElement("path", {
      d: "M18 1v6H4m0 0l4-4M4 7l4 4",
      fill: "none",
      stroke: "#fff",
      strokeWidth: "1.8",
      strokeLinecap: "round",
      strokeLinejoin: "round"
    }))
  };
  const key = (content, {
    w,
    flex,
    ret,
    fs = 25,
    k
  } = {}) => /*#__PURE__*/React.createElement("div", {
    key: k,
    style: {
      height: 42,
      borderRadius: 8.5,
      flex: flex ? 1 : undefined,
      width: w,
      minWidth: 0,
      background: ret ? '#08f' : keyBg,
      boxShadow: '0 1px 0 rgba(0,0,0,0.075)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: '-apple-system, "SF Compact", system-ui',
      fontSize: fs,
      fontWeight: 458,
      color: ret ? '#fff' : glyph
    }
  }, content);
  const row = (keys, pad = 0) => /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6.5,
      justifyContent: 'center',
      padding: `0 ${pad}px`
    }
  }, keys.map(l => key(l, {
    flex: true,
    k: l
  })));
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      zIndex: 15,
      borderRadius: 27,
      overflow: 'hidden',
      padding: '11px 0 2px',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      boxShadow: dark ? '0 -2px 20px rgba(0,0,0,0.09)' : '0 -1px 6px rgba(0,0,0,0.018), 0 -3px 20px rgba(0,0,0,0.012)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      borderRadius: 27,
      backdropFilter: 'blur(12px) saturate(180%)',
      WebkitBackdropFilter: 'blur(12px) saturate(180%)',
      background: dark ? 'rgba(120,120,128,0.14)' : 'rgba(255,255,255,0.25)'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      borderRadius: 27,
      boxShadow: dark ? 'inset 1.5px 1.5px 1px rgba(255,255,255,0.15)' : 'inset 1.5px 1.5px 1px rgba(255,255,255,0.7), inset -1px -1px 1px rgba(255,255,255,0.4)',
      border: dark ? '0.5px solid rgba(255,255,255,0.15)' : '0.5px solid rgba(0,0,0,0.06)',
      pointerEvents: 'none'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 20,
      alignItems: 'center',
      padding: '8px 22px 13px',
      width: '100%',
      boxSizing: 'border-box',
      position: 'relative'
    }
  }, ['"The"', 'the', 'to'].map((w, i) => /*#__PURE__*/React.createElement(React.Fragment, {
    key: i
  }, i > 0 && /*#__PURE__*/React.createElement("div", {
    style: {
      width: 1,
      height: 25,
      background: '#ccc',
      opacity: 0.3
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      textAlign: 'center',
      fontFamily: '-apple-system, system-ui',
      fontSize: 17,
      color: sugg,
      letterSpacing: -0.43,
      lineHeight: '22px'
    }
  }, w)))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 13,
      padding: '0 6.5px',
      width: '100%',
      boxSizing: 'border-box',
      position: 'relative'
    }
  }, row(['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p']), row(['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'], 20), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 14.25,
      alignItems: 'center'
    }
  }, key(icons.shift, {
    w: 45,
    k: 'shift'
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6.5,
      flex: 1
    }
  }, ['z', 'x', 'c', 'v', 'b', 'n', 'm'].map(l => key(l, {
    flex: true,
    k: l
  }))), key(icons.del, {
    w: 45,
    k: 'del'
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6,
      alignItems: 'center'
    }
  }, key('ABC', {
    w: 92.25,
    fs: 18,
    k: 'abc'
  }), key('', {
    flex: true,
    k: 'space'
  }), key(icons.ret, {
    w: 92.25,
    ret: true,
    k: 'ret'
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 56,
      width: '100%',
      position: 'relative'
    }
  }));
}
Object.assign(window, {
  IOSDevice,
  IOSStatusBar,
  IOSNavBar,
  IOSGlassPill,
  IOSList,
  IOSListRow,
  IOSKeyboard
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/ios-frame.jsx", error: String((e && e.message) || e) }); }

// prototype/screens-1.jsx
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — Screens: Onboarding, Home, MatchDetail, Prediction,
// Tipsters, Chat, Leaderboard, Profile, Store, Missions
// ═══════════════════════════════════════════════════════════════════

// Demo data
const MATCHES = [{
  id: 'm1',
  status: 'live',
  minute: 67,
  league: 'FIFA WC2026 · Group B',
  home: 'MAR',
  away: 'BRA',
  homeFlag: '🇲🇦',
  awayFlag: '🇧🇷',
  homeScore: 2,
  awayScore: 1,
  homeColor: '#D4AF37',
  awayColor: '#18C866',
  predictors: '8.4K'
}, {
  id: 'm2',
  status: 'live',
  minute: 34,
  league: 'UEFA Champions League',
  home: 'RMA',
  away: 'LIV',
  homeFlag: '🇪🇸',
  awayFlag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
  homeScore: 1,
  awayScore: 0,
  homeColor: '#E5E4E2',
  awayColor: '#D93636',
  predictors: '12.1K'
}, {
  id: 'm3',
  status: 'scheduled',
  kickoff: '20:45',
  league: 'Premier League',
  home: 'MCI',
  away: 'ARS',
  homeFlag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
  awayFlag: '🏴󠁧󠁢󠁥󠁮󠁧󠁿',
  homeScore: null,
  awayScore: null,
  homeColor: '#1FD5FF',
  awayColor: '#D93636',
  predictors: '5.2K'
}, {
  id: 'm4',
  status: 'ft',
  league: 'La Liga',
  home: 'BAR',
  away: 'ATM',
  homeFlag: '🇪🇸',
  awayFlag: '🇪🇸',
  homeScore: 3,
  awayScore: 2,
  homeColor: '#A46EF0',
  awayColor: '#D93636',
  predictors: '3.8K'
}, {
  id: 'm5',
  status: 'scheduled',
  kickoff: '22:00',
  league: 'Serie A',
  home: 'INT',
  away: 'JUV',
  homeFlag: '🇮🇹',
  awayFlag: '🇮🇹',
  homeScore: null,
  awayScore: null,
  homeColor: '#1FD5FF',
  awayColor: '#E5E4E2',
  predictors: '2.9K'
}];
const TIPSTERS = [{
  id: 't1',
  name: 'Yassine K.',
  handle: 'yassinek',
  avatar: 'YK',
  winRate: 73,
  roi: 24,
  followers: '12.4K',
  verified: true,
  division: 'elite',
  rarity: 'elite'
}, {
  id: 't2',
  name: 'FootGod',
  handle: 'footgod',
  avatar: 'FG',
  winRate: 68,
  roi: 31,
  followers: '48K',
  verified: true,
  division: 'legend',
  rarity: 'legend'
}, {
  id: 't3',
  name: 'Rachid A.',
  handle: 'rachida',
  avatar: 'RA',
  winRate: 61,
  roi: 12,
  followers: '4.1K',
  verified: true,
  division: 'captain',
  rarity: 'rookie'
}, {
  id: 't4',
  name: 'ValueHunter',
  handle: 'vhunter',
  avatar: 'VH',
  winRate: 71,
  roi: 28,
  followers: '22K',
  verified: true,
  division: 'icon',
  rarity: 'icon'
}];
const CHAT = [{
  id: 1,
  name: 'Amine',
  club: 'MAR',
  clubColor: '#D4AF37',
  division: 'elite',
  text: 'Hakimi press insane. BRA can\'t settle.'
}, {
  id: 2,
  name: 'Lucas',
  club: 'BRA',
  clubColor: '#18C866',
  division: 'captain',
  text: 'Neymar back on the ball soon, watch.'
}, {
  id: 2.5,
  isOwn: true,
  text: 'MAR 2-1 FT. Locked.'
}, {
  id: 3,
  name: 'Khalid',
  club: 'MAR',
  clubColor: '#D4AF37',
  division: 'ultra',
  text: '+240 coins if this holds 🔥'
}, {
  id: 4,
  name: 'Gabriel',
  club: 'BRA',
  clubColor: '#18C866',
  division: 'starter',
  text: 'Ref is soft on Morocco tackles...'
}];

// ═══ SPLASH ═══
function ScreenSplash({
  t,
  onDone
}) {
  React.useEffect(() => {
    const x = setTimeout(() => onDone?.(), 1100);
    return () => clearTimeout(x);
  }, []);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      background: 'radial-gradient(ellipse at center top, #0D1924 0%, #050E12 70%)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-hex-bg",
    style: {
      position: 'absolute',
      inset: 0,
      opacity: 0.6
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      width: 420,
      height: 420,
      borderRadius: '50%',
      background: 'radial-gradient(circle, rgba(20,231,184,0.12) 0%, transparent 60%)',
      filter: 'blur(20px)'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 14,
      animation: 'rv-float-up 1.2s var(--ease-spring) reverse forwards',
      transform: 'translateY(0)',
      opacity: 1
    }
  }, /*#__PURE__*/React.createElement(RivalaLogo, {
    size: 68,
    wordmark: false
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-display",
    style: {
      fontSize: 42,
      letterSpacing: '-0.04em',
      color: 'var(--rv-fg)'
    }
  }, "RIVALA"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11,
      fontWeight: 600,
      letterSpacing: '0.28em',
      color: 'var(--rv-primary)',
      textTransform: 'uppercase'
    }
  }, t.tagline)));
}

// ═══ ONBOARDING ═══
function ScreenOnboarding({
  t,
  onDone
}) {
  const [step, setStep] = React.useState(0);
  const [agreed, setAgreed] = React.useState(false);
  const steps = [{
    k: 'ob1',
    emoji: '⚡',
    color: '#D93636'
  }, {
    k: 'ob2',
    emoji: '🏆',
    color: 'var(--rv-primary)'
  }, {
    k: 'ob3',
    emoji: '🌍',
    color: 'var(--rv-accent)'
  }];
  const current = steps[step];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'radial-gradient(ellipse at top, #0D1924 0%, #050E12 50%)',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-hex-bg",
    style: {
      position: 'absolute',
      inset: 0,
      opacity: 0.5
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center',
      padding: '52px 18px 0',
      zIndex: 2
    }
  }, /*#__PURE__*/React.createElement(RivalaLogo, {
    size: 20
  }), /*#__PURE__*/React.createElement("button", {
    onClick: onDone,
    style: {
      background: 'transparent',
      border: 'none',
      color: 'var(--rv-fg-mute)',
      fontSize: 13,
      fontWeight: 600,
      cursor: 'pointer'
    }
  }, t.skip)), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      position: 'relative',
      zIndex: 2
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 160,
      height: 160,
      borderRadius: '50%',
      background: `radial-gradient(circle at 40% 40%, ${current.color}44, transparent 70%)`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 80,
      boxShadow: `0 0 60px ${current.color}40`
    }
  }, current.emoji)), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 24px 0',
      zIndex: 2
    }
  }, /*#__PURE__*/React.createElement("h1", {
    className: "rv-display",
    style: {
      fontSize: 28,
      letterSpacing: '-0.03em',
      whiteSpace: 'pre-line',
      color: 'var(--rv-fg)',
      margin: 0,
      lineHeight: 1.1
    }
  }, t[current.k + '_title']), /*#__PURE__*/React.createElement("p", {
    style: {
      marginTop: 12,
      fontSize: 14,
      color: 'var(--rv-fg-mute)',
      lineHeight: 1.5,
      maxWidth: 340
    }
  }, t[current.k + '_body'])), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '20px 20px 30px',
      display: 'flex',
      flexDirection: 'column',
      gap: 14,
      zIndex: 2
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6
    }
  }, steps.map((_, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      flex: i === step ? 3 : 1,
      height: 4,
      borderRadius: 2,
      background: i === step ? 'var(--rv-primary)' : i < step ? 'var(--rv-primary)' : 'rgba(255,255,255,0.08)',
      transition: 'flex 320ms var(--ease-out)'
    }
  }))), step === 2 && /*#__PURE__*/React.createElement("label", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10,
      fontSize: 12,
      color: 'var(--rv-fg-mute)',
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement("span", {
    onClick: () => setAgreed(!agreed),
    style: {
      width: 20,
      height: 20,
      borderRadius: 6,
      border: agreed ? 'none' : '1.5px solid var(--rv-border-2)',
      background: agreed ? 'var(--rv-primary)' : 'transparent',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      flexShrink: 0
    }
  }, agreed && /*#__PURE__*/React.createElement("svg", {
    width: "12",
    height: "12",
    viewBox: "0 0 12 12"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M2 6l3 3 5-6",
    stroke: "#050E12",
    strokeWidth: "2.2",
    fill: "none",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }))), t.age_gate), /*#__PURE__*/React.createElement(BtnPrimary, {
    full: true,
    size: "lg",
    disabled: step === 2 && !agreed,
    onClick: () => step < 2 ? setStep(step + 1) : onDone?.()
  }, step < 2 ? t.continue : t.get_started, " \u2192")));
}

// ═══ HOME ═══
function ScreenHome({
  t,
  coins,
  streak,
  onMatchTap,
  onCoinTap,
  onStreakTap,
  showCountryWar = true
}) {
  const live = MATCHES.filter(m => m.status === 'live');
  const upcoming = MATCHES.filter(m => m.status === 'scheduled');
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement(RivalaAppBar, {
    coins: coins,
    streak: streak,
    onCoinTap: onCoinTap,
    onStreakTap: onStreakTap,
    t: t
  }), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      paddingBottom: 110
    }
  }, showCountryWar && /*#__PURE__*/React.createElement("div", {
    style: {
      marginTop: 10
    }
  }, /*#__PURE__*/React.createElement(CountryWarBar, {
    t: t
  })), /*#__PURE__*/React.createElement(SectionHeader, {
    title: t.live_now,
    trailing: /*#__PURE__*/React.createElement("div", {
      style: {
        display: 'flex',
        alignItems: 'center',
        gap: 5
      }
    }, /*#__PURE__*/React.createElement(LiveDot, {
      size: 7
    }), /*#__PURE__*/React.createElement("span", {
      className: "rv-mono",
      style: {
        fontSize: 11,
        fontWeight: 700,
        color: '#D93636'
      }
    }, live.length))
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 10,
      padding: '0 14px'
    }
  }, live.map(m => /*#__PURE__*/React.createElement(MatchCard, {
    key: m.id,
    match: m,
    onTap: () => onMatchTap?.(m),
    t: t
  }))), /*#__PURE__*/React.createElement(SectionHeader, {
    title: t.today
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 10,
      padding: '0 14px'
    }
  }, upcoming.map(m => /*#__PURE__*/React.createElement(MatchCard, {
    key: m.id,
    match: m,
    onTap: () => onMatchTap?.(m),
    t: t
  }))), /*#__PURE__*/React.createElement(SectionHeader, {
    title: t.missions
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 14px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 16,
      padding: '13px 14px',
      display: 'flex',
      alignItems: 'center',
      gap: 12
    }
  }, /*#__PURE__*/React.createElement(ProgressRing, {
    value: 0.4,
    size: 44,
    stroke: 4,
    color: "var(--rv-primary)"
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 800
    }
  }, "2/5")), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 700,
      color: 'var(--rv-fg)'
    }
  }, t.daily), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)'
    }
  }, "Lock 3 more picks today")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 14
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 13,
      fontWeight: 800,
      color: 'var(--rv-primary)'
    }
  }, "+250")))), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 20
    }
  })));
}

// ═══ MATCH DETAIL ═══
function ScreenMatchDetail({
  t,
  match,
  onBack,
  onPredict,
  onChat,
  onGoal
}) {
  const [tab, setTab] = React.useState('overview');
  const tabs = [{
    id: 'overview',
    label: t.tab_overview
  }, {
    id: 'stats',
    label: t.tab_stats
  }, {
    id: 'lineups',
    label: t.tab_lineups
  }, {
    id: 'chat',
    label: t.tab_chat_t
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-hex-bg",
    style: {
      paddingTop: 52,
      paddingBottom: 14,
      background: 'linear-gradient(180deg, rgba(20,231,184,0.08) 0%, rgba(13,25,36,1) 100%)',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      padding: '0 14px 8px'
    }
  }, /*#__PURE__*/React.createElement("button", {
    onClick: onBack,
    className: "rv-glass-identity",
    style: {
      width: 34,
      height: 34,
      borderRadius: 17,
      border: 'none',
      color: 'var(--rv-fg)',
      cursor: 'pointer',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    width: "14",
    height: "14",
    viewBox: "0 0 14 14",
    fill: "none",
    stroke: "currentColor",
    strokeWidth: "2",
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M9 1L3 7l6 6"
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)',
      fontWeight: 600
    }
  }, match.league), match.status === 'live' && /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      gap: 5,
      marginTop: 2
    }
  }, /*#__PURE__*/React.createElement(LiveDot, {
    size: 7
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 12,
      fontWeight: 800,
      color: '#D93636'
    }
  }, match.minute, "'"))), /*#__PURE__*/React.createElement("button", {
    onClick: onGoal,
    className: "rv-glass-identity",
    style: {
      width: 34,
      height: 34,
      borderRadius: 17,
      border: 'none',
      color: 'var(--rv-fg)',
      cursor: 'pointer',
      fontSize: 14
    }
  }, "\u26A1")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 18,
      padding: '6px 14px 4px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 6,
      flex: 1
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: match.home,
    color: match.homeColor,
    size: 54
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 700
    }
  }, match.home)), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-mono",
    style: {
      fontSize: 48,
      fontWeight: 800,
      letterSpacing: '-0.04em',
      lineHeight: 1,
      color: 'var(--rv-fg)'
    }
  }, match.homeScore ?? 0, /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)',
      margin: '0 4px'
    }
  }, ":"), match.awayScore ?? 0), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      marginTop: 4,
      letterSpacing: '0.1em'
    }
  }, match.status === 'live' ? `xG 1.8 — 1.2` : match.kickoff)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 6,
      flex: 1
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: match.away,
    color: match.awayColor,
    size: 54
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 700
    }
  }, match.away))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '12px 18px 0'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      marginBottom: 4,
      letterSpacing: '0.05em'
    }
  }, /*#__PURE__*/React.createElement("span", null, t.momentum), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono"
  }, "62% \xB7 38%")), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 5,
      borderRadius: 3,
      overflow: 'hidden',
      display: 'flex'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 62,
      background: match.homeColor,
      boxShadow: `0 0 8px ${match.homeColor}88`
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 38,
      background: match.awayColor,
      opacity: 0.6
    }
  })))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      display: 'flex',
      padding: '8px 14px',
      gap: 6,
      borderBottom: '0.5px solid var(--rv-border)'
    }
  }, tabs.map(tt => /*#__PURE__*/React.createElement("button", {
    key: tt.id,
    onClick: () => setTab(tt.id),
    style: {
      flex: 1,
      padding: '8px 0',
      border: 'none',
      background: tab === tt.id ? 'rgba(20,231,184,0.1)' : 'transparent',
      color: tab === tt.id ? 'var(--rv-primary)' : 'var(--rv-fg-mute)',
      fontSize: 12,
      fontWeight: 700,
      borderRadius: 10,
      cursor: 'pointer',
      letterSpacing: '-0.01em'
    }
  }, tt.label))), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      padding: '12px 14px 100px'
    }
  }, tab === 'overview' && /*#__PURE__*/React.createElement(MatchOverview, {
    t: t,
    match: match
  }), tab === 'stats' && /*#__PURE__*/React.createElement(MatchStats, {
    t: t,
    match: match
  }), tab === 'lineups' && /*#__PURE__*/React.createElement(MatchLineups, {
    t: t,
    match: match
  }), tab === 'chat' && /*#__PURE__*/React.createElement(MatchChatEmbed, {
    t: t
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      bottom: 0,
      left: 0,
      right: 0,
      padding: '10px 14px 22px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      borderRadius: 20,
      padding: 8
    }
  }, /*#__PURE__*/React.createElement(BtnPrimary, {
    full: true,
    size: "lg",
    onClick: onPredict,
    icon: /*#__PURE__*/React.createElement(CoinIcon, {
      size: 18
    })
  }, t.predict_this))));
}
function MatchOverview({
  t,
  match
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 14,
      padding: '12px 14px',
      background: 'linear-gradient(135deg, rgba(164,110,240,0.14), rgba(31,213,255,0.06))',
      border: '0.5px solid rgba(164,110,240,0.3)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6,
      marginBottom: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14
    }
  }, "\uD83E\uDDE0"), /*#__PURE__*/React.createElement("span", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-purple, #A46EF0)'
    }
  }, t.ai_analyst)), /*#__PURE__*/React.createElement("p", {
    style: {
      fontSize: 13,
      color: 'var(--rv-fg)',
      lineHeight: 1.45,
      margin: 0
    }
  }, t.ai_tip)), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: '12px 14px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 8
    }
  }, "KEY EVENTS"), [{
    min: "12'",
    icon: '⚽',
    text: 'Hakimi · 1-0 MAR',
    color: match.homeColor
  }, {
    min: "34'",
    icon: '🟨',
    text: 'Vinícius · yellow',
    color: match.awayColor
  }, {
    min: "58'",
    icon: '⚽',
    text: 'Ziyech · 2-0 MAR',
    color: match.homeColor
  }, {
    min: "61'",
    icon: '⚽',
    text: 'Neymar · 2-1 BRA',
    color: match.awayColor
  }].map((e, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10,
      padding: '6px 0'
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)',
      minWidth: 28
    }
  }, e.min), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 13
    }
  }, e.icon), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: 'var(--rv-fg)',
      flex: 1
    }
  }, e.text), /*#__PURE__*/React.createElement("span", {
    style: {
      width: 3,
      height: 14,
      background: e.color,
      borderRadius: 2
    }
  })))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: '10px 14px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      textAlign: 'center'
    }
  }, t.virtual_disclaimer)));
}
function StatRow({
  label,
  home,
  away,
  hMax = 100,
  aMax = 100
}) {
  const hPct = home / hMax * 100;
  const aPct = away / aMax * 100;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '8px 0'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginBottom: 4,
      fontSize: 11
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      color: 'var(--rv-primary)',
      fontWeight: 800
    }
  }, home), /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)',
      letterSpacing: '0.04em'
    }
  }, label), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      color: 'var(--rv-accent)',
      fontWeight: 800
    }
  }, away)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 3,
      height: 5,
      borderRadius: 3,
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      justifyContent: 'flex-end'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: `${hPct}%`,
      background: 'linear-gradient(90deg, transparent, var(--rv-primary))',
      borderRadius: 3
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 1,
      background: 'rgba(255,255,255,0.1)'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: `${aPct}%`,
      background: 'linear-gradient(90deg, var(--rv-accent), transparent)',
      borderRadius: 3
    }
  }))));
}
function MatchStats({
  t
}) {
  return /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: '10px 14px'
    }
  }, /*#__PURE__*/React.createElement(StatRow, {
    label: t.possession,
    home: 62,
    away: 38
  }), /*#__PURE__*/React.createElement(StatRow, {
    label: t.xg,
    home: 1.8,
    away: 1.2,
    hMax: 3,
    aMax: 3
  }), /*#__PURE__*/React.createElement(StatRow, {
    label: "SHOTS",
    home: 14,
    away: 7,
    hMax: 20,
    aMax: 20
  }), /*#__PURE__*/React.createElement(StatRow, {
    label: "ON TARGET",
    home: 6,
    away: 3,
    hMax: 10,
    aMax: 10
  }), /*#__PURE__*/React.createElement(StatRow, {
    label: "CORNERS",
    home: 7,
    away: 4,
    hMax: 12,
    aMax: 12
  }), /*#__PURE__*/React.createElement(StatRow, {
    label: "PASSES",
    home: 412,
    away: 298,
    hMax: 500,
    aMax: 500
  }));
}
function MatchLineups({
  match
}) {
  return /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle rv-hex-bg",
    style: {
      borderRadius: 14,
      padding: '18px 14px',
      minHeight: 380,
      position: 'relative',
      background: 'radial-gradient(ellipse at center, rgba(20,231,184,0.04), var(--rv-bg-2))'
    }
  }, /*#__PURE__*/React.createElement("svg", {
    viewBox: "0 0 100 160",
    style: {
      width: '100%',
      height: 380
    }
  }, /*#__PURE__*/React.createElement("rect", {
    x: "2",
    y: "2",
    width: "96",
    height: "156",
    fill: "none",
    stroke: "rgba(255,255,255,0.1)",
    strokeWidth: "0.5"
  }), /*#__PURE__*/React.createElement("line", {
    x1: "2",
    y1: "80",
    x2: "98",
    y2: "80",
    stroke: "rgba(255,255,255,0.1)",
    strokeWidth: "0.5"
  }), /*#__PURE__*/React.createElement("circle", {
    cx: "50",
    cy: "80",
    r: "10",
    fill: "none",
    stroke: "rgba(255,255,255,0.1)",
    strokeWidth: "0.5"
  }), [[50, 150], [25, 130], [42, 125], [58, 125], [75, 130], [35, 105], [50, 105], [65, 105], [30, 90], [50, 88], [70, 90]].map(([x, y], i) => /*#__PURE__*/React.createElement("g", {
    key: 'h' + i
  }, /*#__PURE__*/React.createElement("circle", {
    cx: x,
    cy: y,
    r: "3.6",
    fill: match.homeColor,
    stroke: "#050E12",
    strokeWidth: "0.4"
  }), /*#__PURE__*/React.createElement("text", {
    x: x,
    y: y + 1.3,
    fontSize: "2.8",
    textAnchor: "middle",
    fill: "#050E12",
    fontWeight: "800"
  }, i + 1))), [[50, 10], [25, 30], [42, 35], [58, 35], [75, 30], [35, 55], [50, 55], [65, 55], [30, 70], [50, 72], [70, 70]].map(([x, y], i) => /*#__PURE__*/React.createElement("g", {
    key: 'a' + i
  }, /*#__PURE__*/React.createElement("circle", {
    cx: x,
    cy: y,
    r: "3.6",
    fill: match.awayColor,
    stroke: "#050E12",
    strokeWidth: "0.4"
  }), /*#__PURE__*/React.createElement("text", {
    x: x,
    y: y + 1.3,
    fontSize: "2.8",
    textAnchor: "middle",
    fill: "#050E12",
    fontWeight: "800"
  }, i + 1)))));
}
function MatchChatEmbed({
  t
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 4
    }
  }, CHAT.map(m => /*#__PURE__*/React.createElement(ChatBubble, {
    key: m.id,
    msg: m,
    isOwn: m.isOwn
  })));
}
Object.assign(window, {
  ScreenSplash,
  ScreenOnboarding,
  ScreenHome,
  ScreenMatchDetail,
  MATCHES,
  TIPSTERS,
  CHAT
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/screens-1.jsx", error: String((e && e.message) || e) }); }

// prototype/screens-2.jsx
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — Screens 2: Prediction · Tipsters · Chat · Leaderboard
//                     Profile · Store · Missions · Overlays
// ═══════════════════════════════════════════════════════════════════

// ═══ PREDICTION SHEET ═══
function ScreenPrediction({
  t,
  match,
  onClose,
  onLock,
  onReward
}) {
  const [choice, setChoice] = React.useState(null); // 'home' | 'draw' | 'away'
  const [stake, setStake] = React.useState(250);
  const [locked, setLocked] = React.useState(false);

  // Mock odds
  const odds = {
    home: 2.45,
    draw: 3.20,
    away: 2.80
  };
  const potential = choice ? Math.round(stake * odds[choice]) : 0;
  function handleLock() {
    setLocked(true);
    setTimeout(() => {
      onLock?.({
        choice,
        stake,
        potential
      });
      onReward?.({
        type: 'lock',
        amount: 25,
        label: '+25 XP · PICK LOCKED'
      });
    }, 900);
  }
  const choices = [{
    id: 'home',
    label: match.home,
    color: match.homeColor,
    odd: odds.home
  }, {
    id: 'draw',
    label: t.draw,
    color: 'var(--rv-fg-mute)',
    odd: odds.draw
  }, {
    id: 'away',
    label: match.away,
    color: match.awayColor,
    odd: odds.away
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      zIndex: 100,
      background: 'rgba(5, 14, 18, 0.7)',
      backdropFilter: 'blur(18px) saturate(1.3)',
      WebkitBackdropFilter: 'blur(18px) saturate(1.3)',
      display: 'flex',
      flexDirection: 'column',
      justifyContent: 'flex-end',
      animation: 'rv-fade-in 240ms var(--ease-out)'
    },
    onClick: onClose
  }, /*#__PURE__*/React.createElement("div", {
    onClick: e => e.stopPropagation(),
    className: "rv-glass-identity",
    style: {
      borderRadius: '28px 28px 0 0',
      padding: '8px 18px 28px',
      background: 'linear-gradient(180deg, rgba(13,25,36,0.98), rgba(10,19,28,1))',
      borderTop: '0.5px solid rgba(255,255,255,0.08)',
      animation: 'rv-slide-up 360ms var(--ease-spring)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'center',
      padding: '6px 0 12px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 44,
      height: 4,
      borderRadius: 2,
      background: 'rgba(255,255,255,0.15)'
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      marginBottom: 14
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-primary)'
    }
  }, t.predict_this), /*#__PURE__*/React.createElement("div", {
    className: "rv-display",
    style: {
      fontSize: 20,
      letterSpacing: '-0.02em'
    }
  }, match.home, " ", /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)'
    }
  }, "vs"), " ", match.away)), /*#__PURE__*/React.createElement("button", {
    onClick: onClose,
    style: {
      width: 30,
      height: 30,
      borderRadius: 15,
      border: 'none',
      background: 'rgba(255,255,255,0.06)',
      color: 'var(--rv-fg-mute)',
      cursor: 'pointer'
    }
  }, "\u2715")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(3, 1fr)',
      gap: 10,
      marginBottom: 16
    }
  }, choices.map(c => {
    const active = choice === c.id;
    return /*#__PURE__*/React.createElement("button", {
      key: c.id,
      onClick: () => setChoice(c.id),
      style: {
        padding: '14px 6px',
        borderRadius: 16,
        background: active ? `linear-gradient(135deg, ${c.color}33, ${c.color}18)` : 'rgba(255,255,255,0.03)',
        border: active ? `1.5px solid ${c.color}` : '0.5px solid var(--rv-border)',
        color: 'var(--rv-fg)',
        cursor: 'pointer',
        boxShadow: active ? `0 0 28px ${c.color}55` : 'none',
        transform: active ? 'scale(1.02)' : 'scale(1)',
        transition: 'all 240ms var(--ease-spring)'
      }
    }, /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 13,
        fontWeight: 700,
        marginBottom: 4
      }
    }, c.label), /*#__PURE__*/React.createElement("div", {
      className: "rv-mono",
      style: {
        fontSize: 20,
        fontWeight: 800,
        color: active ? c.color : 'var(--rv-fg)'
      }
    }, "\xD7", c.odd.toFixed(2)));
  })), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 16,
      padding: '14px',
      marginBottom: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center',
      marginBottom: 10
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-label",
    style: {
      fontSize: 9
    }
  }, t.stake_label), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 14
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 16,
      fontWeight: 800,
      color: 'var(--rv-primary)'
    }
  }, stake.toLocaleString()))), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 4,
      borderRadius: 2,
      background: 'rgba(255,255,255,0.06)',
      position: 'relative',
      marginBottom: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      left: 0,
      top: 0,
      height: '100%',
      width: `${stake / 2000 * 100}%`,
      background: 'linear-gradient(90deg, var(--rv-primary), var(--rv-accent))',
      borderRadius: 2,
      boxShadow: '0 0 8px rgba(20,231,184,0.4)'
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 6
    }
  }, [100, 250, 500, 1000, 2000].map(v => /*#__PURE__*/React.createElement("button", {
    key: v,
    onClick: () => setStake(v),
    style: {
      flex: 1,
      padding: '7px 0',
      borderRadius: 8,
      background: stake === v ? 'rgba(20,231,184,0.15)' : 'rgba(255,255,255,0.04)',
      border: stake === v ? '1px solid var(--rv-primary)' : '0.5px solid var(--rv-border)',
      color: stake === v ? 'var(--rv-primary)' : 'var(--rv-fg-mute)',
      fontSize: 10,
      fontWeight: 700,
      cursor: 'pointer'
    },
    className: "rv-mono"
  }, v >= 1000 ? `${v / 1000}K` : v)))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'baseline',
      padding: '0 6px 16px'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      color: 'var(--rv-fg-mute)'
    }
  }, t.to_win), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 16
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 24,
      fontWeight: 800,
      color: choice ? '#14E7B8' : 'var(--rv-fg-mute)',
      textShadow: choice ? '0 0 12px rgba(20,231,184,0.5)' : 'none',
      transition: 'all 240ms'
    }
  }, potential.toLocaleString()))), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative'
    }
  }, locked && /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      border: '2px solid var(--rv-primary)',
      borderRadius: 14,
      animation: 'rv-ping 800ms var(--ease-out) forwards',
      pointerEvents: 'none'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      border: '2px solid var(--rv-primary)',
      borderRadius: 14,
      animation: 'rv-ping 800ms 120ms var(--ease-out) forwards',
      pointerEvents: 'none'
    }
  })), /*#__PURE__*/React.createElement(BtnPrimary, {
    full: true,
    size: "lg",
    disabled: !choice || locked,
    onClick: handleLock,
    icon: locked ? /*#__PURE__*/React.createElement("span", {
      style: {
        fontSize: 16
      }
    }, "\uD83D\uDD12") : null
  }, locked ? t.locked.toUpperCase() + ' ✓' : t.lock_pick)), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center',
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      marginTop: 10
    }
  }, t.virtual_disclaimer)));
}

// ═══ TIPSTERS MARKETPLACE ═══
function ScreenTipsters({
  t,
  coins,
  onBack,
  onSelect
}) {
  const [filter, setFilter] = React.useState('all');
  const filters = [{
    id: 'all',
    label: t.all
  }, {
    id: 'elite',
    label: t.tier_elite
  }, {
    id: 'legend',
    label: t.tier_legend
  }, {
    id: 'icon',
    label: t.tier_icon
  }];
  const filtered = filter === 'all' ? TIPSTERS : TIPSTERS.filter(x => x.rarity === filter);
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      paddingTop: 52,
      paddingBottom: 12,
      paddingInline: 16,
      background: 'linear-gradient(180deg, rgba(164,110,240,0.1) 0%, transparent 100%)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-accent)'
    }
  }, "MARKETPLACE"), /*#__PURE__*/React.createElement("h1", {
    className: "rv-display",
    style: {
      fontSize: 26,
      letterSpacing: '-0.03em',
      margin: 0
    }
  }, t.tipsters)), /*#__PURE__*/React.createElement(CoinChip, {
    coins: coins
  })), /*#__PURE__*/React.createElement("p", {
    style: {
      fontSize: 12,
      color: 'var(--rv-fg-mute)',
      marginTop: 4
    }
  }, t.tipsters_sub)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 8,
      padding: '0 16px 10px',
      overflowX: 'auto',
      scrollbarWidth: 'none'
    }
  }, filters.map(f => /*#__PURE__*/React.createElement("button", {
    key: f.id,
    onClick: () => setFilter(f.id),
    style: {
      padding: '7px 14px',
      borderRadius: 16,
      flexShrink: 0,
      background: filter === f.id ? 'var(--rv-primary)' : 'rgba(255,255,255,0.04)',
      border: filter === f.id ? 'none' : '0.5px solid var(--rv-border)',
      color: filter === f.id ? '#050E12' : 'var(--rv-fg-mute)',
      fontSize: 11,
      fontWeight: 700,
      cursor: 'pointer',
      letterSpacing: '0.02em',
      textTransform: 'uppercase'
    }
  }, f.label))), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      paddingBottom: 110
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: '1fr 1fr',
      gap: 10,
      padding: '4px 14px'
    }
  }, filtered.map(tip => /*#__PURE__*/React.createElement(TipsterCard, {
    key: tip.id,
    tipster: tip,
    onTap: () => onSelect?.(tip),
    t: t
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '14px 14px 0'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 16,
      padding: '14px',
      display: 'flex',
      alignItems: 'center',
      gap: 12,
      background: 'linear-gradient(135deg, rgba(212,175,55,0.12), rgba(212,175,55,0.02))',
      border: '0.5px solid rgba(212,175,55,0.3)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 26
    }
  }, "\uD83D\uDC51"), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 800,
      color: 'var(--rv-gold, #D4AF37)'
    }
  }, t.become_tipster), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)'
    }
  }, "70%+ WR \xB7 50+ picks \xB7 verified")), /*#__PURE__*/React.createElement("button", {
    style: {
      padding: '8px 14px',
      borderRadius: 12,
      border: '1px solid var(--rv-gold, #D4AF37)',
      background: 'transparent',
      color: 'var(--rv-gold, #D4AF37)',
      fontSize: 11,
      fontWeight: 800,
      cursor: 'pointer'
    }
  }, "APPLY")))));
}

// ═══ CHAT ROOM ═══
function ScreenChat({
  t,
  onBack
}) {
  const [msgs, setMsgs] = React.useState(CHAT);
  const [input, setInput] = React.useState('');
  const scrollRef = React.useRef(null);
  React.useEffect(() => {
    if (scrollRef.current) scrollRef.current.scrollTop = scrollRef.current.scrollHeight;
  }, [msgs]);
  function send() {
    if (!input.trim()) return;
    setMsgs([...msgs, {
      id: Date.now(),
      isOwn: true,
      text: input
    }]);
    setInput('');
  }
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      paddingTop: 52,
      paddingBottom: 10,
      paddingInline: 14,
      borderBottom: '0.5px solid var(--rv-border)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("button", {
    onClick: onBack,
    style: {
      width: 32,
      height: 32,
      border: 'none',
      background: 'transparent',
      color: 'var(--rv-fg)',
      cursor: 'pointer',
      fontSize: 18
    }
  }, "\u2039"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10,
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex'
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: "MAR",
    color: "#D4AF37",
    size: 28
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      marginLeft: -8
    }
  }, /*#__PURE__*/React.createElement(ClubCrest, {
    name: "BRA",
    color: "#18C866",
    size: 28
  }))), /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 14,
      fontWeight: 800
    }
  }, "MAR vs BRA"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement(LiveDot, {
    size: 6
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      fontWeight: 600
    }
  }, "2.1K ", t.chat_active)))), /*#__PURE__*/React.createElement("button", {
    style: {
      width: 32,
      height: 32,
      borderRadius: 16,
      border: 'none',
      background: 'rgba(255,255,255,0.04)',
      color: 'var(--rv-fg-mute)',
      cursor: 'pointer',
      fontSize: 14
    }
  }, "\u22EF"))), /*#__PURE__*/React.createElement("div", {
    ref: scrollRef,
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      padding: '12px 14px 10px',
      display: 'flex',
      flexDirection: 'column',
      gap: 2
    }
  }, msgs.map(m => /*#__PURE__*/React.createElement(ChatBubble, {
    key: m.id,
    msg: m,
    isOwn: m.isOwn
  }))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      padding: '10px 14px 22px',
      borderTop: '0.5px solid var(--rv-border)',
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("button", {
    style: {
      width: 34,
      height: 34,
      borderRadius: 17,
      border: 'none',
      background: 'rgba(255,255,255,0.04)',
      color: 'var(--rv-fg-mute)',
      cursor: 'pointer',
      fontSize: 16
    }
  }, "\uFF0B"), /*#__PURE__*/React.createElement("input", {
    value: input,
    onChange: e => setInput(e.target.value),
    onKeyDown: e => {
      if (e.key === 'Enter') send();
    },
    placeholder: t.chat_placeholder,
    style: {
      flex: 1,
      padding: '10px 14px',
      borderRadius: 17,
      border: '0.5px solid var(--rv-border)',
      background: 'rgba(255,255,255,0.04)',
      color: 'var(--rv-fg)',
      fontSize: 13,
      fontFamily: 'inherit',
      outline: 'none'
    }
  }), /*#__PURE__*/React.createElement("button", {
    onClick: send,
    style: {
      width: 34,
      height: 34,
      borderRadius: 17,
      border: 'none',
      background: input.trim() ? 'var(--rv-primary)' : 'rgba(255,255,255,0.04)',
      color: input.trim() ? '#050E12' : 'var(--rv-fg-mute)',
      cursor: 'pointer',
      fontSize: 14,
      fontWeight: 800
    }
  }, "\u27A4")));
}

// ═══ LEADERBOARD ═══
function ScreenLeaderboard({
  t,
  onBack,
  onProfileTap
}) {
  const [tab, setTab] = React.useState('global');
  const podium = [{
    rank: 2,
    name: 'FootGod',
    avatar: 'FG',
    coins: '184K',
    division: 'legend',
    color: '#D4AF37'
  }, {
    rank: 1,
    name: 'Yassine K.',
    avatar: 'YK',
    coins: '248K',
    division: 'icon',
    color: '#A46EF0'
  }, {
    rank: 3,
    name: 'Rachid A.',
    avatar: 'RA',
    coins: '156K',
    division: 'elite',
    color: '#E5E4E2'
  }];
  const rest = [{
    rank: 4,
    name: 'ValueHunter',
    coins: '142K',
    division: 'elite',
    delta: +2
  }, {
    rank: 5,
    name: 'Amine',
    coins: '128K',
    division: 'captain',
    delta: -1
  }, {
    rank: 6,
    name: 'Lucas',
    coins: '118K',
    division: 'captain',
    delta: +4
  }, {
    rank: 7,
    name: 'Khalid',
    coins: '98K',
    division: 'ultra',
    delta: 0
  }, {
    rank: 8,
    name: 'Gabriel',
    coins: '86K',
    division: 'ultra',
    delta: -3
  }, {
    rank: 9,
    name: 'You',
    coins: '24K',
    division: 'starter',
    delta: +12,
    isMe: true
  }];
  const tabs = [{
    id: 'global',
    label: t.global
  }, {
    id: 'country',
    label: t.country
  }, {
    id: 'friends',
    label: t.friends
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      paddingTop: 52,
      paddingBottom: 8,
      paddingInline: 16,
      background: 'linear-gradient(180deg, rgba(212,175,55,0.08) 0%, transparent 100%)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-gold, #D4AF37)'
    }
  }, t.rank_label_top), /*#__PURE__*/React.createElement("h1", {
    className: "rv-display",
    style: {
      fontSize: 26,
      letterSpacing: '-0.03em',
      margin: 0
    }
  }, t.leaderboard)), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      padding: '8px 14px',
      gap: 6
    }
  }, tabs.map(tt => /*#__PURE__*/React.createElement("button", {
    key: tt.id,
    onClick: () => setTab(tt.id),
    style: {
      flex: 1,
      padding: '8px 0',
      borderRadius: 10,
      border: 'none',
      background: tab === tt.id ? 'rgba(20,231,184,0.12)' : 'rgba(255,255,255,0.03)',
      color: tab === tt.id ? 'var(--rv-primary)' : 'var(--rv-fg-mute)',
      fontSize: 11,
      fontWeight: 700,
      cursor: 'pointer',
      letterSpacing: '0.04em',
      textTransform: 'uppercase'
    }
  }, tt.label))), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      paddingBottom: 110
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'center',
      alignItems: 'flex-end',
      gap: 10,
      padding: '28px 18px 18px',
      position: 'relative'
    }
  }, podium.map(p => {
    const isFirst = p.rank === 1;
    const h = isFirst ? 118 : p.rank === 2 ? 96 : 82;
    return /*#__PURE__*/React.createElement("div", {
      key: p.rank,
      style: {
        flex: 1,
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 6,
        order: p.rank === 1 ? 2 : p.rank === 2 ? 1 : 3
      }
    }, isFirst && /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 22,
        filter: 'drop-shadow(0 0 8px rgba(212,175,55,0.7))'
      }
    }, "\uD83D\uDC51"), /*#__PURE__*/React.createElement("div", {
      style: {
        width: isFirst ? 64 : 52,
        height: isFirst ? 64 : 52,
        borderRadius: '50%',
        background: `linear-gradient(135deg, ${p.color}, ${p.color}aa)`,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontSize: isFirst ? 20 : 16,
        fontWeight: 800,
        color: '#050E12',
        border: '2.5px solid ' + p.color,
        boxShadow: `0 0 20px ${p.color}55`
      }
    }, p.avatar), /*#__PURE__*/React.createElement("div", {
      style: {
        fontSize: 12,
        fontWeight: 800,
        color: 'var(--rv-fg)'
      }
    }, p.name), /*#__PURE__*/React.createElement("div", {
      style: {
        display: 'flex',
        alignItems: 'center',
        gap: 3
      }
    }, /*#__PURE__*/React.createElement(CoinIcon, {
      size: 10
    }), /*#__PURE__*/React.createElement("span", {
      className: "rv-mono",
      style: {
        fontSize: 10,
        fontWeight: 700,
        color: 'var(--rv-primary)'
      }
    }, p.coins)), /*#__PURE__*/React.createElement("div", {
      className: "rv-glass-subtle",
      style: {
        width: '100%',
        height: h,
        borderRadius: '10px 10px 4px 4px',
        background: isFirst ? 'linear-gradient(180deg, rgba(212,175,55,0.2) 0%, rgba(212,175,55,0.03) 100%)' : 'linear-gradient(180deg, rgba(255,255,255,0.05) 0%, rgba(255,255,255,0.01) 100%)',
        border: isFirst ? '0.5px solid rgba(212,175,55,0.4)' : '0.5px solid var(--rv-border)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center'
      }
    }, /*#__PURE__*/React.createElement("span", {
      className: "rv-display",
      style: {
        fontSize: isFirst ? 36 : 28,
        color: isFirst ? 'var(--rv-gold,#D4AF37)' : 'var(--rv-fg-mute)'
      }
    }, p.rank)));
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '4px 14px',
      display: 'flex',
      flexDirection: 'column',
      gap: 6
    }
  }, rest.map(r => /*#__PURE__*/React.createElement("div", {
    key: r.rank,
    onClick: () => !r.isMe && onProfileTap?.(r),
    className: r.isMe ? 'rv-glass-identity' : 'rv-glass-subtle',
    style: {
      borderRadius: 12,
      padding: '10px 12px',
      display: 'flex',
      alignItems: 'center',
      gap: 10,
      border: r.isMe ? '1px solid var(--rv-primary)' : '0.5px solid var(--rv-border)',
      boxShadow: r.isMe ? '0 0 0 4px rgba(20,231,184,0.08)' : 'none',
      cursor: r.isMe ? 'default' : 'pointer'
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 14,
      fontWeight: 800,
      minWidth: 24,
      color: r.isMe ? 'var(--rv-primary)' : 'var(--rv-fg-mute)'
    }
  }, r.rank), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 34,
      height: 34,
      borderRadius: 17,
      background: 'rgba(255,255,255,0.06)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 11,
      fontWeight: 800
    }
  }, r.name.split(' ').map(x => x[0]).join('').slice(0, 2)), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 700
    }
  }, r.name), /*#__PURE__*/React.createElement(DivisionBadge, {
    name: r.division,
    size: "sm"
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 11
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 12,
      fontWeight: 800
    }
  }, r.coins)), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 10,
      fontWeight: 700,
      minWidth: 26,
      textAlign: 'right',
      color: r.delta > 0 ? '#14E7B8' : r.delta < 0 ? '#D93636' : 'var(--rv-fg-mute)'
    }
  }, r.delta > 0 ? '▲' : r.delta < 0 ? '▼' : '—', " ", r.delta !== 0 && Math.abs(r.delta)))))));
}

// ═══ PROFILE ═══
function ScreenProfile({
  t,
  coins,
  streak,
  onBack,
  onDivisionTap
}) {
  const [tab, setTab] = React.useState('stats');
  const tabs = [{
    id: 'stats',
    label: t.tab_stats
  }, {
    id: 'history',
    label: t.tab_history
  }, {
    id: 'trophies',
    label: t.tab_trophies
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-hex-bg",
    style: {
      paddingTop: 44,
      paddingBottom: 16,
      paddingInline: 16,
      position: 'relative',
      overflow: 'hidden',
      background: 'linear-gradient(180deg, rgba(20,231,184,0.1) 0%, rgba(164,110,240,0.06) 60%, transparent 100%)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative'
    }
  }, /*#__PURE__*/React.createElement(ProgressRing, {
    value: 0.68,
    size: 78,
    stroke: 3.5,
    color: "var(--rv-primary)"
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 62,
      height: 62,
      borderRadius: 31,
      background: 'linear-gradient(135deg, #14E7B8, #1FD5FF)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 20,
      fontWeight: 800,
      color: '#050E12'
    }
  }, "YK")), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      bottom: -2,
      right: -2,
      width: 22,
      height: 22,
      borderRadius: 11,
      background: 'var(--rv-primary)',
      color: '#050E12',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 10,
      fontWeight: 800,
      border: '2px solid var(--rv-bg-0)'
    }
  }, "12")), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-display",
    style: {
      fontSize: 22,
      letterSpacing: '-0.02em'
    }
  }, "Yassine K."), /*#__PURE__*/React.createElement(VerifiedTick, {
    size: 16
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)',
      marginBottom: 6
    }
  }, "@yassinek \xB7 \uD83C\uDDF2\uD83C\uDDE6 Morocco"), /*#__PURE__*/React.createElement("div", {
    onClick: onDivisionTap,
    style: {
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement(DivisionBadge, {
    name: "elite",
    size: "lg"
  })))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(4, 1fr)',
      gap: 8,
      marginTop: 16
    }
  }, /*#__PURE__*/React.createElement(StatCell, {
    label: t.win_rate,
    value: "73%",
    accent: true
  }), /*#__PURE__*/React.createElement(StatCell, {
    label: t.streak_label,
    value: /*#__PURE__*/React.createElement("span", null, "\uD83D\uDD25 ", streak)
  }), /*#__PURE__*/React.createElement(StatCell, {
    label: "ROI",
    value: "+24%"
  }), /*#__PURE__*/React.createElement(StatCell, {
    label: t.followers,
    value: "12.4K"
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      padding: '10px 14px 8px',
      gap: 6,
      borderBottom: '0.5px solid var(--rv-border)'
    }
  }, tabs.map(tt => /*#__PURE__*/React.createElement("button", {
    key: tt.id,
    onClick: () => setTab(tt.id),
    style: {
      flex: 1,
      padding: '8px 0',
      borderRadius: 10,
      border: 'none',
      background: tab === tt.id ? 'rgba(20,231,184,0.12)' : 'transparent',
      color: tab === tt.id ? 'var(--rv-primary)' : 'var(--rv-fg-mute)',
      fontSize: 11,
      fontWeight: 700,
      cursor: 'pointer',
      textTransform: 'uppercase',
      letterSpacing: '0.04em'
    }
  }, tt.label))), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      padding: '12px 14px 110px'
    }
  }, tab === 'stats' && /*#__PURE__*/React.createElement(ProfileStats, {
    t: t
  }), tab === 'history' && /*#__PURE__*/React.createElement(ProfileHistory, {
    t: t
  }), tab === 'trophies' && /*#__PURE__*/React.createElement(ProfileTrophies, {
    t: t
  })));
}
function ProfileStats({
  t
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 14,
      padding: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginBottom: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-label",
    style: {
      fontSize: 9
    }
  }, t.division_progress), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 800,
      color: 'var(--rv-primary)'
    }
  }, "2,340 / 3,500")), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 6,
      borderRadius: 3,
      background: 'rgba(255,255,255,0.06)',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: '67%',
      height: '100%',
      background: 'linear-gradient(90deg, var(--rv-primary), var(--rv-accent))',
      boxShadow: '0 0 10px rgba(20,231,184,0.4)'
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginTop: 8,
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, /*#__PURE__*/React.createElement("span", null, "ELITE DIVISION"), /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-gold, #D4AF37)'
    }
  }, "LEGEND \u2191 1,160"))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 10
    }
  }, t.last_30), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(10, 1fr)',
      gap: 4
    }
  }, Array.from({
    length: 30
  }).map((_, i) => {
    const r = Math.random();
    const c = r < 0.7 ? '#14E7B8' : '#D93636';
    const o = 0.3 + r * 0.7;
    return /*#__PURE__*/React.createElement("div", {
      key: i,
      style: {
        aspectRatio: '1/1',
        borderRadius: 3,
        background: c,
        opacity: o,
        boxShadow: r < 0.7 ? `0 0 4px rgba(20,231,184,0.3)` : 'none'
      }
    });
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginTop: 10,
      fontSize: 10
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)'
    }
  }, "22 W \xB7 8 L"), /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-primary)',
      fontWeight: 700
    }
  }, "73.3% WIN RATE"))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 10
    }
  }, "BY LEAGUE"), [{
    l: 'FIFA WC2026',
    wr: 81,
    picks: 12
  }, {
    l: 'Champions League',
    wr: 71,
    picks: 24
  }, {
    l: 'Premier League',
    wr: 68,
    picks: 38
  }, {
    l: 'La Liga',
    wr: 74,
    picks: 26
  }].map(row => /*#__PURE__*/React.createElement("div", {
    key: row.l,
    style: {
      padding: '7px 0',
      borderTop: '0.5px solid rgba(255,255,255,0.04)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginBottom: 4,
      fontSize: 12
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg)'
    }
  }, row.l), /*#__PURE__*/React.createElement("span", {
    style: {
      color: 'var(--rv-fg-mute)'
    }
  }, row.picks, " picks")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      height: 4,
      borderRadius: 2,
      background: 'rgba(255,255,255,0.04)',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: `${row.wr}%`,
      height: '100%',
      background: 'var(--rv-primary)'
    }
  })), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 800,
      color: 'var(--rv-primary)',
      minWidth: 36,
      textAlign: 'right'
    }
  }, row.wr, "%"))))));
}
function ProfileHistory({
  t
}) {
  const rows = [{
    home: 'MAR',
    away: 'BRA',
    pick: 'MAR',
    result: 'won',
    gain: 490
  }, {
    home: 'RMA',
    away: 'LIV',
    pick: 'RMA',
    result: 'pending',
    gain: null
  }, {
    home: 'BAR',
    away: 'ATM',
    pick: 'BAR',
    result: 'won',
    gain: 280
  }, {
    home: 'MCI',
    away: 'ARS',
    pick: 'DRAW',
    result: 'lost',
    gain: -250
  }, {
    home: 'INT',
    away: 'JUV',
    pick: 'INT',
    result: 'won',
    gain: 420
  }, {
    home: 'PSG',
    away: 'MAR',
    pick: 'MAR',
    result: 'won',
    gain: 380
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 6
    }
  }, rows.map((r, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    className: "rv-glass-subtle",
    style: {
      borderRadius: 12,
      padding: '10px 12px',
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 4,
      borderRadius: 2,
      alignSelf: 'stretch',
      background: r.result === 'won' ? '#14E7B8' : r.result === 'lost' ? '#D93636' : '#F5A524'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 700
    }
  }, r.home, " vs ", r.away), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "Pick \xB7 ", r.pick)), r.gain !== null ? /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 3
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 11
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 13,
      fontWeight: 800,
      color: r.gain > 0 ? '#14E7B8' : '#D93636'
    }
  }, r.gain > 0 ? '+' : '', r.gain)) : /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 10,
      color: '#F5A524',
      fontWeight: 700,
      textTransform: 'uppercase'
    }
  }, t.pending))));
}
function ProfileTrophies() {
  const trophies = [{
    icon: '🏆',
    name: 'First Blood',
    desc: 'First winning pick',
    got: true,
    color: '#D4AF37'
  }, {
    icon: '🔥',
    name: '10-Streak',
    desc: '10 picks in a row',
    got: true,
    color: '#D93636'
  }, {
    icon: '⚡',
    name: 'Speed Demon',
    desc: 'Pick within 30s',
    got: true,
    color: '#F5A524'
  }, {
    icon: '🎯',
    name: 'Sharpshooter',
    desc: '20 picks · 80%',
    got: false,
    color: 'var(--rv-fg-mute)'
  }, {
    icon: '👑',
    name: 'Icon Status',
    desc: 'Reach Icon division',
    got: false,
    color: 'var(--rv-fg-mute)'
  }, {
    icon: '🌍',
    name: 'Worldly',
    desc: 'Predict in 10 leagues',
    got: false,
    color: 'var(--rv-fg-mute)'
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: '1fr 1fr 1fr',
      gap: 8
    }
  }, trophies.map((tr, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    className: "rv-glass-subtle",
    style: {
      borderRadius: 14,
      padding: '14px 6px',
      textAlign: 'center',
      opacity: tr.got ? 1 : 0.4,
      border: tr.got ? '0.5px solid ' + tr.color + '66' : '0.5px solid var(--rv-border)',
      background: tr.got ? `linear-gradient(180deg, ${tr.color}18, transparent)` : undefined,
      filter: tr.got ? 'none' : 'grayscale(1)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 34,
      marginBottom: 4,
      filter: tr.got ? `drop-shadow(0 0 8px ${tr.color}88)` : 'none'
    }
  }, tr.icon), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      fontWeight: 800
    }
  }, tr.name), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 9,
      color: 'var(--rv-fg-mute)',
      marginTop: 2
    }
  }, tr.desc))));
}

// ═══ STORE ═══
function ScreenStore({
  t,
  coins,
  onBack,
  onBuyPack
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      paddingTop: 52,
      paddingBottom: 8,
      paddingInline: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", null, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-primary)'
    }
  }, "TOKEN STORE"), /*#__PURE__*/React.createElement("h1", {
    className: "rv-display",
    style: {
      fontSize: 26,
      letterSpacing: '-0.03em',
      margin: 0
    }
  }, t.store)), /*#__PURE__*/React.createElement(CoinChip, {
    coins: coins
  }))), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      paddingBottom: 110
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '10px 14px 6px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 8
    }
  }, t.packs), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: '1fr 1fr',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement(PackCard, {
    t: t,
    name: t.pack_starter,
    color: "#1FD5FF",
    price: 500,
    rarity: "rookie",
    onBuy: () => onBuyPack({
      rarity: 'rookie',
      name: t.pack_starter,
      color: '#1FD5FF'
    })
  }), /*#__PURE__*/React.createElement(PackCard, {
    t: t,
    name: t.pack_pro,
    color: "#D4AF37",
    price: 2500,
    rarity: "elite",
    featured: true,
    onBuy: () => onBuyPack({
      rarity: 'elite',
      name: t.pack_pro,
      color: '#D4AF37'
    })
  }), /*#__PURE__*/React.createElement(PackCard, {
    t: t,
    name: t.pack_elite,
    color: "#A46EF0",
    price: 10000,
    rarity: "legend",
    onBuy: () => onBuyPack({
      rarity: 'legend',
      name: t.pack_elite,
      color: '#A46EF0'
    })
  }), /*#__PURE__*/React.createElement(PackCard, {
    t: t,
    name: "ICON PACK",
    color: "#FF4FA3",
    price: 50000,
    rarity: "icon",
    onBuy: () => onBuyPack({
      rarity: 'icon',
      name: 'ICON PACK',
      color: '#FF4FA3'
    })
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '16px 14px 0'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 8
    }
  }, t.coin_bundles), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 8
    }
  }, [{
    amount: 1000,
    price: '$0.99',
    bonus: 0
  }, {
    amount: 5500,
    price: '$4.99',
    bonus: 10
  }, {
    amount: 12000,
    price: '$9.99',
    bonus: 20,
    featured: true
  }, {
    amount: 68000,
    price: '$49.99',
    bonus: 35
  }].map((b, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    className: b.featured ? 'rv-glass-identity' : 'rv-glass-subtle',
    style: {
      borderRadius: 14,
      padding: '12px 14px',
      display: 'flex',
      alignItems: 'center',
      gap: 12,
      border: b.featured ? '1px solid var(--rv-primary)' : '0.5px solid var(--rv-border)',
      background: b.featured ? 'linear-gradient(135deg, rgba(20,231,184,0.12), transparent)' : undefined
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 46,
      height: 46,
      borderRadius: 23,
      background: 'radial-gradient(circle at 30% 30%, #FFE8A0, #D4AF37 70%)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 22,
      boxShadow: '0 2px 12px rgba(212,175,55,0.5)'
    }
  }, "\uD83E\uDE99"), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'baseline',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 18,
      fontWeight: 800
    }
  }, b.amount.toLocaleString()), b.bonus > 0 && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 10,
      fontWeight: 800,
      padding: '2px 6px',
      borderRadius: 4,
      background: 'rgba(20,231,184,0.2)',
      color: 'var(--rv-primary)'
    }
  }, "+", b.bonus, "%")), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "RIVALA COINS")), /*#__PURE__*/React.createElement("button", {
    style: {
      padding: '9px 14px',
      borderRadius: 12,
      border: 'none',
      background: b.featured ? 'var(--rv-primary)' : 'rgba(255,255,255,0.08)',
      color: b.featured ? '#050E12' : 'var(--rv-fg)',
      fontSize: 12,
      fontWeight: 800,
      cursor: 'pointer'
    }
  }, b.price))))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '14px 18px',
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      textAlign: 'center'
    }
  }, t.virtual_disclaimer)));
}
function PackCard({
  t,
  name,
  color,
  price,
  rarity,
  featured,
  onBuy
}) {
  return /*#__PURE__*/React.createElement("div", {
    onClick: onBuy,
    className: "rv-hex-bg",
    style: {
      borderRadius: 16,
      padding: 12,
      cursor: 'pointer',
      position: 'relative',
      overflow: 'hidden',
      background: `linear-gradient(180deg, ${color}22, ${color}06 70%, var(--rv-bg-2))`,
      border: `1px solid ${color}44`,
      boxShadow: featured ? `0 6px 24px ${color}44, inset 0 1px 0 rgba(255,255,255,0.1)` : 'none',
      minHeight: 180
    }
  }, featured && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 8,
      right: 8,
      padding: '3px 7px',
      borderRadius: 6,
      background: color,
      color: '#050E12',
      fontSize: 9,
      fontWeight: 800,
      letterSpacing: '0.06em'
    }
  }, "HOT"), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 90,
      height: 90,
      margin: '10px auto 8px',
      background: `radial-gradient(circle at 35% 30%, ${color}, ${color}88 60%, ${color}33)`,
      borderRadius: 10,
      boxShadow: `0 8px 28px ${color}88, inset 0 2px 0 rgba(255,255,255,0.2)`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 30
    }
  }, "\uD83C\uDF81"), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 800,
      letterSpacing: '0.02em',
      color
    }
  }, name), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)',
      marginTop: 2
    }
  }, "3 tipsters \xB7 24h access"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      gap: 4,
      marginTop: 8
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 12
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 14,
      fontWeight: 800,
      color: 'var(--rv-fg)'
    }
  }, price.toLocaleString()))));
}

// ═══ MISSIONS ═══
function ScreenMissions({
  t,
  onBack
}) {
  const missions = [{
    type: 'daily',
    icon: '⚡',
    name: 'Lock 5 picks',
    done: 2,
    total: 5,
    reward: 250
  }, {
    type: 'daily',
    icon: '💬',
    name: 'Chat in 3 matches',
    done: 1,
    total: 3,
    reward: 150
  }, {
    type: 'daily',
    icon: '🎯',
    name: '1 win today',
    done: 0,
    total: 1,
    reward: 500
  }, {
    type: 'weekly',
    icon: '🏆',
    name: 'Win 15 picks',
    done: 9,
    total: 15,
    reward: 2000
  }, {
    type: 'weekly',
    icon: '🔥',
    name: 'Keep streak 7 days',
    done: 5,
    total: 7,
    reward: 3000
  }, {
    type: 'weekly',
    icon: '👥',
    name: 'Follow 5 tipsters',
    done: 2,
    total: 5,
    reward: 800
  }];
  const daily = missions.filter(m => m.type === 'daily');
  const weekly = missions.filter(m => m.type === 'weekly');
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      display: 'flex',
      flexDirection: 'column',
      background: 'var(--rv-bg-0)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      paddingTop: 52,
      paddingBottom: 12,
      paddingInline: 16,
      background: 'linear-gradient(180deg, rgba(245,165,36,0.1) 0%, transparent 100%)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: '#F5A524'
    }
  }, "QUESTS"), /*#__PURE__*/React.createElement("h1", {
    className: "rv-display",
    style: {
      fontSize: 26,
      letterSpacing: '-0.03em',
      margin: 0
    }
  }, t.missions)), /*#__PURE__*/React.createElement("div", {
    className: "rv-scroll",
    style: {
      flex: 1,
      overflowY: 'auto',
      padding: '8px 14px 110px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 16,
      padding: '14px',
      marginBottom: 14,
      background: 'linear-gradient(135deg, rgba(217,54,54,0.18), rgba(245,165,36,0.06))',
      border: '0.5px solid rgba(217,54,54,0.3)',
      display: 'flex',
      alignItems: 'center',
      gap: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 36,
      filter: 'drop-shadow(0 0 12px rgba(217,54,54,0.6))'
    }
  }, "\uD83D\uDD25"), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)',
      fontWeight: 600
    }
  }, t.streak_label), /*#__PURE__*/React.createElement("div", {
    className: "rv-display",
    style: {
      fontSize: 22,
      color: '#F5A524'
    }
  }, "12 DAYS"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 3,
      marginTop: 6
    }
  }, Array.from({
    length: 7
  }).map((_, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      flex: 1,
      height: 4,
      borderRadius: 2,
      background: i < 5 ? 'linear-gradient(90deg, #D93636, #F5A524)' : 'rgba(255,255,255,0.08)'
    }
  }))))), /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 8
    }
  }, t.daily, " \xB7 RESETS IN 14H 23M"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 8,
      marginBottom: 18
    }
  }, daily.map((m, i) => /*#__PURE__*/React.createElement(MissionRow, {
    key: i,
    mission: m,
    t: t
  }))), /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9,
      marginBottom: 8
    }
  }, t.weekly, " \xB7 RESETS IN 4D 12H"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 8,
      marginBottom: 18
    }
  }, weekly.map((m, i) => /*#__PURE__*/React.createElement(MissionRow, {
    key: i,
    mission: m,
    t: t
  }))), /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity",
    style: {
      borderRadius: 16,
      padding: 14,
      background: 'linear-gradient(135deg, rgba(164,110,240,0.15), rgba(31,213,255,0.05))',
      border: '0.5px solid rgba(164,110,240,0.4)',
      display: 'flex',
      alignItems: 'center',
      gap: 12
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 50,
      height: 50,
      borderRadius: 25,
      background: 'conic-gradient(#D4AF37, #A46EF0, #1FD5FF, #D4AF37)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 22,
      animation: 'rv-pulse 2.2s ease-in-out infinite'
    }
  }, "\uD83C\uDFB0"), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 13,
      fontWeight: 800
    }
  }, t.spin_wheel), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "Free \xB7 ready now")), /*#__PURE__*/React.createElement("button", {
    style: {
      padding: '9px 16px',
      borderRadius: 12,
      border: 'none',
      background: 'var(--rv-accent)',
      color: '#050E12',
      fontSize: 12,
      fontWeight: 800,
      cursor: 'pointer'
    }
  }, "SPIN"))));
}
function MissionRow({
  mission,
  t
}) {
  const pct = mission.done / mission.total;
  const done = pct >= 1;
  return /*#__PURE__*/React.createElement("div", {
    className: done ? 'rv-glass-identity' : 'rv-glass-subtle',
    style: {
      borderRadius: 14,
      padding: '12px 14px',
      display: 'flex',
      alignItems: 'center',
      gap: 12,
      opacity: done ? 1 : 0.97,
      border: done ? '0.5px solid rgba(20,231,184,0.4)' : '0.5px solid var(--rv-border)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 38,
      height: 38,
      borderRadius: 19,
      background: 'rgba(255,255,255,0.04)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 18
    }
  }, mission.icon), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginBottom: 5
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12,
      fontWeight: 700,
      color: 'var(--rv-fg)'
    }
  }, mission.name), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: done ? 'var(--rv-primary)' : 'var(--rv-fg-mute)'
    }
  }, mission.done, "/", mission.total)), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 4,
      borderRadius: 2,
      background: 'rgba(255,255,255,0.06)',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: `${Math.min(100, pct * 100)}%`,
      height: '100%',
      background: done ? 'var(--rv-primary)' : 'linear-gradient(90deg, #F5A524, #D4AF37)'
    }
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 12
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 12,
      fontWeight: 800,
      color: '#F5A524'
    }
  }, mission.reward)));
}

// ═══ DIVISION UP CEREMONY ═══
function DivisionUpOverlay({
  t,
  visible,
  division = 'elite',
  onDismiss
}) {
  if (!visible) return null;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      zIndex: 300,
      background: 'radial-gradient(ellipse at center, rgba(212,175,55,0.18) 0%, rgba(5,14,18,0.92) 60%)',
      backdropFilter: 'blur(30px) saturate(1.4)',
      WebkitBackdropFilter: 'blur(30px) saturate(1.4)',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      padding: 24,
      animation: 'rv-fade-in 400ms var(--ease-out)'
    },
    onClick: onDismiss
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      width: 400,
      height: 400,
      background: 'conic-gradient(from 0deg, transparent 0deg, rgba(212,175,55,0.12) 10deg, transparent 20deg, transparent 30deg, rgba(212,175,55,0.12) 40deg, transparent 50deg)',
      animation: 'rv-spin 16s linear infinite',
      borderRadius: '50%'
    }
  }), /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 11,
      color: 'var(--rv-gold, #D4AF37)',
      letterSpacing: '0.3em',
      marginBottom: 8,
      zIndex: 2
    }
  }, t.division_up), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 72,
      filter: 'drop-shadow(0 0 24px rgba(212,175,55,0.8))',
      animation: 'rv-float-up 900ms var(--ease-spring) reverse forwards',
      zIndex: 2
    }
  }, "\uD83C\uDFC6"), /*#__PURE__*/React.createElement("div", {
    className: "rv-display",
    style: {
      fontSize: 52,
      color: 'var(--rv-gold, #D4AF37)',
      letterSpacing: '-0.04em',
      marginTop: 8,
      textShadow: '0 0 40px rgba(212,175,55,0.8)',
      zIndex: 2,
      textTransform: 'uppercase'
    }
  }, division), /*#__PURE__*/React.createElement("p", {
    style: {
      fontSize: 14,
      color: 'var(--rv-fg-mute)',
      marginTop: 12,
      textAlign: 'center',
      maxWidth: 280,
      zIndex: 2
    }
  }, "Unlocked: Elite chat \xB7 Gold coin visuals \xB7 +15% pick multiplier"), /*#__PURE__*/React.createElement("button", {
    onClick: onDismiss,
    style: {
      marginTop: 28,
      padding: '14px 40px',
      borderRadius: 16,
      border: '1px solid var(--rv-gold, #D4AF37)',
      background: 'linear-gradient(135deg, rgba(212,175,55,0.3), rgba(212,175,55,0.1))',
      color: 'var(--rv-gold, #D4AF37)',
      fontSize: 13,
      fontWeight: 800,
      letterSpacing: '0.1em',
      cursor: 'pointer',
      textTransform: 'uppercase',
      zIndex: 2
    }
  }, "CLAIM REWARDS"));
}

// ═══ PACK OPENING ═══
function PackOpeningOverlay({
  t,
  visible,
  pack,
  onDismiss
}) {
  const [stage, setStage] = React.useState(0); // 0 idle, 1 shaking, 2 exploding, 3 reveal
  React.useEffect(() => {
    if (!visible) {
      setStage(0);
      return;
    }
    const t1 = setTimeout(() => setStage(1), 300);
    const t2 = setTimeout(() => setStage(2), 1400);
    const t3 = setTimeout(() => setStage(3), 1900);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
      clearTimeout(t3);
    };
  }, [visible]);
  if (!visible) return null;
  const color = pack?.color || '#D4AF37';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      zIndex: 310,
      background: 'radial-gradient(ellipse at center, rgba(5,14,18,0.7), rgba(5,14,18,0.98))',
      backdropFilter: 'blur(28px)',
      WebkitBackdropFilter: 'blur(28px)',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center'
    },
    onClick: stage >= 3 ? onDismiss : undefined
  }, stage < 3 ? /*#__PURE__*/React.createElement("div", {
    style: {
      width: 180,
      height: 220,
      position: 'relative',
      animation: stage === 1 ? 'rv-shake 120ms infinite' : 'none',
      transform: stage === 2 ? 'scale(1.5)' : 'scale(1)',
      opacity: stage === 2 ? 0 : 1,
      filter: `drop-shadow(0 0 40px ${color}) drop-shadow(0 0 80px ${color}80)`,
      transition: 'transform 500ms var(--ease-spring), opacity 500ms'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      background: `radial-gradient(circle at 35% 30%, ${color}, ${color}bb 50%, ${color}33)`,
      borderRadius: 16,
      boxShadow: `inset 0 3px 0 rgba(255,255,255,0.25), inset 0 -3px 20px rgba(0,0,0,0.4)`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 80
    }
  }, "\uD83C\uDF81")) : /*#__PURE__*/React.createElement(React.Fragment, null, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 11,
      letterSpacing: '0.3em',
      color,
      marginBottom: 8
    }
  }, "PACK OPENED"), /*#__PURE__*/React.createElement("div", {
    className: "rv-display",
    style: {
      fontSize: 38,
      color,
      letterSpacing: '-0.03em'
    }
  }, pack?.name), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 10,
      marginTop: 24
    }
  }, [0, 1, 2].map(i => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      width: 90,
      height: 130,
      borderRadius: 10,
      background: `linear-gradient(180deg, ${color}44, ${color}11)`,
      border: `1.5px solid ${color}`,
      boxShadow: `0 0 20px ${color}66`,
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 4,
      animation: `rv-float-up 500ms ${i * 80}ms var(--ease-spring) reverse forwards`,
      opacity: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 30
    }
  }, "\uD83C\uDFAF"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 10,
      fontWeight: 800,
      color
    }
  }, "TIPSTER"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontSize: 8,
      color: 'var(--rv-fg-mute)'
    }
  }, "72% WR")))), /*#__PURE__*/React.createElement("button", {
    onClick: onDismiss,
    style: {
      marginTop: 28,
      padding: '12px 28px',
      borderRadius: 14,
      background: color,
      color: '#050E12',
      fontSize: 12,
      fontWeight: 800,
      border: 'none',
      cursor: 'pointer',
      letterSpacing: '0.08em'
    }
  }, "CONTINUE")));
}

// ═══ GOAL FLASH ═══
function GoalFlashOverlay({
  visible,
  teamColor = 'var(--rv-primary)',
  onDismiss
}) {
  React.useEffect(() => {
    if (!visible) return;
    const t = setTimeout(() => onDismiss?.(), 1400);
    return () => clearTimeout(t);
  }, [visible]);
  if (!visible) return null;
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      zIndex: 290,
      pointerEvents: 'none',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      animation: 'rv-fade-in 160ms var(--ease-out)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      inset: 0,
      background: `radial-gradient(circle at center, ${teamColor}44, transparent 60%)`,
      animation: 'rv-pulse 600ms ease-out'
    }
  }), /*#__PURE__*/React.createElement("div", {
    className: "rv-display",
    style: {
      fontSize: 120,
      letterSpacing: '-0.05em',
      color: teamColor,
      textShadow: `0 0 80px ${teamColor}, 0 0 30px ${teamColor}`,
      animation: 'rv-float-up 600ms var(--ease-spring) reverse forwards'
    }
  }, "GOAL!"));
}
Object.assign(window, {
  ScreenPrediction,
  ScreenTipsters,
  ScreenChat,
  ScreenLeaderboard,
  ScreenProfile,
  ScreenStore,
  ScreenMissions,
  DivisionUpOverlay,
  PackOpeningOverlay,
  GoalFlashOverlay
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/screens-2.jsx", error: String((e && e.message) || e) }); }

// prototype/widgets.jsx
try { (() => {
// ═══════════════════════════════════════════════════════════════════
// RIVALA — Shared widgets (AppBar, BottomNav, MatchCard, Buttons)
// ═══════════════════════════════════════════════════════════════════

// ─── AppBar with coin chip + flame streak + RIVALA logo ─────────────
function RivalaAppBar({
  coins,
  streak,
  notif = 2,
  onCoinTap,
  onStreakTap,
  onLogoTap,
  small = false,
  t
}) {
  return /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      position: 'relative',
      zIndex: 20,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: small ? '10px 14px' : '14px 16px',
      paddingTop: small ? 44 : 52 // simulate status bar offset inside prototype
    }
  }, /*#__PURE__*/React.createElement("div", {
    onClick: onLogoTap,
    style: {
      display: 'flex',
      alignItems: 'center',
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement(RivalaLogo, {
    size: 24,
    wordmark: true
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("button", {
    className: "rv-glass-identity",
    onClick: onStreakTap,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5,
      padding: '6px 10px 6px 7px',
      borderRadius: 99,
      border: 'none',
      color: 'var(--rv-fg)',
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement(FlameIcon, {
    size: 14,
    active: streak >= 1
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 13,
      fontWeight: 700
    }
  }, streak)), /*#__PURE__*/React.createElement(CoinChip, {
    coins: coins,
    onTap: onCoinTap
  })));
}

// ─── Coin chip with odometer-roll animation ─────────────────────────
function CoinChip({
  coins,
  onTap
}) {
  const [display, setDisplay] = React.useState(coins);
  const prev = React.useRef(coins);
  const [bump, setBump] = React.useState(false);
  React.useEffect(() => {
    if (coins === prev.current) return;
    const delta = coins - prev.current;
    const steps = 24;
    const step = delta / steps;
    let i = 0;
    const int = setInterval(() => {
      i++;
      if (i >= steps) {
        setDisplay(coins);
        clearInterval(int);
      } else {
        setDisplay(Math.round(prev.current + step * i));
      }
    }, 14);
    setBump(true);
    setTimeout(() => setBump(false), 600);
    prev.current = coins;
    return () => clearInterval(int);
  }, [coins]);
  return /*#__PURE__*/React.createElement("button", {
    className: "rv-glass-identity",
    onClick: onTap,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6,
      padding: '6px 12px 6px 7px',
      borderRadius: 99,
      border: 'none',
      color: 'var(--rv-fg)',
      cursor: 'pointer',
      transform: bump ? 'scale(1.08)' : 'scale(1)',
      transition: 'transform 260ms var(--ease-spring)',
      boxShadow: bump ? '0 0 18px var(--rv-primary), inset 0 0 0 0.5px var(--rv-primary)' : ''
    }
  }, /*#__PURE__*/React.createElement(CoinIcon, {
    size: 16
  }), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 13,
      fontWeight: 700,
      minWidth: 30,
      textAlign: 'start'
    }
  }, display.toLocaleString()));
}

// ─── Bottom Nav — 5 tabs with center "goal post" CTA ─────────────────
function ArenaBottomNav({
  active,
  onChange,
  hasLive,
  t
}) {
  const tabs = [{
    id: 'home',
    icon: 'home',
    label: t.tab_home
  }, {
    id: 'matches',
    icon: 'match',
    label: t.tab_matches
  }, {
    id: 'live',
    icon: 'goal',
    label: '',
    center: true
  }, {
    id: 'chat',
    icon: 'chat',
    label: t.tab_chat
  }, {
    id: 'profile',
    icon: 'profile',
    label: t.tab_profile
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      bottom: 0,
      left: 0,
      right: 0,
      zIndex: 40,
      padding: '8px 10px 22px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-chrome",
    style: {
      borderRadius: 26,
      padding: '10px 8px 8px',
      display: 'flex',
      alignItems: 'flex-end',
      justifyContent: 'space-around',
      border: '0.5px solid var(--glass-border)',
      boxShadow: '0 8px 32px rgba(0,0,0,0.4), inset 0 1px 0 rgba(255,255,255,0.05)'
    }
  }, tabs.map(tab => {
    const isActive = active === tab.id;
    if (tab.center) {
      return /*#__PURE__*/React.createElement("button", {
        key: tab.id,
        onClick: () => onChange(tab.id),
        style: {
          border: 'none',
          background: 'transparent',
          padding: 0,
          position: 'relative',
          transform: 'translateY(-18px)',
          cursor: 'pointer'
        }
      }, hasLive && /*#__PURE__*/React.createElement("span", {
        style: {
          position: 'absolute',
          inset: -6,
          borderRadius: '50%',
          background: 'var(--rv-primary)',
          animation: 'rv-pulse-ring 2s var(--ease-out) infinite',
          opacity: 0.5
        }
      }), /*#__PURE__*/React.createElement("div", {
        style: {
          width: 54,
          height: 54,
          borderRadius: 27,
          background: 'radial-gradient(circle at 30% 30%, var(--rv-primary), var(--rv-accent))',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          boxShadow: '0 6px 20px var(--rv-primary)66, inset 0 1px 0 rgba(255,255,255,0.3)',
          border: '2px solid var(--rv-bg-0)'
        }
      }, /*#__PURE__*/React.createElement(GoalIcon, {
        active: hasLive
      })));
    }
    return /*#__PURE__*/React.createElement("button", {
      key: tab.id,
      onClick: () => onChange(tab.id),
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 3,
        padding: '6px 8px',
        border: 'none',
        background: 'transparent',
        cursor: 'pointer',
        minWidth: 54,
        color: isActive ? 'var(--rv-primary)' : 'var(--rv-fg-mute)',
        transition: 'color 160ms'
      }
    }, /*#__PURE__*/React.createElement(TabIcon, {
      id: tab.icon,
      active: isActive
    }), /*#__PURE__*/React.createElement("span", {
      style: {
        fontSize: 10,
        fontWeight: 600,
        letterSpacing: '0.02em',
        opacity: isActive ? 1 : 0.8
      }
    }, tab.label));
  })));
}
function TabIcon({
  id,
  active
}) {
  const c = active ? 'var(--rv-primary)' : 'currentColor';
  const w = active ? 2.2 : 1.8;
  if (id === 'home') return /*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "22",
    viewBox: "0 0 22 22",
    fill: "none",
    stroke: c,
    strokeWidth: w,
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M3 10l8-7 8 7v9a2 2 0 01-2 2h-3v-6h-6v6H5a2 2 0 01-2-2v-9z"
  }));
  if (id === 'match') return /*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "22",
    viewBox: "0 0 22 22",
    fill: "none",
    stroke: c,
    strokeWidth: w,
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("rect", {
    x: "3",
    y: "4",
    width: "16",
    height: "14",
    rx: "2"
  }), /*#__PURE__*/React.createElement("path", {
    d: "M3 8h16M8 4v14M14 4v14"
  }));
  if (id === 'chat') return /*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "22",
    viewBox: "0 0 22 22",
    fill: "none",
    stroke: c,
    strokeWidth: w,
    strokeLinecap: "round",
    strokeLinejoin: "round"
  }, /*#__PURE__*/React.createElement("path", {
    d: "M3 5a2 2 0 012-2h12a2 2 0 012 2v9a2 2 0 01-2 2h-4l-5 4v-4H5a2 2 0 01-2-2V5z"
  }));
  if (id === 'profile') return /*#__PURE__*/React.createElement("svg", {
    width: "22",
    height: "22",
    viewBox: "0 0 22 22",
    fill: "none",
    stroke: c,
    strokeWidth: w,
    strokeLinecap: "round"
  }, /*#__PURE__*/React.createElement("circle", {
    cx: "11",
    cy: "7",
    r: "3.5"
  }), /*#__PURE__*/React.createElement("path", {
    d: "M3 19c1.5-4 4.5-6 8-6s6.5 2 8 6"
  }));
  return null;
}
function GoalIcon({
  active
}) {
  return /*#__PURE__*/React.createElement("svg", {
    width: "28",
    height: "28",
    viewBox: "0 0 28 28",
    fill: "none"
  }, /*#__PURE__*/React.createElement("circle", {
    cx: "14",
    cy: "14",
    r: "9",
    fill: "#050E12",
    stroke: "#050E12",
    strokeWidth: "1"
  }), /*#__PURE__*/React.createElement("polygon", {
    points: "14,9 18,11.5 16.5,16 11.5,16 10,11.5",
    fill: "#050E12"
  }), /*#__PURE__*/React.createElement("path", {
    d: "M14 5 L14 9 M18 11.5 L22 9.5 M16.5 16 L19.5 20 M11.5 16 L8.5 20 M10 11.5 L6 9.5",
    stroke: "#050E12",
    strokeWidth: "1.2",
    strokeLinecap: "round"
  }));
}

// ─── Button primitives ──────────────────────────────────────────────
function BtnPrimary({
  children,
  onClick,
  icon,
  full,
  size = 'md',
  disabled,
  style
}) {
  const padY = size === 'lg' ? 16 : size === 'sm' ? 8 : 12;
  const fs = size === 'lg' ? 16 : size === 'sm' ? 13 : 14;
  return /*#__PURE__*/React.createElement("button", {
    onClick: onClick,
    disabled: disabled,
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 8,
      padding: `${padY}px 20px`,
      width: full ? '100%' : 'auto',
      background: disabled ? 'var(--rv-bg-3)' : 'var(--rv-primary)',
      color: disabled ? 'var(--rv-fg-mute)' : '#050E12',
      fontFamily: 'var(--f-display)',
      fontSize: fs,
      fontWeight: 700,
      letterSpacing: '-0.01em',
      border: 'none',
      borderRadius: 14,
      cursor: disabled ? 'not-allowed' : 'pointer',
      transition: 'transform 160ms, box-shadow 240ms',
      boxShadow: disabled ? 'none' : '0 0 28px rgba(20,231,184,0.25), inset 0 1px 0 rgba(255,255,255,0.22)',
      textTransform: 'none',
      ...style
    },
    onMouseDown: e => !disabled && (e.currentTarget.style.transform = 'scale(0.97)'),
    onMouseUp: e => !disabled && (e.currentTarget.style.transform = ''),
    onMouseLeave: e => !disabled && (e.currentTarget.style.transform = '')
  }, icon && /*#__PURE__*/React.createElement("span", {
    style: {
      display: 'inline-flex'
    }
  }, icon), children);
}
function BtnGlass({
  children,
  onClick,
  icon,
  full,
  style
}) {
  return /*#__PURE__*/React.createElement("button", {
    onClick: onClick,
    className: "rv-glass-identity",
    style: {
      display: 'inline-flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 8,
      padding: '12px 20px',
      width: full ? '100%' : 'auto',
      color: 'var(--rv-fg)',
      fontFamily: 'var(--f-display)',
      fontSize: 14,
      fontWeight: 700,
      border: '0.5px solid var(--glass-border-hi)',
      borderRadius: 14,
      cursor: 'pointer',
      transition: 'transform 160ms',
      ...style
    },
    onMouseDown: e => e.currentTarget.style.transform = 'scale(0.97)',
    onMouseUp: e => e.currentTarget.style.transform = '',
    onMouseLeave: e => e.currentTarget.style.transform = ''
  }, icon, children);
}

// ─── StatCell with JetBrainsMono (S67 fix) ──────────────────────────
function StatCell({
  label,
  value,
  trend,
  color = 'var(--rv-fg)',
  sub
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      gap: 2
    }
  }, /*#__PURE__*/React.createElement("div", {
    className: "rv-label",
    style: {
      fontSize: 9
    }
  }, label), /*#__PURE__*/React.createElement("div", {
    className: "rv-mono",
    style: {
      fontSize: 22,
      fontWeight: 800,
      color,
      lineHeight: 1,
      letterSpacing: '-0.02em'
    }
  }, value), (trend || sub) && /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 4,
      marginTop: 2
    }
  }, trend && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11,
      fontWeight: 700,
      color: trend.startsWith('+') ? 'var(--rv-win)' : 'var(--rv-loss)',
      fontFamily: 'var(--f-mono)'
    }
  }, trend), sub && /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11,
      color: 'var(--rv-fg-mute)'
    }
  }, sub)));
}

// ─── Country War bar (Morocco vs Brazil momentum) ───────────────────
function CountryWarBar({
  t
}) {
  const [moProgress] = React.useState(0.54); // momentum
  return /*#__PURE__*/React.createElement("div", {
    className: "rv-glass-identity rv-hex-bg",
    style: {
      margin: '0 14px',
      borderRadius: 18,
      padding: '12px 14px',
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      marginBottom: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-label",
    style: {
      fontSize: 9,
      color: 'var(--rv-primary)'
    }
  }, "\u26A1 ", t.country_war), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 10,
      color: 'var(--rv-fg-mute)'
    }
  }, "54d 12h")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 22
    }
  }, "\uD83C\uDDF2\uD83C\uDDE6"), /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 14,
      fontWeight: 800
    }
  }, "54%")), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      height: 6,
      background: 'rgba(255,255,255,0.08)',
      borderRadius: 3,
      position: 'relative',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      left: 0,
      top: 0,
      bottom: 0,
      width: `${moProgress * 100}%`,
      background: 'linear-gradient(90deg, #D4AF37, #F5A524)',
      borderRadius: 3,
      boxShadow: '0 0 8px #F5A52466'
    }
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    className: "rv-mono",
    style: {
      fontSize: 14,
      fontWeight: 800,
      color: 'var(--rv-fg-mute)'
    }
  }, "46%"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 22
    }
  }, "\uD83C\uDDE7\uD83C\uDDF7"))));
}
Object.assign(window, {
  RivalaAppBar,
  CoinChip,
  ArenaBottomNav,
  BtnPrimary,
  BtnGlass,
  StatCell,
  CountryWarBar
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "prototype/widgets.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile_app/components.jsx
try { (() => {
// Rivala Mobile App — Shared Components
// ui_kits/mobile_app/components.jsx

const C = {
  bg: '#050E12',
  s2: '#071018',
  s3: '#0D1924',
  border: '#1A2A37',
  borderV: '#243A4B',
  fg: '#E6EAEE',
  muted: '#8B95A1',
  fg2: '#D4DAE1',
  primary: '#14E7B8',
  accent: '#1FD5FF',
  purple: '#A46EF0',
  profit: '#18C866',
  loss: '#D93636',
  warn: '#F5A524',
  divElite: '#D4AF37'
};
function PhoneFrame({
  children,
  activeTab,
  onTabChange,
  hasLive = true
}) {
  return /*#__PURE__*/React.createElement("div", {
    className: "phone-frame"
  }, /*#__PURE__*/React.createElement("div", {
    className: "notch"
  }), /*#__PURE__*/React.createElement("div", {
    className: "status-bar"
  }, /*#__PURE__*/React.createElement("span", {
    className: "status-time"
  }, "9:41"), /*#__PURE__*/React.createElement("div", {
    className: "status-icons"
  }, /*#__PURE__*/React.createElement("span", null, "\u25CF\u25CF\u25CF"), /*#__PURE__*/React.createElement("span", null, "WiFi"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 11,
      fontWeight: 700,
      color: '#E6EAEE'
    }
  }, "100%"))), /*#__PURE__*/React.createElement("div", {
    className: "screen"
  }, /*#__PURE__*/React.createElement("div", {
    className: "screen-scroll"
  }, children)), /*#__PURE__*/React.createElement(BottomNav, {
    active: activeTab,
    onTab: onTabChange,
    hasLive: hasLive
  }));
}
function BottomNav({
  active,
  onTab,
  hasLive
}) {
  const tabs = [{
    id: 0,
    label: 'HOME',
    icon: '⊞'
  }, {
    id: 1,
    label: 'EXPLORE',
    icon: '⌕'
  }, {
    id: 3,
    label: 'CHAT',
    icon: '💬'
  }, {
    id: 4,
    label: 'PROFILE',
    icon: '◯'
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      height: 80,
      background: 'rgba(5,14,18,0.85)',
      backdropFilter: 'blur(25px)',
      WebkitBackdropFilter: 'blur(25px)',
      borderTop: '0.5px solid rgba(255,255,255,0.05)',
      display: 'flex',
      alignItems: 'center',
      flexShrink: 0,
      position: 'relative'
    }
  }, tabs.slice(0, 2).map(t => /*#__PURE__*/React.createElement(NavTab, {
    key: t.id,
    tab: t,
    active: active === t.id,
    onTap: () => onTab(t.id)
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 2
    }
  }), tabs.slice(2).map(t => /*#__PURE__*/React.createElement(NavTab, {
    key: t.id,
    tab: t,
    active: active === t.id,
    onTap: () => onTab(t.id)
  })), /*#__PURE__*/React.createElement("div", {
    onClick: () => onTab(2),
    style: {
      position: 'absolute',
      bottom: 14,
      left: '50%',
      transform: 'translateX(-50%)',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 4,
      cursor: 'pointer'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center'
    }
  }, hasLive && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      width: 72,
      height: 72,
      borderRadius: '50%',
      border: `1.5px solid rgba(255,77,77,0.35)`,
      animation: 'ripple 2s infinite'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 60,
      height: 60,
      borderRadius: '50%',
      background: C.bg,
      border: `1px solid ${hasLive ? 'rgba(255,77,77,0.4)' : 'rgba(20,231,184,0.3)'}`,
      boxShadow: `0 0 20px ${hasLive ? 'rgba(255,77,77,0.15)' : 'rgba(20,231,184,0.15)'}`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 22
    }
  }, "\u26BD"), hasLive && /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: -6,
      left: '50%',
      transform: 'translateX(-50%)',
      background: '#D93636',
      color: '#fff',
      fontSize: 6,
      fontWeight: 900,
      padding: '1px 4px',
      borderRadius: 4,
      fontFamily: 'Space Grotesk',
      letterSpacing: 1
    }
  }, "LIVE")), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 8,
      fontWeight: 900,
      letterSpacing: 2,
      color: active === 2 ? hasLive ? 'rgba(255,77,77,0.9)' : C.primary : hasLive ? 'rgba(255,77,77,0.7)' : 'rgba(20,231,184,0.7)'
    }
  }, "ARENA")));
}
function NavTab({
  tab,
  active,
  onTap
}) {
  const color = active ? C.primary : 'rgba(139,149,161,0.6)';
  return /*#__PURE__*/React.createElement("div", {
    onClick: onTap,
    style: {
      flex: 2,
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 5,
      cursor: 'pointer',
      paddingBottom: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 18,
      color
    }
  }, tab.icon), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 8,
      fontWeight: 800,
      letterSpacing: 0.5,
      color,
      textTransform: 'uppercase'
    }
  }, tab.label));
}
function AppBar({
  title,
  right,
  coins
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '12px 20px',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      borderBottom: '1px solid rgba(255,255,255,0.05)'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 20,
      fontWeight: 800,
      color: C.primary,
      letterSpacing: 0.5
    }
  }, title), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, coins !== undefined && /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6,
      padding: '5px 10px',
      background: 'rgba(20,231,184,0.08)',
      border: '1px solid rgba(20,231,184,0.2)',
      borderRadius: 20
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12
    }
  }, "\uD83E\uDE99"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 13,
      fontWeight: 700,
      color: C.primary
    }
  }, coins)), right));
}
function GlassCard({
  children,
  level = 'standard',
  glow,
  style = {},
  onClick
}) {
  const configs = {
    subtle: {
      bg: 'rgba(7,16,24,0.55)',
      radius: 16
    },
    standard: {
      bg: 'rgba(7,16,24,0.72)',
      radius: 20
    },
    heavy: {
      bg: 'rgba(7,16,24,0.90)',
      radius: 24
    }
  };
  const cfg = configs[level];
  return /*#__PURE__*/React.createElement("div", {
    onClick: onClick,
    style: {
      background: cfg.bg,
      backdropFilter: 'blur(12px)',
      WebkitBackdropFilter: 'blur(12px)',
      borderRadius: cfg.radius,
      border: '1px solid rgba(255,255,255,0.07)',
      backgroundImage: 'linear-gradient(135deg,rgba(255,255,255,0.04) 0%,transparent 30%)',
      boxShadow: glow ? `0 0 24px ${glow}, 0 4px 16px rgba(0,0,0,0.25)` : '0 4px 16px rgba(0,0,0,0.25)',
      cursor: onClick ? 'pointer' : 'default',
      ...style
    }
  }, children);
}
function DivisionBadge({
  division,
  size = 20,
  showLabel = false
}) {
  const map = {
    rookie: '#78848F',
    starter: '#3B82F6',
    captain: '#10B981',
    ultra: '#7C3AED',
    elite: '#D4AF37',
    legend: '#BE123C',
    icon: '#D4AF37'
  };
  const color = map[(division || 'rookie').toLowerCase()] || map.rookie;
  const isIcon = division?.toLowerCase() === 'icon';
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 5
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: size,
      height: size,
      borderRadius: size * 0.34,
      background: isIcon ? '#1F1F1F' : `${color}26`,
      border: `1px solid ${color}`,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      boxShadow: division === 'elite' || division === 'icon' ? `0 0 8px ${color}40` : 'none'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: size * 0.58,
      color
    }
  }, "\uD83D\uDEE1")), showLabel && /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      fontWeight: 700,
      color,
      letterSpacing: 0.6
    }
  }, division?.toUpperCase()));
}
function LiveBadge() {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      background: '#D93636',
      color: '#fff',
      padding: '2px 7px',
      borderRadius: 4,
      fontFamily: 'JetBrains Mono',
      fontSize: 9,
      fontWeight: 700,
      letterSpacing: 2
    }
  }, "LIVE");
}
function StatPill({
  label,
  value,
  color = C.primary
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 3
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 9,
      fontWeight: 700,
      color: C.muted,
      letterSpacing: 1,
      textTransform: 'uppercase'
    }
  }, label), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 16,
      fontWeight: 700,
      color
    }
  }, value));
}
function FieldPatternBg() {
  return /*#__PURE__*/React.createElement("svg", {
    style: {
      position: 'absolute',
      inset: 0,
      width: '100%',
      height: '100%',
      pointerEvents: 'none'
    },
    xmlns: "http://www.w3.org/2000/svg"
  }, /*#__PURE__*/React.createElement("defs", null, /*#__PURE__*/React.createElement("pattern", {
    id: "hex2",
    width: "56",
    height: "48",
    patternUnits: "userSpaceOnUse"
  }, /*#__PURE__*/React.createElement("polygon", {
    points: "28,4 52,18 52,42 28,56 4,42 4,18",
    fill: "none",
    stroke: "rgba(20,231,184,0.035)",
    strokeWidth: "1"
  }))), /*#__PURE__*/React.createElement("rect", {
    width: "100%",
    height: "100%",
    fill: "url(#hex2)"
  }));
}
Object.assign(window, {
  PhoneFrame,
  BottomNav,
  AppBar,
  GlassCard,
  DivisionBadge,
  LiveBadge,
  StatPill,
  FieldPatternBg,
  C
});
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile_app/components.jsx", error: String((e && e.message) || e) }); }

// ui_kits/mobile_app/screens.jsx
try { (() => {
// Rivala Mobile App — Screens
// ui_kits/mobile_app/screens.jsx

// ─── HOME SCREEN ──────────────────────────────────────────────────────────
function HomeScreen({
  onNavigate
}) {
  const matches = [{
    id: 1,
    league: 'UEFA CHAMPIONS LEAGUE',
    home: 'Man City',
    away: 'Real Madrid',
    homeScore: 2,
    awayScore: 1,
    minute: 67,
    isLive: true,
    isDerby: true
  }, {
    id: 2,
    league: 'PREMIER LEAGUE',
    home: 'Arsenal',
    away: 'Liverpool',
    ko: '20:45',
    isLive: false
  }, {
    id: 3,
    league: 'LIGUE 1',
    home: 'PSG',
    away: 'Monaco',
    homeScore: 1,
    awayScore: 1,
    minute: 45,
    isLive: true
  }, {
    id: 4,
    league: 'LA LIGA',
    home: 'Barça',
    away: 'Atlético',
    ko: '21:00',
    isLive: false
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      paddingBottom: 16
    }
  }, /*#__PURE__*/React.createElement(AppBar, {
    title: "RIVALA",
    coins: "4,820",
    right: /*#__PURE__*/React.createElement("div", {
      style: {
        width: 34,
        height: 34,
        borderRadius: '50%',
        background: '#0D1924',
        border: '1px solid rgba(255,255,255,0.1)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center'
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        fontFamily: 'Space Grotesk',
        fontSize: 14,
        fontWeight: 700,
        color: C.primary
      }
    }, "K"))
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      margin: '12px 16px 0',
      padding: '10px 14px',
      background: 'rgba(20,231,184,0.06)',
      border: '1px solid rgba(20,231,184,0.15)',
      borderRadius: 14,
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 18
    }
  }, "\uD83C\uDDF2\uD83C\uDDE6"), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 11,
      fontWeight: 800,
      color: C.primary,
      letterSpacing: 1
    }
  }, "COUNTRY WAR \xB7 MENA"), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      color: C.muted,
      marginTop: 2
    }
  }, "Maroc #3 \xB7 12,450 coins")), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 11,
      fontWeight: 700,
      color: C.warn
    }
  }, "48h left")), /*#__PURE__*/React.createElement(SectionHeader, {
    label: "LIVE NOW",
    badge: 2
  }), matches.filter(m => m.isLive).map(m => /*#__PURE__*/React.createElement(MatchCard, {
    key: m.id,
    match: m,
    onTap: () => onNavigate('predict', m)
  })), /*#__PURE__*/React.createElement(SectionHeader, {
    label: "UPCOMING"
  }), matches.filter(m => !m.isLive).map(m => /*#__PURE__*/React.createElement(MatchCard, {
    key: m.id,
    match: m,
    onTap: () => onNavigate('predict', m)
  })), /*#__PURE__*/React.createElement(SectionHeader, {
    label: "TOP TIPSTERS",
    trailing: "SEE ALL \u2192",
    onTrailing: () => onNavigate('tipsters')
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 10,
      paddingLeft: 16,
      overflowX: 'auto',
      paddingBottom: 4
    }
  }, ['KHALID', 'OMAR_FC', 'SIMO97', 'FOOT_MA'].map((name, i) => /*#__PURE__*/React.createElement(MiniTipsterCard, {
    key: name,
    name: name,
    wr: [74, 68, 71, 65][i],
    flag: ['🇲🇦', '🇸🇦', '🇩🇿', '🇫🇷'][i]
  }))));
}
function SectionHeader({
  label,
  badge,
  trailing,
  onTrailing
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '14px 20px 8px',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 12,
      fontWeight: 800,
      letterSpacing: 1.5,
      color: C.fg,
      textTransform: 'uppercase'
    }
  }, label), badge && /*#__PURE__*/React.createElement("div", {
    style: {
      background: C.loss,
      color: '#fff',
      borderRadius: 4,
      padding: '1px 6px',
      fontFamily: 'JetBrains Mono',
      fontSize: 9,
      fontWeight: 700
    }
  }, badge, " LIVE")), trailing && /*#__PURE__*/React.createElement("span", {
    onClick: onTrailing,
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      fontWeight: 700,
      color: C.primary,
      cursor: 'pointer',
      letterSpacing: 0.5
    }
  }, trailing));
}
function MatchCard({
  match,
  onTap
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      margin: '0 16px 10px',
      cursor: 'pointer'
    },
    onClick: onTap
  }, /*#__PURE__*/React.createElement("div", {
    className: match.isLive ? 'live-border' : '',
    style: {
      borderRadius: 20,
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      background: match.isLive ? 'rgba(7,16,24,0.8)' : 'rgba(7,16,24,0.6)',
      backdropFilter: 'blur(5px)',
      WebkitBackdropFilter: 'blur(5px)',
      border: match.isLive ? 'none' : '1px solid rgba(255,255,255,0.05)',
      borderRadius: 20,
      boxShadow: match.isLive ? '0 0 15px rgba(20,231,184,0.08)' : 'none'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '7px 14px',
      display: 'flex',
      alignItems: 'center',
      gap: 8,
      background: match.isLive ? 'rgba(20,231,184,0.07)' : 'rgba(255,255,255,0.02)',
      borderBottom: '1px solid rgba(255,255,255,0.05)'
    }
  }, match.isLive && /*#__PURE__*/React.createElement(LiveBadge, null), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 10,
      fontWeight: 900,
      letterSpacing: 1.5,
      color: match.isLive ? C.primary : 'rgba(255,255,255,0.2)',
      textTransform: 'uppercase'
    }
  }, match.league), match.isDerby && /*#__PURE__*/React.createElement("span", {
    style: {
      marginLeft: 'auto',
      color: C.warn,
      fontSize: 9,
      fontWeight: 900,
      letterSpacing: 1
    }
  }, "\uD83D\uDD25 DERBY")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      padding: '12px 16px',
      gap: 4
    }
  }, /*#__PURE__*/React.createElement(TeamSide, {
    name: match.home,
    align: "left"
  }), /*#__PURE__*/React.createElement(ScoreCenter, {
    match: match
  }), /*#__PURE__*/React.createElement(TeamSide, {
    name: match.away,
    align: "right"
  })))));
}
function TeamSide({
  name,
  align
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      display: 'flex',
      flexDirection: 'column',
      alignItems: align === 'left' ? 'flex-start' : 'flex-end',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 42,
      height: 42,
      borderRadius: '50%',
      background: 'rgba(0,0,0,0.4)',
      border: '1px solid rgba(255,255,255,0.08)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 18
    }
  }, "\u26BD"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 11,
      fontWeight: 800,
      color: '#fff',
      textAlign: align === 'left' ? 'left' : 'right',
      maxWidth: 80,
      overflow: 'hidden',
      textOverflow: 'ellipsis',
      whiteSpace: 'nowrap'
    }
  }, name));
}
function ScoreCenter({
  match
}) {
  if (!match.isLive && !match.isFinished) {
    return /*#__PURE__*/React.createElement("div", {
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 2,
        padding: '0 12px'
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        fontFamily: 'JetBrains Mono',
        fontSize: 11,
        fontWeight: 700,
        color: 'rgba(255,255,255,0.3)'
      }
    }, match.ko));
  }
  return /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 2,
      padding: '0 12px'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 28,
      fontWeight: 900,
      color: '#fff'
    }
  }, match.homeScore), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 22,
      fontWeight: 700,
      color: 'rgba(255,255,255,0.2)'
    }
  }, ":"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 28,
      fontWeight: 900,
      color: '#fff'
    }
  }, match.awayScore)), match.isLive && /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: 700,
      color: C.muted
    }
  }, match.minute, "'"));
}
function MiniTipsterCard({
  name,
  wr,
  flag
}) {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      flexShrink: 0,
      width: 100,
      background: 'rgba(7,16,24,0.8)',
      borderRadius: 16,
      border: '1px solid rgba(255,255,255,0.07)',
      padding: '12px 10px',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 38,
      height: 38,
      borderRadius: '50%',
      background: '#0D1924',
      border: '1px solid rgba(212,175,55,0.3)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'Space Grotesk',
      fontSize: 14,
      fontWeight: 700,
      color: C.fg
    }
  }, name[0]), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 10,
      fontWeight: 700,
      color: C.fg,
      letterSpacing: 0.3
    }
  }, flag, " ", name), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 13,
      fontWeight: 700,
      color: C.profit
    }
  }, wr, "%"));
}

// ─── TIPSTERS SCREEN ──────────────────────────────────────────────────────
function TipstersScreen({
  onNavigate
}) {
  const [filter, setFilter] = React.useState('ALL');
  const filters = ['ALL', 'TOP PICKS', 'FOLLOWING', 'NEW'];
  const tipsters = [{
    name: 'KHALID_PICKS',
    flag: '🇲🇦',
    wr: '74%',
    picks: 312,
    streak: 9,
    verified: true,
    form: 'WWWLWDWW--'
  }, {
    name: 'OMAR_FC',
    flag: '🇸🇦',
    wr: '68%',
    picks: 198,
    streak: 4,
    verified: false,
    form: 'WWLDWWL---'
  }, {
    name: 'SIMO97',
    flag: '🇩🇿',
    wr: '71%',
    picks: 256,
    streak: 6,
    verified: true,
    form: 'WWWWDWWW--'
  }, {
    name: 'FOOT_MA',
    flag: '🇫🇷',
    wr: '65%',
    picks: 134,
    streak: 2,
    verified: false,
    form: 'WLWWLW----'
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      paddingBottom: 16
    }
  }, /*#__PURE__*/React.createElement(AppBar, {
    title: "TIPSTERS"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 8,
      padding: '10px 16px',
      overflowX: 'auto'
    }
  }, filters.map(f => /*#__PURE__*/React.createElement("div", {
    key: f,
    onClick: () => setFilter(f),
    style: {
      flexShrink: 0,
      padding: '6px 14px',
      borderRadius: 999,
      cursor: 'pointer',
      background: filter === f ? 'rgba(20,231,184,0.12)' : 'rgba(7,16,24,0.6)',
      border: `1px solid ${filter === f ? 'rgba(20,231,184,0.3)' : 'rgba(255,255,255,0.07)'}`,
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      fontWeight: 700,
      letterSpacing: 0.5,
      color: filter === f ? C.primary : C.muted
    }
  }, f))), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 16px',
      display: 'flex',
      flexDirection: 'column',
      gap: 10
    }
  }, tipsters.map(t => /*#__PURE__*/React.createElement(TipsterCard, {
    key: t.name,
    tipster: t,
    onTap: () => onNavigate('tipster_profile', t)
  }))));
}
function TipsterCard({
  tipster,
  onTap
}) {
  const isElite = tipster.verified;
  return /*#__PURE__*/React.createElement("div", {
    onClick: onTap,
    style: {
      background: 'rgba(7,16,24,0.75)',
      backdropFilter: 'blur(12px)',
      WebkitBackdropFilter: 'blur(12px)',
      borderRadius: 20,
      padding: 16,
      cursor: 'pointer',
      border: `1px solid ${isElite ? 'rgba(212,175,55,0.5)' : 'rgba(255,255,255,0.07)'}`,
      backgroundImage: 'linear-gradient(135deg,rgba(255,255,255,0.04) 0%,transparent 30%)',
      boxShadow: isElite ? '0 0 24px rgba(212,175,55,0.1), 0 4px 16px rgba(0,0,0,0.28)' : '0 4px 16px rgba(0,0,0,0.25)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 12,
      alignItems: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 50,
      height: 50,
      borderRadius: '50%',
      background: '#0D1924',
      flexShrink: 0,
      border: `${isElite ? 2 : 1.5}px solid ${isElite ? C.divElite : 'rgba(255,255,255,0.12)'}`,
      boxShadow: isElite ? '0 0 12px rgba(212,175,55,0.25)' : 'none',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontFamily: 'Space Grotesk',
      fontSize: 18,
      fontWeight: 700,
      color: C.fg
    }
  }, tipster.name[0]), /*#__PURE__*/React.createElement("div", {
    style: {
      flex: 1,
      minWidth: 0
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 14,
      fontWeight: 700,
      color: C.fg,
      letterSpacing: 0.3,
      overflow: 'hidden',
      textOverflow: 'ellipsis',
      whiteSpace: 'nowrap'
    }
  }, tipster.name), tipster.verified && /*#__PURE__*/React.createElement("span", {
    style: {
      padding: '2px 5px',
      background: 'rgba(212,175,55,0.15)',
      border: '1px solid rgba(212,175,55,0.4)',
      borderRadius: 4,
      fontFamily: 'JetBrains Mono',
      fontSize: 7,
      fontWeight: 900,
      color: C.divElite,
      letterSpacing: 0.8,
      whiteSpace: 'nowrap'
    }
  }, "VERIFIED")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 6,
      marginTop: 4
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 11
    }
  }, tipster.flag), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 9,
      fontWeight: 700,
      color: C.muted,
      letterSpacing: 1
    }
  }, "TIPSTER"))), /*#__PURE__*/React.createElement("button", {
    style: {
      padding: '7px 14px',
      background: C.primary,
      color: '#000',
      borderRadius: 8,
      fontFamily: 'Inter',
      fontSize: 11,
      fontWeight: 600,
      border: 'none',
      cursor: 'pointer',
      flexShrink: 0
    }
  }, "FOLLOW")), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      background: 'rgba(255,255,255,0.03)',
      border: '1px solid rgba(255,255,255,0.04)',
      borderRadius: 10,
      padding: '10px 4px',
      margin: '12px 0 10px',
      justifyContent: 'space-evenly'
    }
  }, /*#__PURE__*/React.createElement(StatPill, {
    label: "WIN RATE",
    value: tipster.wr,
    color: C.profit
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 1,
      background: 'rgba(255,255,255,0.06)'
    }
  }), /*#__PURE__*/React.createElement(StatPill, {
    label: "PICKS",
    value: tipster.picks,
    color: C.fg
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      width: 1,
      background: 'rgba(255,255,255,0.06)'
    }
  }), /*#__PURE__*/React.createElement(StatPill, {
    label: "STREAK",
    value: tipster.streak,
    color: C.warn
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 8
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 8,
      fontWeight: 900,
      color: C.muted,
      letterSpacing: 1.5
    }
  }, "FORM"), tipster.form.split('').slice(0, 10).map((c, i) => /*#__PURE__*/React.createElement("span", {
    key: i,
    style: {
      fontFamily: 'JetBrains Mono',
      fontWeight: 700,
      fontSize: 13,
      color: {
        W: C.profit,
        L: C.loss,
        D: C.warn,
        '-': C.muted
      }[c] || C.muted
    }
  }, c))));
}

// ─── LEADERBOARD SCREEN ───────────────────────────────────────────────────
function LeaderboardScreen() {
  const rows = [{
    rank: 1,
    name: 'KHALID_PICKS',
    flag: '🇲🇦',
    coins: 42800,
    div: 'elite',
    wr: '74%'
  }, {
    rank: 2,
    name: 'SIMO97',
    flag: '🇩🇿',
    coins: 38200,
    div: 'ultra',
    wr: '71%'
  }, {
    rank: 3,
    name: 'OMAR_FC',
    flag: '🇸🇦',
    coins: 31500,
    div: 'captain',
    wr: '68%'
  }, {
    rank: 4,
    name: 'FOOT_MA',
    flag: '🇫🇷',
    coins: 28000,
    div: 'captain',
    wr: '65%'
  }, {
    rank: 5,
    name: 'AMINE_BET',
    flag: '🇲🇦',
    coins: 24400,
    div: 'starter',
    wr: '62%'
  }, {
    rank: 6,
    name: 'YOUSSEF_G',
    flag: '🇹🇳',
    coins: 19800,
    div: 'starter',
    wr: '59%'
  }, {
    rank: 7,
    name: 'ME',
    flag: '🇲🇦',
    coins: 4820,
    div: 'rookie',
    wr: '48%',
    isMe: true
  }];
  return /*#__PURE__*/React.createElement("div", {
    style: {
      paddingBottom: 16
    }
  }, /*#__PURE__*/React.createElement(AppBar, {
    title: "LEADERBOARD"
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '16px 16px 8px',
      display: 'flex',
      alignItems: 'flex-end',
      justifyContent: 'center',
      gap: 8
    }
  }, [rows[1], rows[0], rows[2]].map((r, i) => {
    const heights = [100, 130, 90];
    const medals = ['🥈', '🥇', '🥉'];
    return /*#__PURE__*/React.createElement("div", {
      key: r.rank,
      style: {
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 6,
        flex: 1
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        fontSize: 11
      }
    }, r.flag), /*#__PURE__*/React.createElement("span", {
      style: {
        fontFamily: 'Space Grotesk',
        fontSize: 10,
        fontWeight: 700,
        color: C.fg
      }
    }, r.name.split('_')[0]), /*#__PURE__*/React.createElement("span", {
      style: {
        fontSize: 18
      }
    }, medals[i]), /*#__PURE__*/React.createElement("div", {
      style: {
        width: '100%',
        background: i === 1 ? 'rgba(212,175,55,0.15)' : 'rgba(7,16,24,0.6)',
        border: `1px solid ${i === 1 ? 'rgba(212,175,55,0.3)' : 'rgba(255,255,255,0.07)'}`,
        borderRadius: '8px 8px 0 0',
        height: heights[i],
        display: 'flex',
        alignItems: 'flex-end',
        justifyContent: 'center',
        paddingBottom: 6
      }
    }, /*#__PURE__*/React.createElement("span", {
      style: {
        fontFamily: 'JetBrains Mono',
        fontSize: 10,
        fontWeight: 700,
        color: i === 1 ? C.divElite : C.muted
      }
    }, "#", [2, 1, 3][i])));
  })), /*#__PURE__*/React.createElement("div", {
    style: {
      padding: '0 16px',
      display: 'flex',
      flexDirection: 'column',
      gap: 6
    }
  }, rows.slice(3).map(r => /*#__PURE__*/React.createElement("div", {
    key: r.rank,
    style: {
      display: 'flex',
      alignItems: 'center',
      gap: 10,
      padding: '10px 14px',
      borderRadius: 14,
      background: r.isMe ? 'rgba(20,231,184,0.06)' : 'rgba(7,16,24,0.5)',
      border: r.isMe ? '1px solid rgba(20,231,184,0.2)' : '1px solid rgba(255,255,255,0.05)'
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: 700,
      color: C.muted,
      width: 20,
      textAlign: 'center'
    }
  }, "#", r.rank), /*#__PURE__*/React.createElement(DivisionBadge, {
    division: r.div,
    size: 18
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 12
    }
  }, r.flag), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 12,
      fontWeight: 700,
      color: r.isMe ? C.primary : C.fg,
      flex: 1
    }
  }, r.name), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: 700,
      color: C.primary
    }
  }, r.coins.toLocaleString())))), /*#__PURE__*/React.createElement("div", {
    style: {
      margin: '10px 16px 0',
      padding: '10px 14px',
      borderRadius: 14,
      background: 'rgba(20,231,184,0.08)',
      border: '1px solid rgba(20,231,184,0.2)',
      display: 'flex',
      alignItems: 'center',
      gap: 10
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: 700,
      color: C.primary
    }
  }, "YOUR RANK"), /*#__PURE__*/React.createElement("span", {
    style: {
      flex: 1
    }
  }), /*#__PURE__*/React.createElement(DivisionBadge, {
    division: "rookie",
    size: 18,
    showLabel: true
  }), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 13,
      fontWeight: 700,
      color: C.primary
    }
  }, "4,820")));
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────
function ProfileScreen() {
  return /*#__PURE__*/React.createElement("div", {
    style: {
      paddingBottom: 16
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      padding: '20px 20px 0',
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement(FieldPatternBg, null), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'absolute',
      top: 0,
      left: '50%',
      transform: 'translateX(-50%)',
      width: 300,
      height: 200,
      borderRadius: '50%',
      background: 'radial-gradient(ellipse,rgba(20,231,184,0.06) 0%,transparent 70%)',
      filter: 'blur(40px)',
      pointerEvents: 'none'
    }
  }), /*#__PURE__*/React.createElement("div", {
    style: {
      position: 'relative',
      display: 'flex',
      flexDirection: 'column',
      alignItems: 'center',
      gap: 10,
      paddingBottom: 20
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      width: 80,
      height: 80,
      borderRadius: '50%',
      background: '#0D1924',
      border: '2px solid rgba(20,231,184,0.4)',
      boxShadow: '0 0 20px rgba(20,231,184,0.2)',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      fontSize: 32,
      fontFamily: 'Space Grotesk',
      fontWeight: 700,
      color: C.primary
    }
  }, "K"), /*#__PURE__*/React.createElement("div", {
    style: {
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 20,
      fontWeight: 800,
      color: C.fg
    }
  }, "KHALID_MA"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      gap: 8,
      marginTop: 4
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontSize: 14
    }
  }, "\uD83C\uDDF2\uD83C\uDDE6"), /*#__PURE__*/React.createElement(DivisionBadge, {
    division: "elite",
    size: 18,
    showLabel: true
  }))), /*#__PURE__*/React.createElement("div", {
    style: {
      width: '100%',
      background: 'rgba(7,16,24,0.6)',
      borderRadius: 12,
      padding: '10px 14px',
      border: '1px solid rgba(255,255,255,0.07)'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      justifyContent: 'space-between',
      marginBottom: 6
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      fontWeight: 700,
      color: C.muted
    }
  }, "2,400 XP TO LEGEND"), /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 10,
      fontWeight: 700,
      color: C.divElite
    }
  }, "ELITE")), /*#__PURE__*/React.createElement("div", {
    style: {
      height: 6,
      background: 'rgba(255,255,255,0.06)',
      borderRadius: 3,
      overflow: 'hidden'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      height: '100%',
      width: '72%',
      background: `linear-gradient(90deg,${C.divElite},rgba(212,175,55,0.6))`,
      borderRadius: 3
    }
  }))))), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'grid',
      gridTemplateColumns: 'repeat(3,1fr)',
      gap: 8,
      padding: '0 16px 12px'
    }
  }, [{
    l: 'WIN RATE',
    v: '68%',
    c: C.profit
  }, {
    l: 'TOTAL PICKS',
    v: '247',
    c: C.fg
  }, {
    l: 'COINS',
    v: '4,820',
    c: C.primary
  }].map(s => /*#__PURE__*/React.createElement("div", {
    key: s.l,
    style: {
      background: 'rgba(7,16,24,0.72)',
      border: '1px solid rgba(255,255,255,0.07)',
      borderRadius: 14,
      padding: '12px 10px',
      textAlign: 'center'
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 9,
      fontWeight: 700,
      color: C.muted,
      letterSpacing: 1,
      marginBottom: 6,
      textTransform: 'uppercase'
    }
  }, s.l), /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 20,
      fontWeight: 700,
      color: s.c
    }
  }, s.v)))), /*#__PURE__*/React.createElement("div", {
    style: {
      margin: '0 16px',
      padding: '12px 14px',
      background: 'rgba(7,16,24,0.6)',
      border: '1px solid rgba(255,255,255,0.07)',
      borderRadius: 14
    }
  }, /*#__PURE__*/React.createElement("div", {
    style: {
      fontFamily: 'Space Grotesk',
      fontSize: 11,
      fontWeight: 800,
      letterSpacing: 1.5,
      color: C.fg,
      marginBottom: 10,
      textTransform: 'uppercase'
    }
  }, "Recent Form"), /*#__PURE__*/React.createElement("div", {
    style: {
      display: 'flex',
      gap: 5
    }
  }, ['W', 'W', 'L', 'W', 'D', 'W', 'W', '-'].map((c, i) => /*#__PURE__*/React.createElement("div", {
    key: i,
    style: {
      width: 28,
      height: 28,
      borderRadius: 6,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: {
        W: 'rgba(24,200,102,0.15)',
        L: 'rgba(217,54,54,0.15)',
        D: 'rgba(245,165,36,0.15)',
        '-': 'rgba(255,255,255,0.04)'
      }[c],
      border: `1px solid ${{
        W: 'rgba(24,200,102,0.3)',
        L: 'rgba(217,54,54,0.3)',
        D: 'rgba(245,165,36,0.3)',
        '-': 'rgba(255,255,255,0.06)'
      }[c]}`
    }
  }, /*#__PURE__*/React.createElement("span", {
    style: {
      fontFamily: 'JetBrains Mono',
      fontSize: 12,
      fontWeight: 700,
      color: {
        W: C.profit,
        L: C.loss,
        D: C.warn,
        '-': C.muted
      }[c]
    }
  }, c))))));
}

// ─── APP ROOT ─────────────────────────────────────────────────────────────
function App() {
  const saved = (() => {
    try {
      return JSON.parse(localStorage.getItem('rivala_ds_state') || '{}');
    } catch {
      return {};
    }
  })();
  const [tab, setTab] = React.useState(saved.tab ?? 0);
  const [modal, setModal] = React.useState(null);
  const handleTab = t => {
    setTab(t);
    localStorage.setItem('rivala_ds_state', JSON.stringify({
      tab: t
    }));
  };
  const navigate = (screen, data) => {
    setModal({
      screen,
      data
    });
  };
  const screens = {
    0: /*#__PURE__*/React.createElement(HomeScreen, {
      onNavigate: navigate
    }),
    1: /*#__PURE__*/React.createElement(TipstersScreen, {
      onNavigate: navigate
    }),
    2: /*#__PURE__*/React.createElement(LeaderboardScreen, null),
    3: /*#__PURE__*/React.createElement("div", {
      style: {
        padding: 40,
        textAlign: 'center',
        color: C.muted,
        fontFamily: 'Inter'
      }
    }, "Chat \u2014 coming soon"),
    4: /*#__PURE__*/React.createElement(ProfileScreen, null)
  };
  return /*#__PURE__*/React.createElement(PhoneFrame, {
    activeTab: tab,
    onTabChange: handleTab,
    hasLive: true
  }, screens[tab] || screens[0]);
}
})(); } catch (e) { __ds_ns.__errors.push({ path: "ui_kits/mobile_app/screens.jsx", error: String((e && e.message) || e) }); }

})();
