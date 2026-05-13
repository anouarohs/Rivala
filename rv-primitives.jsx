
const { useState, useEffect, useRef } = React;

// ─── IMAGES ───────────────────────────────────────────────────────────────────
const IMAGES = {
  stadium1: 'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80&auto=format&fit=crop',
  stadium2: 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80&auto=format&fit=crop',
  stadium3: 'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=800&q=80&auto=format&fit=crop',
  av1: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&q=80&auto=format&fit=crop',
  av2: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&q=80&auto=format&fit=crop',
  av3: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=150&q=80&auto=format&fit=crop',
  av4: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&q=80&auto=format&fit=crop',
  av5: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&q=80&auto=format&fit=crop',
  av6: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&q=80&auto=format&fit=crop',
};

// ─── INJECT GLOBAL STYLES ─────────────────────────────────────────────────────
(function injectStyles() {
  if (document.getElementById('rv-global-styles')) return;
  const s = document.createElement('style');
  s.id = 'rv-global-styles';
  s.textContent = `
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    * { scrollbar-width: none; }
    *::-webkit-scrollbar { display: none; }
    ::placeholder { color: #8B95A1; opacity: 1; }
    button { -webkit-tap-highlight-color: transparent; }
    input, select { -webkit-appearance: none; }

    .rv-slider {
      -webkit-appearance: none; appearance: none;
      width: 100%; height: 6px; border-radius: 3px; outline: none; cursor: pointer;
    }
    .rv-slider::-webkit-slider-thumb {
      -webkit-appearance: none; appearance: none;
      width: 26px; height: 26px; border-radius: 50%;
      background: #14E7B8; cursor: pointer;
      box-shadow: 0 0 18px rgba(20,231,184,0.7), 0 0 0 5px rgba(20,231,184,0.15);
    }
    .rv-slider::-moz-range-thumb {
      width: 26px; height: 26px; border-radius: 50%;
      background: #14E7B8; cursor: pointer; border: none;
      box-shadow: 0 0 18px rgba(20,231,184,0.7);
    }

    @property --angle { syntax: '<angle>'; initial-value: 0deg; inherits: false; }

    @keyframes conicSpin { to { --angle: 360deg; } }
    @keyframes fadeSlideUp { from { opacity:0; transform:translateY(8px); } to { opacity:1; transform:translateY(0); } }
    @keyframes fadeIn { from { opacity:0; } to { opacity:1; } }
    @keyframes sheetUp { from { transform:translateY(100%); opacity:0.4; } to { transform:translateY(0); opacity:1; } }
    @keyframes pulseOpacity { 0%,100% { opacity:1; } 50% { opacity:0.2; } }
    @keyframes pulseGlow { 0%,100% { box-shadow:0 0 22px -4px rgba(255,68,68,0.35); } 50% { box-shadow:0 0 38px -2px rgba(255,68,68,0.65); } }
    @keyframes scoreGlow { 0%,100% { text-shadow:0 0 16px rgba(20,231,184,0.3); } 50% { text-shadow:0 0 32px rgba(20,231,184,0.7),0 0 60px rgba(20,231,184,0.2); } }
    @keyframes flamePulse { from { transform:scale(1) rotate(-2deg); } to { transform:scale(1.22) rotate(2deg); } }
    @keyframes spin { from { transform:rotate(0deg); } to { transform:rotate(360deg); } }
    @keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }
    @keyframes tapScale { 0%,100% { transform:scale(1); } 40% { transform:scale(0.97); } 70% { transform:scale(1.02); } }
    @keyframes coinPop { 0%,100% { transform:scale(1); } 50% { transform:scale(1.1); } }
    @keyframes expandRing { from { transform:scale(0.6); opacity:1; } to { transform:scale(2.2); opacity:0; } }
    @keyframes confettiFall {
      0%   { transform: translateY(-20px) rotate(0deg); opacity: 1; }
      100% { transform: translateY(360px) rotate(720deg); opacity: 0; }
    }
    @keyframes countUp { from { opacity:0; transform:translateY(4px); } to { opacity:1; transform:translateY(0); } }
    @keyframes timerPulse { 0%,100% { color:#D93636; } 50% { color:#FF6B6B; } }
    @keyframes slideInRight { from { transform:translateX(20px); opacity:0; } to { transform:translateX(0); opacity:1; } }
    @keyframes floatUp { 0% { transform:translateY(0); opacity:1; } 100% { transform:translateY(-40px); opacity:0; } }

    .rv-tap-feedback:active { transform: scale(0.97); transition: transform 80ms ease-out; }
    .rv-card-hover { transition: transform 0.15s ease, box-shadow 0.15s ease; }
    .rv-card-hover:active { transform: scale(0.98); }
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
  { id:1, home:'Wydad AC', away:'Raja CA',   hc:'#DC2626', ac:'#16A34A', status:'live',     min:67, hs:1, as:1, comp:'BOTOLA PRO', preds:1842, odds:{h:1.85,d:3.20,a:4.40}, viewers:412 },
  { id:2, home:'Al-Ahly',  away:'Zamalek',   hc:'#DC2626', ac:'#9CA3AF', status:'live',     min:34, hs:0, as:1, comp:'EGYPT CL',   preds:3201, odds:{h:1.65,d:3.40,a:5.20}, viewers:897 },
  { id:3, home:'Maroc',    away:'Algérie',   hc:'#DC2626', ac:'#2563EB', status:'upcoming', time:'Dem. 20:00', comp:'CAN 2026',  preds:5647, odds:{h:2.10,d:3.10,a:3.40}, viewers:2103 },
  { id:4, home:'PSG',      away:'OM',        hc:'#1D4ED8', ac:'#2563EB', status:'upcoming', time:'21:00',      comp:'LIGUE 1',   preds:2893, odds:{h:1.75,d:3.50,a:5.10}, viewers:1247 },
  { id:5, home:'Al Hilal', away:'Al Nassr',  hc:'#2563EB', ac:'#CA8A04', status:'settled',  hs:3, as:1, comp:'SPL', preds:988, odds:{h:1.90,d:3.30,a:4.10}, viewers:0 },
];

const TIPSTERS = [
  { id:1, name:'AtlasLion93',    handle:'@atlaslion93',    division:'legend',  winRate:82, streak:20, picks:3421, followers:'12.1K', roi:'+41%', photo: IMAGES.av1 },
  { id:2, name:'KingPredik',     handle:'@kingpredik',     division:'elite',   winRate:78, streak:12, picks:1204, followers:'4.2K',  roi:'+28%', photo: IMAGES.av5 },
  { id:3, name:'MaghrebAnalyst', handle:'@maghrebanalyst', division:'ultra',   winRate:65, streak:5,  picks:892,  followers:'1.8K',  roi:'+14%', photo: IMAGES.av3 },
  { id:4, name:'FootballGuru',   handle:'@fg_arena',       division:'captain', winRate:71, streak:8,  picks:543,  followers:'890',   roi:'+19%', photo: IMAGES.av6 },
];

// ─── CONFETTI BURST ───────────────────────────────────────────────────────────
function ConfettiBurst({ active }) {
  if (!active) return null;
  const pieces = Array.from({length:40},(_,i)=>i);
  const colors = [T.primary,T.accent,T.warn,T.purple,T.profit,'#fff'];
  return (
    <div style={{ position:'absolute',inset:0,pointerEvents:'none',overflow:'hidden',zIndex:400 }}>
      {pieces.map(i => {
        const c = colors[i%colors.length];
        const x = 10 + (i/40)*80;
        const delay = (i*0.07)%1.2;
        const dur   = 1.2 + (i%4)*0.3;
        const sz    = 6 + (i%5)*3;
        const shape = i%3===0 ? '50%' : i%3===1 ? '0%' : '2px';
        return (
          <div key={i} style={{
            position:'absolute',
            left:`${x}%`, top:'-10px',
            width:sz, height:sz,
            borderRadius:shape,
            background:c,
            animation:`confettiFall ${dur}s ${delay}s ease-in both`,
            transform:`rotate(${i*37}deg)`,
          }}/>
        );
      })}
    </div>
  );
}

// ─── FIELD PATTERN ────────────────────────────────────────────────────────────
function FieldPattern() {
  const hex = `<svg xmlns='http://www.w3.org/2000/svg' width='60' height='52'><polygon points='30,2 58,17 58,35 30,50 2,35 2,17' fill='none' stroke='%2314E7B8' stroke-width='0.5'/></svg>`;
  return <div style={{ position:'absolute',inset:0,pointerEvents:'none',backgroundImage:`url("data:image/svg+xml,${hex}")`,backgroundRepeat:'repeat',opacity:0.03,zIndex:0 }}/>;
}

// ─── RIVALA LOGO ─────────────────────────────────────────────────────────────
function RivalaLogo({ size='md' }) {
  const h = { sm:22, md:28, lg:36 }[size] ?? 28;
  // Try real image first, SVG fallback
  const [imgOk, setImgOk] = useState(true);
  return imgOk ? (
    <img src="assets/logo_v2.png" style={{ height:h, display:'block', filter:'brightness(1.05)', objectFit:'contain' }}
      alt="RIVALA" onError={()=>setImgOk(false)}/>
  ) : (
    <div style={{ display:'inline-flex', alignItems:'center', gap:4 }}>
      <svg width={h*0.7} height={h} viewBox="0 0 20 24" fill="none">
        <circle cx="10" cy="12" r="9" stroke={T.primary} strokeWidth="1.5"/>
        <circle cx="10" cy="12" r="3" fill={T.primary}/>
        <path d="M10 3L13 8H7L10 3Z" fill={T.primary} fillOpacity="0.5"/>
        <path d="M10 21L13 16H7L10 21Z" fill={T.primary} fillOpacity="0.3"/>
      </svg>
      <span style={{ fontFamily:'Space Grotesk', fontWeight:800, fontSize:h*0.75, color:'#fff', fontStyle:'italic', letterSpacing:'-0.5px' }}>
        <span style={{ color:T.primary }}>R</span>IVALA
      </span>
    </div>
  );
}

// ─── ARENA CARD ───────────────────────────────────────────────────────────────
function ArenaCard({ children, level='standard', glow, style, onClick, padding=18, animate=true }) {
  const [pressed,setPressed] = useState(false);
  const r  = {subtle:16,standard:20,heavy:24}[level]??20;
  const al = {subtle:0.55,standard:0.72,heavy:0.93}[level]??0.72;
  const bl = {subtle:12,standard:14,heavy:24}[level]??14;
  return (
    <div
      onClick={onClick}
      onMouseDown={()=>onClick&&setPressed(true)}
      onMouseUp={()=>setPressed(false)}
      onTouchStart={()=>onClick&&setPressed(true)}
      onTouchEnd={()=>setPressed(false)}
      style={{
        position:'relative', borderRadius:r,
        backdropFilter:`blur(${bl}px)`, WebkitBackdropFilter:`blur(${bl}px)`,
        background:`rgba(7,16,24,${al})`,
        backgroundImage:'linear-gradient(135deg,rgba(255,255,255,0.05) 0%,transparent 28%)',
        border:'1px solid rgba(255,255,255,0.08)',
        boxShadow:[glow?`0 0 36px -6px ${glow}`:null,'0 4px 24px rgba(0,0,0,0.32)'].filter(Boolean).join(','),
        padding,
        cursor:onClick?'pointer':'default',
        animation:animate?'fadeSlideUp 0.35s ease-out both':'none',
        transform: pressed ? 'scale(0.98)' : 'scale(1)',
        transition:'transform 0.1s ease',
        ...style,
      }}>
      {children}
    </div>
  );
}

// ─── ARENA BUTTON ─────────────────────────────────────────────────────────────
function ArenaButton({ children, variant='primary', onClick, disabled, loading, style, small=false }) {
  const [pressed,setPressed]=useState(false);
  const v = {
    primary: { background:`linear-gradient(135deg, ${T.primary} 0%, ${T.accent} 100%)`, color:T.bg, border:'none', fontWeight:800, boxShadow:`0 4px 28px rgba(20,231,184,0.38)` },
    ghost:   { background:'transparent', color:T.primary, border:`1px solid ${T.primary}44` },
    danger:  { background:T.loss, color:'#fff', border:'none', fontWeight:700 },
    outline: { background:'transparent', color:T.fg, border:`1px solid rgba(255,255,255,0.18)` },
  }[variant]??{};
  return (
    <button onClick={onClick} disabled={disabled||loading}
      onMouseDown={()=>setPressed(true)} onMouseUp={()=>setPressed(false)}
      onTouchStart={()=>setPressed(true)} onTouchEnd={()=>setPressed(false)}
      style={{ display:'flex',alignItems:'center',justifyContent:'center',gap:8,width:'100%',
        padding:small?'10px 16px':'16px 20px', borderRadius:14,
        fontSize:small?13:15, fontFamily:'Space Grotesk', letterSpacing:0.8,
        cursor:(disabled||loading)?'not-allowed':'pointer',
        opacity:(disabled&&!loading)?0.4:1,
        transform:pressed?'scale(0.98)':'scale(1)',
        transition:'transform 0.1s ease, box-shadow 0.15s ease',
        ...v,...style }}>
      {loading
        ?<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" style={{animation:'spin 0.8s linear infinite'}}><path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83"/></svg>
        :children}
    </button>
  );
}

// ─── COIN CHIP ────────────────────────────────────────────────────────────────
function CoinChip({ balance=2450 }) {
  const d = balance>=1000?`${(balance/1000).toFixed(1)}K`:`${balance}`;
  return (
    <div style={{ display:'flex',alignItems:'center',gap:5,padding:'6px 12px',borderRadius:20,backdropFilter:'blur(8px)',WebkitBackdropFilter:'blur(8px)',background:'rgba(7,16,24,0.88)',border:`1px solid rgba(245,165,36,0.45)`,boxShadow:'0 0 16px rgba(245,165,36,0.12)',cursor:'pointer',animation:'coinPop 5s ease-in-out infinite' }}>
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
    <span style={{ display:'inline-flex',alignItems:'center',gap:3,padding:showLabel?'3px 9px':'2px 6px',borderRadius:99,background:`${c}1A`,border:`1px solid ${c}55`,color:c,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:sz,letterSpacing:0.5 }}>
      {showLabel?division.toUpperCase():abbr[division]}
    </span>
  );
}

// ─── RIVALA AVATAR ────────────────────────────────────────────────────────────
function RivalaAvatar({ seed='user', division='captain', size=40, photo=null }) {
  const dc = T.div[division]??T.div.rookie;
  const hue = [...seed].reduce((a,c)=>a+c.charCodeAt(0),0)%360;
  const [photoOk,setPhotoOk] = useState(!!photo);
  return (
    <div style={{ position:'relative',width:size,height:size,flexShrink:0 }}>
      <div style={{ position:'absolute',inset:-2,borderRadius:'50%',background:`conic-gradient(${dc} 0deg,${dc}44 180deg,${dc} 360deg)`,opacity:0.9 }}/>
      <div style={{ position:'absolute',inset:1.5,borderRadius:'50%',overflow:'hidden',zIndex:1 }}>
        {(photo&&photoOk)
          ? <img src={photo} style={{ width:'100%',height:'100%',objectFit:'cover' }} onError={()=>setPhotoOk(false)} alt={seed}/>
          : <div style={{ width:'100%',height:'100%',background:`hsl(${hue},55%,20%)`,display:'flex',alignItems:'center',justifyContent:'center',color:`hsl(${hue},65%,72%)`,fontFamily:'Space Grotesk',fontWeight:800,fontSize:size*0.38 }}>{seed[0]?.toUpperCase()??'R'}</div>
        }
      </div>
    </div>
  );
}

// ─── TEAM CREST ───────────────────────────────────────────────────────────────
function TeamCrest({ name, color=T.primary, size=36 }) {
  const init = (name?.substring(0,2)??'?').toUpperCase();
  return (
    <div style={{ width:size,height:size,flexShrink:0,margin:'0 auto',position:'relative' }}>
      <div style={{ width:size,height:size,clipPath:'polygon(50% 0%,100% 18%,100% 72%,50% 100%,0% 72%,0% 18%)',background:`linear-gradient(145deg,${color}2E,${color}10)`,border:`1.5px solid ${color}55`,display:'flex',alignItems:'center',justifyContent:'center' }}>
        <span style={{ color,fontFamily:'Space Grotesk',fontWeight:800,fontSize:size*0.3,letterSpacing:-0.5,textShadow:`0 0 12px ${color}88` }}>{init}</span>
      </div>
    </div>
  );
}

// ─── SECTION HEADER ───────────────────────────────────────────────────────────
function SectionHeader({ title, onAction, actionLabel='Voir tout', accent=false }) {
  return (
    <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:12 }}>
      <span style={{ fontFamily:'Space Grotesk',fontWeight:800,fontSize:13,color:accent?T.primary:T.fg,letterSpacing:2.2,textTransform:'uppercase' }}>{title}</span>
      {onAction&&<button onClick={onAction} style={{ background:'none',border:'none',cursor:'pointer',color:T.primary,fontFamily:'Inter',fontWeight:600,fontSize:12 }}>{actionLabel} →</button>}
    </div>
  );
}

// ─── HEX BADGE ────────────────────────────────────────────────────────────────
function HexBadge({ icon, name, color=T.primary, locked=false, size=58 }) {
  return (
    <div style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:5,flexShrink:0 }}>
      <div style={{ width:size,height:size,clipPath:'polygon(50% 0%,100% 25%,100% 75%,50% 100%,0% 75%,0% 25%)',background:locked?T.s3:`linear-gradient(135deg,${color}33,${color}10)`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:size*0.42,opacity:locked?0.3:1,boxShadow:locked?'none':`0 0 20px ${color}33`,transition:'all 0.2s',border:locked?`1px solid rgba(255,255,255,0.05)`:`1px solid ${color}33` }}>
        {icon}
      </div>
      <span style={{ color:locked?T.muted:T.fg2,fontFamily:'Inter',fontSize:9,textAlign:'center',maxWidth:size+8,lineHeight:1.2 }}>{name}</span>
    </div>
  );
}

// ─── BOTTOM NAV ───────────────────────────────────────────────────────────────
function BottomNav({ currentTab, onTabChange, hasUnread=false, hasLive=false }) {
  const lc='#FF4444';
  const tabs = [
    { id:0,label:'HOME',   I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg> },
    { id:1,label:'EXPLORE',I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg> },
    { id:3,label:'CHAT',   I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>, badge:hasUnread },
    { id:4,label:'PROFIL', I:()=><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg> },
  ];
  return (
    <div style={{ position:'absolute',bottom:0,left:0,right:0,height:76,backdropFilter:'blur(30px)',WebkitBackdropFilter:'blur(30px)',background:'rgba(5,14,18,0.94)',borderTop:'0.5px solid rgba(255,255,255,0.07)',display:'flex',alignItems:'center',zIndex:100 }}>
      {[tabs[0],tabs[1]].map(t=><NTab key={t.id} tab={t} active={currentTab===t.id} onTabChange={onTabChange}/>)}
      <div style={{ flex:'0 0 82px',display:'flex',flexDirection:'column',alignItems:'center',gap:3 }}>
        <div onClick={()=>onTabChange(2)} style={{ width:60,height:60,borderRadius:'50%',background:hasLive?'rgba(255,68,68,0.1)':'rgba(20,231,184,0.08)',border:`1.5px solid ${hasLive?lc+'77':T.primary+'55'}`,boxShadow:hasLive?`0 0 28px rgba(255,68,68,0.45),0 0 0 7px rgba(255,68,68,0.07)`:`0 0 24px rgba(20,231,184,0.32),0 0 0 7px rgba(20,231,184,0.06)`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',position:'relative',animation:hasLive?'pulseGlow 2s ease-in-out infinite':'none' }}>
          <svg width="26" height="22" viewBox="0 0 28 22" fill="none">
            <rect x="2" y="2" width="24" height="2.5" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="2" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="23.5" y="4.5" width="2.5" height="15" rx="1.25" fill={hasLive?lc:T.primary}/>
            <rect x="4.5" y="4.5" width="19" height="1.2" rx="0.6" fill={hasLive?lc+'55':T.primary+'44'}/>
          </svg>
          {hasLive&&<div style={{ position:'absolute',top:-6,right:-6,background:lc,borderRadius:5,padding:'1px 5px',fontFamily:'JetBrains Mono',fontWeight:900,fontSize:7,color:'#fff',letterSpacing:0.5 }}>LIVE</div>}
        </div>
        <span style={{ fontFamily:'Space Grotesk',fontWeight:900,fontSize:7.5,color:hasLive?lc:T.primary,letterSpacing:2.5,textTransform:'uppercase' }}>ARENA</span>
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
      {active && <div style={{ position:'absolute',bottom:0,left:'50%',transform:'translateX(-50%)',width:24,height:2.5,borderRadius:'2px 2px 0 0',background:T.primary }}/>}
      <div style={{ color:c }}><tab.I/></div>
      <span style={{ fontFamily:'Space Grotesk',fontWeight:active?800:500,fontSize:7.5,color:c,letterSpacing:0.5 }}>{tab.label}</span>
    </div>
  );
}

// ─── ICONS ────────────────────────────────────────────────────────────────────
const BackIcon   = ({c=T.fg2})=><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2.2" strokeLinecap="round"><path d="m15 18-6-6 6-6"/></svg>;
const SearchIcon = ({c=T.muted})=><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="8"/><path d="m21 21-4.35-4.35"/></svg>;
const BellIcon   = ()=><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={T.fg2} strokeWidth="1.8" strokeLinecap="round"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>;
const SendIcon   = ({c=T.bg})=><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2.5" strokeLinecap="round"><path d="m22 2-7 20-4-9-9-4 20-7z"/><path d="M22 2 11 13"/></svg>;
const ChevRight  = ({c=T.muted,n=16})=><svg width={n} height={n} viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2" strokeLinecap="round"><path d="m9 18 6-6-6-6"/></svg>;
const CheckIcon  = ({c=T.profit,n=18})=><svg width={n} height={n} viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5"/></svg>;

Object.assign(window, {
  IMAGES, T, MATCHES, TIPSTERS,
  ConfettiBurst, FieldPattern, RivalaLogo, ArenaCard, ArenaButton,
  CoinChip, DivisionBadge, RivalaAvatar, TeamCrest, SectionHeader,
  HexBadge, BottomNav,
  BackIcon, SearchIcon, BellIcon, SendIcon, ChevRight, CheckIcon,
});
