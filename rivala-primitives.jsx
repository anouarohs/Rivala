
const { useState, useEffect, useRef } = React;

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const T = {
  bg:      '#050E12',
  s2:      '#071018',
  s3:      '#0D1924',
  hover:   '#15242F',
  border:  '#1A2A37',
  fg:      '#E6EAEE',
  fg2:     '#D4DAE1',
  muted:   '#8B95A1',
  primary: '#14E7B8',
  accent:  '#1FD5FF',
  purple:  '#A46EF0',
  profit:  '#18C866',
  loss:    '#D93636',
  warn:    '#F5A524',
  div: {
    rookie:  '#78848F',
    starter: '#3B82F6',
    captain: '#10B981',
    ultra:   '#7C3AED',
    elite:   '#D4AF37',
    legend:  '#BE123C',
    icon:    '#E5E4E2',
  },
};

// ─── MOCK DATA ────────────────────────────────────────────────────────────────
const MATCHES = [
  { id:1, home:'Wydad AC',  away:'Raja CA',    homeColor:'#D93636', awayColor:'#18C866', status:'live',     minute:67, homeScore:1, awayScore:1, competition:'BOTOLA PRO', predictions:1842 },
  { id:2, home:'Al-Ahly',   away:'Zamalek',    homeColor:'#D93636', awayColor:'#8B95A1', status:'live',     minute:34, homeScore:0, awayScore:1, competition:'EGYPT CL',   predictions:3201 },
  { id:3, home:'Maroc',     away:'Algérie',    homeColor:'#D93636', awayColor:'#1FD5FF', status:'upcoming', time:'Dem. 20:00',                   competition:'CAN 2026',   predictions:5647 },
  { id:4, home:'PSG',       away:'OM',         homeColor:'#3B82F6', awayColor:'#1A4FBA', status:'upcoming', time:'21:00',                         competition:'LIGUE 1',    predictions:2893 },
  { id:5, home:'Al Hilal',  away:'Al Nassr',   homeColor:'#1FD5FF', awayColor:'#F5A524', status:'settled',              homeScore:3, awayScore:1, competition:'SPL',         predictions:988  },
];

const TIPSTERS = [
  { id:1, name:'AtlasLion93',    handle:'@atlaslion93',    division:'legend',  role:'tipster',  winRate:82, streak:20, picks:3421, followers:'12.1K' },
  { id:2, name:'KingPredik',     handle:'@kingpredik',     division:'elite',   role:'tipster',  winRate:78, streak:12, picks:1204, followers:'4.2K'  },
  { id:3, name:'MaghrebAnalyst', handle:'@maghrebanalyst', division:'ultra',   role:'verified', winRate:65, streak:5,  picks:892,  followers:'1.8K'  },
  { id:4, name:'FootballGuru',   handle:'@fg_arena',       division:'captain', role:'premium',  winRate:71, streak:8,  picks:543,  followers:'890'   },
];

// ─── FOOTBALL FIELD PATTERN ───────────────────────────────────────────────────
function FieldPattern() {
  const hex = `<svg xmlns='http://www.w3.org/2000/svg' width='60' height='52'>
    <polygon points='30,2 58,17 58,35 30,50 2,35 2,17'
      fill='none' stroke='%2314E7B8' stroke-width='0.6'/>
  </svg>`;
  return (
    <div style={{
      position:'absolute', inset:0, pointerEvents:'none',
      backgroundImage:`url("data:image/svg+xml,${hex}")`,
      backgroundRepeat:'repeat',
      opacity:0.03,
      zIndex:0,
    }} />
  );
}

// ─── ARENA CARD ───────────────────────────────────────────────────────────────
function ArenaCard({ children, level='standard', glow, style, onClick, padding=20, animate=true }) {
  const rMap  = { subtle:16, standard:20, heavy:24 };
  const aMap  = { subtle:0.55, standard:0.72, heavy:0.90 };
  const blMap = { subtle:12,  standard:12,  heavy:20  };
  const r  = rMap[level]  ?? 20;
  const al = aMap[level]  ?? 0.72;
  const bl = blMap[level] ?? 12;

  const hexR = parseInt(T.s2.slice(1,3),16);
  const hexG = parseInt(T.s2.slice(3,5),16);
  const hexB = parseInt(T.s2.slice(5,7),16);

  return (
    <div onClick={onClick} style={{
      position:'relative',
      borderRadius:r,
      backdropFilter:`blur(${bl}px)`,
      WebkitBackdropFilter:`blur(${bl}px)`,
      background:`rgba(${hexR},${hexG},${hexB},${al})`,
      backgroundImage:'linear-gradient(135deg,rgba(255,255,255,0.04) 0%,transparent 30%,transparent 100%)',
      border:'1px solid rgba(255,255,255,0.07)',
      boxShadow:[
        glow ? `0 0 28px -6px ${glow}` : null,
        '0 4px 20px rgba(0,0,0,0.3)',
      ].filter(Boolean).join(', '),
      padding,
      cursor: onClick ? 'pointer' : 'default',
      animation: animate ? 'fadeSlideUp 0.35s ease-out both' : 'none',
      ...style,
    }}>
      {children}
    </div>
  );
}

// ─── ARENA BUTTON ─────────────────────────────────────────────────────────────
function ArenaButton({ children, variant='primary', onClick, disabled, loading, style }) {
  const vMap = {
    primary:     { background:T.primary,               color:T.bg,  border:'none'                                  },
    ghost:       { background:'transparent',            color:T.primary, border:`1px solid rgba(20,231,184,0.35)` },
    secondary:   { background:T.s3,                    color:T.fg,  border:'1px solid rgba(255,255,255,0.08)'     },
    destructive: { background:T.loss,                   color:'#fff', border:'none'                                 },
  };
  const v = vMap[variant] ?? vMap.primary;
  return (
    <button onClick={onClick} disabled={disabled||loading} style={{
      display:'flex', alignItems:'center', justifyContent:'center', gap:8,
      width:'100%', padding:'14px 20px', borderRadius:12,
      fontSize:15, fontFamily:'Inter', fontWeight:700,
      cursor:(disabled||loading)?'not-allowed':'pointer',
      opacity:(disabled&&!loading)?0.45:1,
      transition:'opacity 0.15s, transform 0.1s',
      ...v, ...style,
    }}>
      {loading ? <SpinnerIcon /> : children}
    </button>
  );
}

function SpinnerIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" style={{animation:'spin 0.8s linear infinite'}}>
      <path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83"/>
    </svg>
  );
}

// ─── COIN CHIP ────────────────────────────────────────────────────────────────
function CoinChip({ balance=2450 }) {
  const display = balance >= 1000 ? `${(balance/1000).toFixed(1)}K` : `${balance}`;
  return (
    <div style={{
      display:'flex', alignItems:'center', gap:5,
      padding:'6px 10px', borderRadius:20,
      backdropFilter:'blur(8px)',
      background:'rgba(7,16,24,0.8)',
      border:`1px solid rgba(245,165,36,0.4)`,
      cursor:'pointer',
    }}>
      <BoltIcon />
      <span style={{ color:T.warn, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13 }}>{display}</span>
    </div>
  );
}

// ─── DIVISION BADGE ───────────────────────────────────────────────────────────
function DivisionBadge({ division='captain', size='sm', showLabel=false }) {
  const color  = T.div[division] ?? T.div.rookie;
  const abbrev = { rookie:'RKE', starter:'STR', captain:'CPT', ultra:'ULT', elite:'ELT', legend:'LGD', icon:'ICN' };
  const szMap  = { xs:9, sm:11, md:13 };
  return (
    <span style={{
      display:'inline-flex', alignItems:'center', gap:3,
      padding: showLabel ? '2px 7px' : '2px 5px',
      borderRadius:6,
      background:`${color}1A`, border:`1px solid ${color}44`,
      color, fontFamily:'JetBrains Mono', fontWeight:700,
      fontSize:szMap[size]??11, letterSpacing:0.5,
    }}>
      {showLabel ? division.toUpperCase() : abbrev[division]}
    </span>
  );
}

// ─── RIVALA AVATAR ────────────────────────────────────────────────────────────
function RivalaAvatar({ seed='user', division='captain', size=40 }) {
  const divColor = T.div[division] ?? T.div.rookie;
  const hue = [...seed].reduce((a,c) => a + c.charCodeAt(0), 0) % 360;
  return (
    <div style={{ position:'relative', width:size, height:size, flexShrink:0 }}>
      <div style={{
        position:'absolute', inset:-2, borderRadius:'50%',
        border:`2px solid ${divColor}`,
        boxShadow:`0 0 10px ${divColor}44`,
      }} />
      <div style={{
        width:size, height:size, borderRadius:'50%',
        background:`hsl(${hue},50%,22%)`,
        display:'flex', alignItems:'center', justifyContent:'center',
        color:`hsl(${hue},60%,72%)`,
        fontFamily:'Space Grotesk', fontWeight:700, fontSize:size*0.38,
      }}>
        {seed[0]?.toUpperCase() ?? 'R'}
      </div>
    </div>
  );
}

// ─── SECTION HEADER ───────────────────────────────────────────────────────────
function SectionHeader({ title, onAction, actionLabel='Voir tout' }) {
  return (
    <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between', marginBottom:12 }}>
      <span style={{
        fontFamily:'Space Grotesk', fontWeight:700, fontSize:13,
        color:T.fg2, letterSpacing:1.6, textTransform:'uppercase',
      }}>{title}</span>
      {onAction && (
        <button onClick={onAction} style={{
          background:'none', border:'none', cursor:'pointer',
          color:T.primary, fontFamily:'Inter', fontWeight:500, fontSize:13,
        }}>{actionLabel}</button>
      )}
    </div>
  );
}

// ─── TEAM CREST (placeholder) ─────────────────────────────────────────────────
function TeamCrest({ name, color='#14E7B8', size=32 }) {
  return (
    <div style={{
      width:size, height:size, borderRadius:size*0.25, flexShrink:0,
      background:`${color}1A`, border:`1.5px solid ${color}44`,
      display:'flex', alignItems:'center', justifyContent:'center',
      color, fontFamily:'Space Grotesk', fontWeight:700, fontSize:size*0.32,
      margin:'0 auto',
    }}>
      {name?.substring(0,2).toUpperCase()}
    </div>
  );
}

// ─── MATCH CARD ───────────────────────────────────────────────────────────────
function MatchCard({ match, onClick, compact=false }) {
  const isLive    = match.status === 'live';
  const isSettled = match.status === 'settled';

  return (
    <div onClick={onClick} style={{
      position:'relative', borderRadius:20, overflow:'hidden',
      cursor:'pointer', opacity:isSettled ? 0.7 : 1,
      minWidth: compact ? 170 : 210, flexShrink:0,
    }}>
      {/* Animated conic sweep for live */}
      {isLive && (
        <div style={{
          position:'absolute', inset:-2, borderRadius:22, zIndex:0,
          background:`conic-gradient(from 0deg,${T.primary},${T.accent},${T.purple},${T.primary})`,
          animation:'liveSweep 3s linear infinite',
        }} />
      )}
      <div style={{
        position:'relative', zIndex:1,
        margin: isLive ? 2 : 0,
        borderRadius:20,
        backdropFilter:'blur(12px)',
        WebkitBackdropFilter:'blur(12px)',
        background: isLive ? 'rgba(7,16,24,0.94)' : 'rgba(7,16,24,0.72)',
        border: isLive ? 'none' : '1px solid rgba(255,255,255,0.07)',
        padding:14,
      }}>
        {/* Status row */}
        <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between', marginBottom:10 }}>
          {isLive ? (
            <span style={{ display:'flex', alignItems:'center', gap:4, color:T.accent, fontFamily:'JetBrains Mono', fontSize:11, fontWeight:600 }}>
              <span style={{ width:6, height:6, borderRadius:'50%', background:T.accent, display:'inline-block', animation:'pulseOpacity 1.4s ease-in-out infinite' }} />
              {match.minute}'
            </span>
          ) : (
            <span style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:11 }}>{match.time ?? '—'}</span>
          )}
          <span style={{ color:T.muted, fontFamily:'Inter', fontSize:9, textTransform:'uppercase', letterSpacing:1 }}>{match.competition}</span>
        </div>

        {/* Teams + score */}
        <div style={{ display:'flex', alignItems:'center', gap:8 }}>
          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.homeColor} size={26} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:11, marginTop:4, whiteSpace:'nowrap', overflow:'hidden', textOverflow:'ellipsis' }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center', minWidth:44 }}>
            {(isLive||isSettled) ? (
              <div style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:20, color:T.fg, letterSpacing:1 }}>
                {match.homeScore}<span style={{ color:T.muted, fontSize:14 }}>:</span>{match.awayScore}
              </div>
            ) : (
              <div style={{ fontFamily:'JetBrains Mono', fontSize:12, color:T.muted }}>vs</div>
            )}
          </div>
          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.awayColor} size={26} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:11, marginTop:4, whiteSpace:'nowrap', overflow:'hidden', textOverflow:'ellipsis' }}>{match.away}</div>
          </div>
        </div>

        {/* Predictions */}
        <div style={{ marginTop:10, textAlign:'center' }}>
          <span style={{ color:T.muted, fontFamily:'Inter', fontSize:10 }}>
            <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:600 }}>{match.predictions.toLocaleString()}</span> prédictions
          </span>
        </div>
      </div>
    </div>
  );
}

// ─── SVG ICON HELPERS ─────────────────────────────────────────────────────────
const BoltIcon = () => (
  <svg width="13" height="13" viewBox="0 0 24 24" fill={T.warn}><path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z"/></svg>
);
const ChevronRight = ({ color=T.muted, size=16 }) => (
  <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth="2" strokeLinecap="round"><path d="m9 18 6-6-6-6"/></svg>
);
const SearchIcon = ({ color=T.muted }) => (
  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>
);
const BackIcon = ({ color=T.fg2 }) => (
  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth="2" strokeLinecap="round"><path d="m15 18-6-6 6-6"/></svg>
);
const SendIcon = ({ color=T.bg }) => (
  <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke={color} strokeWidth="2.5" strokeLinecap="round"><path d="m22 2-7 20-4-9-9-4 20-7z"/><path d="M22 2 11 13"/></svg>
);
const BellIcon = () => (
  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={T.fg2} strokeWidth="1.8" strokeLinecap="round">
    <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/>
    <path d="M13.73 21a2 2 0 0 1-3.46 0"/>
  </svg>
);
const SettingsIcon = () => (
  <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="1.8" strokeLinecap="round">
    <circle cx="12" cy="12" r="3"/>
    <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>
  </svg>
);

// ─── BOTTOM NAV ───────────────────────────────────────────────────────────────
function BottomNav({ currentTab, onTabChange, hasUnread=false, hasLive=false }) {
  const liveColor = '#FF4444';
  const tabs = [
    { id:0, label:'HOME',    Icon: () => <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg> },
    { id:1, label:'EXPLORE', Icon: () => <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg> },
    { id:3, label:'CHAT',    Icon: () => <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>, badge: hasUnread },
    { id:4, label:'PROFIL',  Icon: () => <svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg> },
  ];

  return (
    <div style={{
      position:'absolute', bottom:0, left:0, right:0, height:76,
      backdropFilter:'blur(25px)', WebkitBackdropFilter:'blur(25px)',
      background:'rgba(5,14,18,0.88)',
      borderTop:'0.5px solid rgba(255,255,255,0.05)',
      display:'flex', alignItems:'center', zIndex:100,
    }}>
      {[tabs[0], tabs[1]].map(t => (
        <NavTab key={t.id} tab={t} active={currentTab===t.id} onClick={() => onTabChange(t.id)} />
      ))}

      {/* Center goal-post button */}
      <div style={{ flex:'0 0 76px', display:'flex', flexDirection:'column', alignItems:'center', gap:3 }}>
        <div onClick={() => onTabChange(2)} style={{
          width:58, height:58, borderRadius:'50%',
          background:T.bg,
          border:`1.5px solid ${hasLive ? liveColor+'66' : T.primary+'44'}`,
          boxShadow:`0 0 20px -4px ${hasLive ? liveColor+'44' : T.primary+'33'}`,
          display:'flex', alignItems:'center', justifyContent:'center',
          cursor:'pointer', position:'relative',
          animation: hasLive ? 'pulseGlow 2s ease-in-out infinite' : 'none',
        }}>
          <svg width="26" height="26" viewBox="0 0 28 22" fill="none">
            <rect x="2" y="2" width="24" height="2.5" rx="1.25" fill={hasLive ? liveColor : T.primary}/>
            <rect x="2" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive ? liveColor : T.primary}/>
            <rect x="23.5" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive ? liveColor : T.primary}/>
            <rect x="4.5" y="4.5" width="19" height="1.5" rx="0.75" fill={hasLive ? liveColor+'66' : T.primary+'44'}/>
          </svg>
          {hasLive && (
            <div style={{
              position:'absolute', top:-5, right:-5,
              background:liveColor, borderRadius:5,
              padding:'1px 4px',
              fontFamily:'JetBrains Mono', fontWeight:900, fontSize:7,
              color:'#fff', letterSpacing:0.5,
            }}>LIVE</div>
          )}
        </div>
        <span style={{
          fontFamily:'Space Grotesk', fontWeight:900, fontSize:7.5,
          color: hasLive ? liveColor : T.primary, letterSpacing:2.5,
        }}>ARENA</span>
      </div>

      {[tabs[2], tabs[3]].map(t => (
        <NavTab key={t.id} tab={t} active={currentTab===t.id} onClick={() => onTabChange(t.id)} />
      ))}
    </div>
  );
}

function NavTab({ tab, active, onClick }) {
  const color = active ? T.primary : 'rgba(139,149,161,0.55)';
  return (
    <div onClick={onClick} style={{
      flex:'1 1 0', display:'flex', flexDirection:'column',
      alignItems:'center', justifyContent:'center', gap:4,
      cursor:'pointer', height:'100%', position:'relative',
    }}>
      {tab.badge && !active && (
        <div style={{
          position:'absolute', top:10, right:'calc(50% - 14px)',
          width:7, height:7, borderRadius:'50%',
          background:T.primary, border:`1.5px solid ${T.bg}`,
        }} />
      )}
      <div style={{ color }}><tab.Icon /></div>
      <span style={{
        fontFamily:'Space Grotesk', fontWeight: active ? 800 : 500,
        fontSize:7.5, color, letterSpacing:0.5,
      }}>{tab.label}</span>
    </div>
  );
}

// Export everything
Object.assign(window, {
  T, MATCHES, TIPSTERS,
  FieldPattern, ArenaCard, ArenaButton, CoinChip, DivisionBadge,
  RivalaAvatar, SectionHeader, TeamCrest, MatchCard, BottomNav,
  BoltIcon, ChevronRight, SearchIcon, BackIcon, SendIcon, BellIcon, SettingsIcon,
});
