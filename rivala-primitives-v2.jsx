
const { useState, useEffect, useRef } = React;

// ─── INJECT GLOBAL STYLES ─────────────────────────────────────────────────────
(function injectStyles() {
  const s = document.createElement('style');
  s.textContent = `
    *{ scrollbar-width:none; }
    *::-webkit-scrollbar{ display:none; }
    ::placeholder{ color:#8B95A1; opacity:1; }
    .rv-slider{
      -webkit-appearance:none; appearance:none;
      width:100%; height:5px; border-radius:3px;
      outline:none; cursor:pointer;
    }
    .rv-slider::-webkit-slider-thumb{
      -webkit-appearance:none; appearance:none;
      width:24px; height:24px; border-radius:50%;
      background:#14E7B8; cursor:pointer;
      box-shadow:0 0 16px rgba(20,231,184,0.7),0 0 0 4px rgba(20,231,184,0.15);
      transition:box-shadow 0.2s;
    }
    .rv-slider::-moz-range-thumb{
      width:24px; height:24px; border-radius:50%;
      background:#14E7B8; cursor:pointer; border:none;
      box-shadow:0 0 16px rgba(20,231,184,0.7);
    }
    button{ -webkit-tap-highlight-color:transparent; }
    @keyframes fadeSlideUp{ from{opacity:0;transform:translateY(7px)} to{opacity:1;transform:translateY(0)} }
    @keyframes sheetUp{ from{transform:translateY(100%);opacity:0} to{transform:translateY(0);opacity:1} }
    @keyframes liveSweep{ from{transform:rotate(0deg)} to{transform:rotate(360deg)} }
    @keyframes pulseOpacity{ 0%,100%{opacity:1} 50%{opacity:0.25} }
    @keyframes pulseGlow{ 0%,100%{box-shadow:0 0 22px -4px rgba(255,68,68,0.35)} 50%{box-shadow:0 0 36px -2px rgba(255,68,68,0.6)} }
    @keyframes flamePulse{ from{transform:scale(1)} to{transform:scale(1.25)} }
    @keyframes spin{ from{transform:rotate(0deg)} to{transform:rotate(360deg)} }
    @keyframes scoreGlow{ 0%,100%{text-shadow:0 0 12px rgba(20,231,184,0.3)} 50%{text-shadow:0 0 28px rgba(20,231,184,0.7),0 0 50px rgba(20,231,184,0.2)} }
    @keyframes coinPop{ 0%{transform:scale(1)} 50%{transform:scale(1.12)} 100%{transform:scale(1)} }
  `;
  document.head.appendChild(s);
})();

// ─── DESIGN TOKENS ────────────────────────────────────────────────────────────
const T = {
  bg:'#050E12', s2:'#071018', s3:'#0D1924', hover:'#15242F',
  border:'#1A2A37', fg:'#E6EAEE', fg2:'#D4DAE1', muted:'#8B95A1',
  primary:'#14E7B8', accent:'#1FD5FF', purple:'#A46EF0',
  profit:'#18C866', loss:'#D93636', warn:'#F5A524',
  div:{
    rookie:'#78848F', starter:'#3B82F6', captain:'#10B981',
    ultra:'#7C3AED', elite:'#D4AF37', legend:'#BE123C', icon:'#E5E4E2',
  },
};

// ─── MOCK DATA ────────────────────────────────────────────────────────────────
const MATCHES = [
  { id:1, home:'Wydad AC', away:'Raja CA',   hc:'#DC2626', ac:'#16A34A', status:'live',     min:67, hs:1, as:1, comp:'BOTOLA PRO', preds:1842, odds:{h:1.85,d:3.20,a:4.40} },
  { id:2, home:'Al-Ahly',  away:'Zamalek',   hc:'#DC2626', ac:'#9CA3AF', status:'live',     min:34, hs:0, as:1, comp:'EGYPT CL',   preds:3201, odds:{h:1.65,d:3.40,a:5.20} },
  { id:3, home:'Maroc',    away:'Algérie',   hc:'#DC2626', ac:'#2563EB', status:'upcoming', time:'Dem. 20:00',   comp:'CAN 2026',  preds:5647, odds:{h:2.10,d:3.10,a:3.40} },
  { id:4, home:'PSG',      away:'OM',        hc:'#1D4ED8', ac:'#2563EB', status:'upcoming', time:'21:00',        comp:'LIGUE 1',   preds:2893, odds:{h:1.75,d:3.50,a:5.10} },
  { id:5, home:'Al Hilal', away:'Al Nassr',  hc:'#2563EB', ac:'#CA8A04', status:'settled',  hs:3,  as:1, comp:'SPL',        preds:988,  odds:{h:1.90,d:3.30,a:4.10} },
];

const TIPSTERS = [
  { id:1, name:'AtlasLion93',    handle:'@atlaslion93',    division:'legend',  winRate:82, streak:20, picks:3421, followers:'12.1K' },
  { id:2, name:'KingPredik',     handle:'@kingpredik',     division:'elite',   winRate:78, streak:12, picks:1204, followers:'4.2K'  },
  { id:3, name:'MaghrebAnalyst', handle:'@maghrebanalyst', division:'ultra',   winRate:65, streak:5,  picks:892,  followers:'1.8K'  },
  { id:4, name:'FootballGuru',   handle:'@fg_arena',       division:'captain', winRate:71, streak:8,  picks:543,  followers:'890'   },
];

// ─── FIELD PATTERN ────────────────────────────────────────────────────────────
function FieldPattern() {
  const hex = `<svg xmlns='http://www.w3.org/2000/svg' width='60' height='52'><polygon points='30,2 58,17 58,35 30,50 2,35 2,17' fill='none' stroke='%2314E7B8' stroke-width='0.5'/></svg>`;
  return <div style={{ position:'absolute',inset:0,pointerEvents:'none',backgroundImage:`url("data:image/svg+xml,${hex}")`,backgroundRepeat:'repeat',opacity:0.03,zIndex:0 }}/>;
}

// ─── RIVALA LOGO ─────────────────────────────────────────────────────────────
function RivalaLogo({ size='md', glow=false }) {
  const sz = { sm:18, md:24, lg:32 }[size] ?? 24;
  const bs = { sm:13, md:17, lg:22 }[size] ?? 17;
  return (
    <div style={{ display:'inline-flex', alignItems:'flex-start', gap:1 }}>
      <span style={{ fontFamily:'Space Grotesk', fontWeight:800, fontSize:sz, color:'#fff', letterSpacing:'-0.5px', fontStyle:'italic', lineHeight:1, filter:glow?`drop-shadow(0 0 10px ${T.primary})`:'none' }}>
        <span style={{ color:T.primary }}>R</span>IVALA
      </span>
      <svg width={bs} height={bs} viewBox="0 0 20 20" fill="none" style={{ marginTop:-2 }}>
        <circle cx="10" cy="10" r="8.5" stroke={T.primary} strokeWidth="1.5"/>
        <path d="M10 2.5L13.5 6.5L12 11L8 11L6.5 6.5Z" fill={T.primary} fillOpacity="0.22" stroke={T.primary} strokeWidth="0.6"/>
        <circle cx="10" cy="10" r="2.3" fill={T.primary}/>
      </svg>
    </div>
  );
}

// ─── ARENA CARD ───────────────────────────────────────────────────────────────
function ArenaCard({ children, level='standard', glow, style, onClick, padding=18, animate=true, noBg=false }) {
  const r  = {subtle:16,standard:20,heavy:24}[level]??20;
  const al = {subtle:0.55,standard:0.72,heavy:0.92}[level]??0.72;
  const bl = {subtle:12,standard:12,heavy:22}[level]??12;
  return (
    <div onClick={onClick} style={{
      position:'relative', borderRadius:r,
      backdropFilter:`blur(${bl}px)`, WebkitBackdropFilter:`blur(${bl}px)`,
      background: noBg ? 'transparent' : `rgba(7,16,24,${al})`,
      backgroundImage: noBg ? 'none' : 'linear-gradient(135deg,rgba(255,255,255,0.045) 0%,transparent 28%,transparent 100%)',
      border:'1px solid rgba(255,255,255,0.08)',
      boxShadow:[glow?`0 0 34px -6px ${glow}`:null,'0 4px 24px rgba(0,0,0,0.32)'].filter(Boolean).join(','),
      padding, cursor:onClick?'pointer':'default',
      animation:animate?'fadeSlideUp 0.35s ease-out both':'none',
      ...style,
    }}>
      {children}
    </div>
  );
}

// ─── ARENA BUTTON ─────────────────────────────────────────────────────────────
function ArenaButton({ children, variant='primary', onClick, disabled, loading, style }) {
  const v = {
    primary:{ background:T.primary, color:T.bg, border:'none', fontWeight:800, boxShadow:`0 4px 28px rgba(20,231,184,0.4)` },
    ghost:  { background:'transparent', color:T.primary, border:`1px solid ${T.primary}44` },
    danger: { background:T.loss, color:'#fff', border:'none', fontWeight:700 },
    outline:{ background:'transparent', color:T.fg, border:`1px solid rgba(255,255,255,0.15)` },
  }[variant]??{};
  return (
    <button onClick={onClick} disabled={disabled||loading} style={{
      display:'flex',alignItems:'center',justifyContent:'center',gap:8,
      width:'100%',padding:'15px 20px',borderRadius:14,
      fontSize:15,fontFamily:'Space Grotesk',letterSpacing:0.5,
      cursor:(disabled||loading)?'not-allowed':'pointer',
      opacity:(disabled&&!loading)?0.4:1,
      transition:'opacity 0.15s,transform 0.1s',
      ...v,...style,
    }}>
      {loading
        ? <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" style={{animation:'spin 0.8s linear infinite'}}><path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83"/></svg>
        : children}
    </button>
  );
}

// ─── COIN CHIP ────────────────────────────────────────────────────────────────
function CoinChip({ balance=2450 }) {
  const d = balance>=1000?`${(balance/1000).toFixed(1)}K`:`${balance}`;
  return (
    <div style={{ display:'flex',alignItems:'center',gap:5,padding:'6px 12px',borderRadius:20,backdropFilter:'blur(8px)',background:'rgba(7,16,24,0.85)',border:`1px solid rgba(245,165,36,0.45)`,boxShadow:'0 0 16px rgba(245,165,36,0.12)',cursor:'pointer',animation:'coinPop 4s ease-in-out infinite' }}>
      <svg width="11" height="14" viewBox="0 0 12 16" fill={T.warn}><path d="M7 0L1 9h5l-1 7 7-9H7l1-7z"/></svg>
      <span style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{d}</span>
    </div>
  );
}

// ─── DIVISION BADGE ───────────────────────────────────────────────────────────
function DivisionBadge({ division='captain', size='sm', showLabel=false }) {
  const c = T.div[division]??T.div.rookie;
  const abbr = {rookie:'RKE',starter:'STR',captain:'CPT',ultra:'ULT',elite:'ELT',legend:'LGD',icon:'ICN'};
  const sz = {xs:9,sm:11,md:13}[size]??11;
  return (
    <span style={{ display:'inline-flex',alignItems:'center',gap:3,padding:showLabel?'2px 8px':'2px 5px',borderRadius:6,background:`${c}1A`,border:`1px solid ${c}44`,color:c,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:sz,letterSpacing:0.5 }}>
      {showLabel?division.toUpperCase():abbr[division]}
    </span>
  );
}

// ─── RIVALA AVATAR ────────────────────────────────────────────────────────────
function RivalaAvatar({ seed='user', division='captain', size=40, glowRing=true }) {
  const dc = T.div[division]??T.div.rookie;
  const hue = [...seed].reduce((a,c)=>a+c.charCodeAt(0),0)%360;
  return (
    <div style={{ position:'relative',width:size,height:size,flexShrink:0 }}>
      {glowRing && <div style={{ position:'absolute',inset:-2.5,borderRadius:'50%',background:`conic-gradient(${dc},${dc}66,${dc})`,opacity:0.85 }}/>}
      <div style={{ position:'absolute',inset:glowRing?0:-0,borderRadius:'50%',background:`hsl(${hue},55%,20%)`,display:'flex',alignItems:'center',justifyContent:'center',color:`hsl(${hue},65%,72%)`,fontFamily:'Space Grotesk',fontWeight:800,fontSize:size*0.38,zIndex:1 }}>
        {seed[0]?.toUpperCase()??'R'}
      </div>
    </div>
  );
}

// ─── PREMIUM TEAM CREST ───────────────────────────────────────────────────────
function TeamCrest({ name, color=T.primary, size=36 }) {
  const init = (name?.substring(0,2)??'?').toUpperCase();
  return (
    <div style={{ width:size,height:size,flexShrink:0,position:'relative',margin:'0 auto' }}>
      <div style={{ width:size,height:size,clipPath:'polygon(50% 0%,100% 18%,100% 72%,50% 100%,0% 72%,0% 18%)',background:`linear-gradient(145deg,${color}2E,${color}0E)`,border:`1.5px solid ${color}55`,display:'flex',alignItems:'center',justifyContent:'center' }}>
        <span style={{ color,fontFamily:'Space Grotesk',fontWeight:800,fontSize:size*0.3,letterSpacing:-0.5,textShadow:`0 0 10px ${color}88` }}>{init}</span>
      </div>
    </div>
  );
}

// ─── SECTION HEADER ───────────────────────────────────────────────────────────
function SectionHeader({ title, onAction, actionLabel='Voir tout', accent=false }) {
  return (
    <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:12 }}>
      <span style={{ fontFamily:'Space Grotesk',fontWeight:800,fontSize:13,color:accent?T.primary:T.fg,letterSpacing:2,textTransform:'uppercase' }}>{title}</span>
      {onAction && <button onClick={onAction} style={{ background:'none',border:'none',cursor:'pointer',color:T.primary,fontFamily:'Inter',fontWeight:600,fontSize:12,letterSpacing:0.3 }}>{actionLabel} →</button>}
    </div>
  );
}

// ─── HEX BADGE CARD ──────────────────────────────────────────────────────────
function HexBadge({ icon, name, color=T.primary, locked=false }) {
  return (
    <div style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:5,flexShrink:0 }}>
      <div style={{ width:62,height:62,clipPath:'polygon(50% 0%,100% 25%,100% 75%,50% 100%,0% 75%,0% 25%)',background:locked?T.s3:`linear-gradient(135deg,${color}33,${color}10)`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:26,opacity:locked?0.35:1,boxShadow:locked?'none':`0 0 18px ${color}33`,transition:'all 0.2s' }}>
        {icon}
      </div>
      <span style={{ color:locked?T.muted:T.fg2,fontFamily:'Inter',fontSize:10,textAlign:'center',maxWidth:64,lineHeight:1.2 }}>{name}</span>
    </div>
  );
}

// ─── MATCH CARD V2 ────────────────────────────────────────────────────────────
function MatchCard({ match, onClick }) {
  const isLive    = match.status==='live';
  const isSettled = match.status==='settled';
  return (
    <div onClick={onClick} style={{ position:'relative',borderRadius:20,overflow:'hidden',cursor:'pointer',opacity:isSettled?0.6:1,minWidth:204,flexShrink:0,
      boxShadow:isLive?`0 0 0 1.5px ${T.primary}66,0 0 28px rgba(20,231,184,0.15),0 8px 28px rgba(0,0,0,0.45)`:`0 4px 18px rgba(0,0,0,0.32)` }}>
      {/* Conic sweep for live */}
      {isLive && <div style={{ position:'absolute',inset:-3,borderRadius:23,zIndex:0,background:`conic-gradient(from 0deg,${T.primary}DD,${T.accent}BB,${T.purple}88,${T.primary}DD)`,animation:'liveSweep 2.8s linear infinite' }}/>}
      {/* Stadium backdrop */}
      <div style={{ position:'absolute',inset:isLive?2:0,borderRadius:20,zIndex:1,
        background:isLive
          ?`radial-gradient(ellipse at 50% -5%,rgba(20,231,184,0.22) 0%,transparent 55%),radial-gradient(ellipse at 12% 50%,rgba(255,255,255,0.07) 0%,transparent 38%),radial-gradient(ellipse at 88% 50%,rgba(255,255,255,0.07) 0%,transparent 38%),linear-gradient(180deg,#0d2534 0%,${T.s2} 100%)`
          :`linear-gradient(180deg,rgba(13,26,38,0.92) 0%,${T.s2} 100%)`,
        backdropFilter:'blur(12px)',WebkitBackdropFilter:'blur(12px)',
        border:isLive?'none':'1px solid rgba(255,255,255,0.07)',
      }}/>
      <div style={{ position:'relative',zIndex:2,padding:'13px 14px' }}>
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10 }}>
          {isLive
            ?<span style={{ display:'flex',alignItems:'center',gap:4,color:T.primary,fontFamily:'JetBrains Mono',fontSize:10,fontWeight:700 }}><span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/> LIVE {match.min}'</span>
            :<span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>{match.time??'—'}</span>}
          <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9,textTransform:'uppercase',letterSpacing:1 }}>{match.comp}</span>
        </div>
        <div style={{ display:'flex',alignItems:'center',gap:8 }}>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.hc} size={28}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,marginTop:4,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis' }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center',minWidth:52 }}>
            {(isLive||isSettled)
              ?<div style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:24,color:T.fg,lineHeight:1,letterSpacing:1,animation:isLive?'scoreGlow 3s ease-in-out infinite':undefined }}>{match.hs}<span style={{ color:T.muted,fontSize:16 }}>–</span>{match.as}</div>
              :<div style={{ fontFamily:'JetBrains Mono',fontSize:13,color:T.muted,fontWeight:600 }}>vs</div>}
          </div>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.ac} size={28}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,marginTop:4,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis' }}>{match.away}</div>
          </div>
        </div>
        <div style={{ marginTop:10,textAlign:'center' }}>
          <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:600,fontSize:10 }}>{match.preds.toLocaleString()}</span>
          <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}> prédictions</span>
        </div>
      </div>
    </div>
  );
}

// ─── SVG ICONS ────────────────────────────────────────────────────────────────
const BackIcon = ({c=T.fg2})=><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2.2" strokeLinecap="round"><path d="m15 18-6-6 6-6"/></svg>;
const SearchIcon = ({c=T.muted})=><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>;
const BellIcon = ()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke={T.fg2} strokeWidth="1.8" strokeLinecap="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>;
const SendIcon = ({c=T.bg})=><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2.5" strokeLinecap="round"><path d="m22 2-7 20-4-9-9-4 20-7z"/><path d="M22 2 11 13"/></svg>;
const ChevRight = ({c=T.muted,n=16})=><svg width={n} height={n} viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2" strokeLinecap="round"><path d="m9 18 6-6-6-6"/></svg>;
const SettingsIcon = ()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="1.8" strokeLinecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>;

// ─── BOTTOM NAV V2 ────────────────────────────────────────────────────────────
function BottomNav({ currentTab, onTabChange, hasUnread=false, hasLive=false }) {
  const lc='#FF4444';
  const tabs = [
    { id:0,label:'HOME',   I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg> },
    { id:1,label:'EXPLORE',I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg> },
    { id:3,label:'CHAT',   I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>, badge:hasUnread },
    { id:4,label:'PROFIL', I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg> },
  ];
  return (
    <div style={{ position:'absolute',bottom:0,left:0,right:0,height:76,backdropFilter:'blur(30px)',WebkitBackdropFilter:'blur(30px)',background:'rgba(5,14,18,0.93)',borderTop:'0.5px solid rgba(255,255,255,0.06)',display:'flex',alignItems:'center',zIndex:100 }}>
      {[tabs[0],tabs[1]].map(t=><NTab key={t.id} tab={t} active={currentTab===t.id} onTabChange={onTabChange}/>)}
      <div style={{ flex:'0 0 80px',display:'flex',flexDirection:'column',alignItems:'center',gap:3 }}>
        <div onClick={()=>onTabChange(2)} style={{ width:58,height:58,borderRadius:'50%',background:hasLive?'rgba(255,68,68,0.09)':'rgba(20,231,184,0.07)',border:`1.5px solid ${hasLive?lc+'66':T.primary+'44'}`,boxShadow:hasLive?`0 0 26px rgba(255,68,68,0.4),0 0 0 6px rgba(255,68,68,0.07)`:`0 0 22px rgba(20,231,184,0.28),0 0 0 6px rgba(20,231,184,0.06)`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',position:'relative',animation:hasLive?'pulseGlow 2s ease-in-out infinite':undefined }}>
          <svg width="26" height="22" viewBox="0 0 28 22" fill="none">
            <rect x="2" y="2" width="24" height="2.5" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="2" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="23.5" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="4.5" y="4.5" width="19" height="1.2" rx="0.6" fill={hasLive?lc+'55':T.primary+'44'}/>
          </svg>
          {hasLive&&<div style={{ position:'absolute',top:-6,right:-6,background:lc,borderRadius:5,padding:'1px 5px',fontFamily:'JetBrains Mono',fontWeight:900,fontSize:7,color:'#fff',letterSpacing:0.5 }}>LIVE</div>}
        </div>
        <span style={{ fontFamily:'Space Grotesk',fontWeight:900,fontSize:7.5,color:hasLive?lc:T.primary,letterSpacing:2.5 }}>ARENA</span>
      </div>
      {[tabs[2],tabs[3]].map(t=><NTab key={t.id} tab={t} active={currentTab===t.id} onTabChange={onTabChange}/>)}
    </div>
  );
}

function NTab({ tab, active, onTabChange }) {
  const c = active?T.primary:'rgba(139,149,161,0.5)';
  return (
    <div onClick={()=>onTabChange(tab.id)} style={{ flex:'1 1 0',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:4,cursor:'pointer',height:'100%',position:'relative' }}>
      {tab.badge&&!active&&<div style={{ position:'absolute',top:10,right:'calc(50% - 14px)',width:7,height:7,borderRadius:'50%',background:T.primary,border:`1.5px solid ${T.bg}` }}/>}
      <div style={{ color:c }}><tab.I/></div>
      <span style={{ fontFamily:'Space Grotesk',fontWeight:active?800:500,fontSize:7.5,color:c,letterSpacing:0.5 }}>{tab.label}</span>
    </div>
  );
}

Object.assign(window,{
  T,MATCHES,TIPSTERS,
  FieldPattern,RivalaLogo,ArenaCard,ArenaButton,
  CoinChip,DivisionBadge,RivalaAvatar,TeamCrest,
  SectionHeader,HexBadge,MatchCard,BottomNav,
  BackIcon,SearchIcon,BellIcon,SendIcon,ChevRight,SettingsIcon,
});
