/* ─── RIVALA v6 AURORA — single-file React app ───────────────────────── */

const {useState, useEffect, useRef, useMemo, useCallback} = React;

/* ═══ TOKENS ═══════════════════════════════════════════════════════════ */
const C = {
  bg: '#050E12', bg2: '#08131A', bg3: '#0B1A22',
  ink: '#F2F5F8', ink2: '#A8B0BA', ink3: '#5C6470', ink4: '#3A3F47',
  red: '#14E7B8',          // PRIMARY — RIVALA teal aurora (kept as 'red' var name internally)
  redDim: '#0FAE8A',
  acid: '#CFFF3D',         // acid lime — wins, money
  acidDim: '#9DCC15',
  gold: '#F5C518',         // legendary
  blue: '#1FD5FF',
  purple: '#A46EF0',
  ok: '#14E7B8',
  warn: '#F5A524',
  hot: '#FF9E2C',          // streak flame (warm)
};

const T = {
  hero: {fontFamily:"'Anton',sans-serif", fontWeight:400, letterSpacing:'-0.01em', lineHeight:.9, textTransform:'uppercase'},
  bebas: {fontFamily:"'Bebas Neue',sans-serif", letterSpacing:'.03em', textTransform:'uppercase'},
  mono: {fontFamily:"'JetBrains Mono',monospace", fontFeatureSettings:"'tnum'"},
  body: {fontFamily:"'Inter',sans-serif"},
};

/* ═══ STRINGS ═══════════════════════════════════════════════════════════ */
const STR = {
  fr: {
    home:'Match Day', bets:'Pari', social:'Tipsters', leaderboard:'Top', profile:'Moi',
    live:'EN DIRECT', lockIn:'Verrouiller', predict:'Prédire',
    streakFire:'jours d\'affilée', myRank:'TON RANG', cashout:'Encaisser',
    risk:'MISE', toWin:'GAIN', odds:'COTE', confirm:'VERROUILLER LE PARI',
    minutes:'MIN', halftime:'MI-TEMPS', fullTime:'TERMINÉ',
    coins:'PIÈCES', rivals:'TES RIVAUX',
    todayMatches:'À l\'affiche aujourd\'hui',
    feedTitle:'Le Feed', myPicks:'Mes Picks',
    division:'DIVISION', ultraDiv:'ULTRA',
    headline:'L\'ARÈNE DES TIPSTERS',
    sub:'Mise. Gagne. Grimpe.',
  },
  en: {
    home:'Match Day', bets:'Bet', social:'Tipsters', leaderboard:'Top', profile:'Me',
    live:'LIVE', lockIn:'Lock In', predict:'Predict',
    streakFire:'day streak', myRank:'YOUR RANK', cashout:'Cash Out',
    risk:'STAKE', toWin:'TO WIN', odds:'ODDS', confirm:'LOCK IN PICK',
    minutes:'MIN', halftime:'HT', fullTime:'FT',
    coins:'COINS', rivals:'YOUR RIVALS',
    todayMatches:'Today\'s headliners',
    feedTitle:'The Feed', myPicks:'My Picks',
    division:'DIVISION', ultraDiv:'ULTRA',
    headline:'THE TIPSTERS ARENA',
    sub:'Stake. Win. Climb.',
  },
};

/* ═══ DATA ═════════════════════════════════════════════════════════════ */
// stadium / sports imagery (Unsplash hotlinks — placeholder-quality, free)
const IMG = {
  stadium1: 'https://images.unsplash.com/photo-1522778526097-ce0a22ceb253?w=800&q=70&auto=format',
  stadium2: 'https://images.unsplash.com/photo-1577223625816-7546f13df25d?w=800&q=70&auto=format',
  player1:  'https://images.unsplash.com/photo-1517649763962-0c623066013b?w=600&q=70&auto=format',
  player2:  'https://images.unsplash.com/photo-1551958219-acbc608c6377?w=600&q=70&auto=format',
  crowd:    'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800&q=70&auto=format',
  goal:     'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=70&auto=format',
  ball:     'https://images.unsplash.com/photo-1614632537190-23e4146777db?w=600&q=70&auto=format',
  trophy:   'https://images.unsplash.com/photo-1567427017947-545c5f8d16ad?w=600&q=70&auto=format',
};

const TEAMS = {
  PSG: {n:'PSG', city:'Paris', c:'#004170', c2:'#ED1C24', code:'PSG'},
  RMA: {n:'Real Madrid', city:'Madrid', c:'#FEBE10', c2:'#00529F', code:'RMA'},
  BAR: {n:'Barcelona', city:'Barcelona', c:'#A50044', c2:'#004D98', code:'BAR'},
  MAN: {n:'Man City', city:'Manchester', c:'#6CABDD', c2:'#1C2C5B', code:'MCI'},
  LIV: {n:'Liverpool', city:'Liverpool', c:'#C8102E', c2:'#00B2A9', code:'LIV'},
  BAY: {n:'Bayern', city:'Munich', c:'#DC052D', c2:'#0066B2', code:'BAY'},
  ARS: {n:'Arsenal', city:'London', c:'#EF0107', c2:'#063672', code:'ARS'},
  JUV: {n:'Juventus', city:'Turin', c:'#000000', c2:'#FFFFFF', code:'JUV'},
};

const MATCHES = [
  {id:'m1', home:'PSG', away:'RMA', score:[2,1], min:67, status:'live', league:'UCL · Quart de finale', img:IMG.stadium1, hot:true, picks:14820, attendance:'47.929'},
  {id:'m2', home:'BAR', away:'BAY', score:[1,1], min:43, status:'live', league:'UCL · Quart de finale', img:IMG.stadium2, picks:9210},
  {id:'m3', home:'LIV', away:'MAN', score:null, kickoff:'21:00', status:'soon', league:'Premier League', img:IMG.crowd, picks:21340, hot:true},
  {id:'m4', home:'ARS', away:'JUV', score:null, kickoff:'Demain · 18:00', status:'upcoming', league:'Friendly', img:IMG.player1, picks:3100},
];

const TIPSTERS = [
  {id:'t1', name:'Léa Marchand', handle:'@lea_picks', avatar:'https://i.pravatar.cc/150?u=lea2', wins:847, wr:73, streak:12, division:'ULTRA', followers:'48.2k', verified:true, country:'🇫🇷'},
  {id:'t2', name:'Marco Silva', handle:'@marco_btb', avatar:'https://i.pravatar.cc/150?u=marco', wins:612, wr:69, streak:7, division:'CAPTAIN', followers:'31.4k', verified:true, country:'🇵🇹'},
  {id:'t3', name:'Yuki Tanaka', handle:'@yuki_data', avatar:'https://i.pravatar.cc/150?u=yuki', wins:534, wr:71, streak:9, division:'CAPTAIN', followers:'27.1k', verified:false, country:'🇯🇵'},
  {id:'t4', name:'Aïsha B.', handle:'@aisha_acca', avatar:'https://i.pravatar.cc/150?u=aisha', wins:489, wr:66, streak:4, division:'STARTER', followers:'18.9k', verified:false, country:'🇲🇦'},
];

const FEED = [
  {id:'f1', t:TIPSTERS[0], time:'2 min', match:'PSG vs RMA', bet:'PSG +1.5 buts', odds:1.85, stake:500, status:'live', heat:894},
  {id:'f2', t:TIPSTERS[1], time:'14 min', match:'BAR vs BAY', bet:'Both teams to score', odds:1.62, stake:300, status:'live', heat:412},
  {id:'f3', t:TIPSTERS[2], time:'1 h', match:'LIV vs MAN', bet:'Salah à marquer', odds:2.40, stake:800, status:'pending', heat:1230},
];

/* ═══ ICONS (inline) ═══════════════════════════════════════════════════ */
const Icon = ({name, size=18, color='currentColor', stroke=2}) => {
  const p = {width:size, height:size, viewBox:'0 0 24 24', fill:'none', stroke:color, strokeWidth:stroke, strokeLinecap:'round', strokeLinejoin:'round'};
  switch(name){
    case 'home': return <svg {...p}><path d="M3 11l9-8 9 8v9a2 2 0 0 1-2 2h-3v-7H8v7H5a2 2 0 0 1-2-2z"/></svg>;
    case 'bolt': return <svg {...p}><path d="M13 2L3 14h7l-1 8 10-12h-7z"/></svg>;
    case 'users': return <svg {...p}><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>;
    case 'trophy': return <svg {...p}><path d="M6 4h12v4a6 6 0 0 1-12 0z"/><path d="M6 4H3v2a3 3 0 0 0 3 3"/><path d="M18 4h3v2a3 3 0 0 1-3 3"/><path d="M9 14h6v4H9z"/><path d="M8 22h8"/></svg>;
    case 'user': return <svg {...p}><circle cx="12" cy="8" r="4"/><path d="M4 22a8 8 0 0 1 16 0"/></svg>;
    case 'flame': return <svg viewBox="0 0 24 24" width={size} height={size} fill={color}><path d="M12 2c0 4-3 5-3 9a3 3 0 0 0 6 0c0-1 1-1 2 0 1 2 2 4 2 6a7 7 0 0 1-14 0c0-6 5-9 7-15z"/></svg>;
    case 'arrow': return <svg {...p} className="flip-rtl"><path d="M5 12h14m-6-6 6 6-6 6"/></svg>;
    case 'back': return <svg {...p} className="flip-rtl"><path d="M19 12H5m6 6-6-6 6-6"/></svg>;
    case 'plus': return <svg {...p}><path d="M12 5v14m-7-7h14"/></svg>;
    case 'check': return <svg {...p}><path d="M20 6 9 17l-5-5"/></svg>;
    case 'x': return <svg {...p}><path d="M18 6 6 18M6 6l12 12"/></svg>;
    case 'bell': return <svg {...p}><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10 21a2 2 0 0 0 4 0"/></svg>;
    case 'search': return <svg {...p}><circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/></svg>;
    case 'chat': return <svg {...p}><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>;
    case 'play': return <svg viewBox="0 0 24 24" width={size} height={size} fill={color}><path d="M6 4l14 8-14 8z"/></svg>;
    case 'star': return <svg viewBox="0 0 24 24" width={size} height={size} fill={color}><path d="M12 2l3 7 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1z"/></svg>;
    case 'verified': return <svg viewBox="0 0 24 24" width={size} height={size} fill={color}><path d="M12 1l2.5 2 3.5-.5 1 3.5 3 2-1.5 3.5L22 15l-3 2-.5 3.5L15 20l-3 2-3-2-3.5.5L5 17l-3-2 1.5-3.5L2 8l3-2 1-3.5 3.5.5z"/><path fill="#000" d="m9 12 2 2 4-4" stroke="#000" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round"/></svg>;
    case 'coin': return <svg viewBox="0 0 24 24" width={size} height={size}><circle cx="12" cy="12" r="10" fill={color}/><circle cx="12" cy="12" r="7.5" fill="none" stroke="rgba(0,0,0,.25)" strokeWidth="1"/><text x="12" y="16" textAnchor="middle" fontFamily="'Anton',sans-serif" fontSize="11" fill="rgba(0,0,0,.6)">R</text></svg>;
    case 'trending': return <svg {...p}><path d="m22 7-9 9-4-4-7 7"/><path d="M15 7h7v7"/></svg>;
    default: return null;
  }
};

/* ═══ PRIMITIVES ═══════════════════════════════════════════════════════ */
const Logo = ({size=24, color=C.ink}) => (
  <div style={{display:'flex',alignItems:'baseline',gap:0}}>
    <span className="f-display" style={{fontSize:size,color,letterSpacing:'-.02em'}}>RIV</span>
    <span className="f-display" style={{fontSize:size,color:C.red,letterSpacing:'-.02em'}}>A</span>
    <span className="f-display" style={{fontSize:size,color,letterSpacing:'-.02em'}}>LA</span>
  </div>
);

const Avatar = ({src, size=40, ring, status, division}) => {
  const ringColor = division==='ULTRA'?C.gold:division==='CAPTAIN'?C.red:'rgba(255,255,255,.18)';
  return (
    <div style={{position:'relative',width:size,height:size,flexShrink:0}}>
      <div style={{
        width:'100%',height:'100%',borderRadius:'50%',overflow:'hidden',
        background:`url(${src}) center/cover, ${C.bg2}`,
        boxShadow: ring!==false ? `0 0 0 2px ${ringColor}, 0 0 0 4px ${C.bg}` : 'none'
      }}/>
      {status==='online' && <div style={{position:'absolute',bottom:-1,right:-1,width:size*.3,height:size*.3,borderRadius:'50%',background:C.acid,border:`2px solid ${C.bg}`}}/>}
    </div>
  );
};

const Btn = ({children, variant='primary', full, onClick, style, icon}) => {
  const styles = {
    primary: {background:C.red, color:'#fff', border:'none', boxShadow:`0 6px 24px ${C.red}55, inset 0 1px 0 rgba(255,255,255,.18)`},
    acid: {background:C.acid, color:'#000', border:'none', boxShadow:`0 6px 24px ${C.acid}44, inset 0 1px 0 rgba(255,255,255,.4)`},
    ghost: {background:'rgba(255,255,255,.06)', color:C.ink, border:'1px solid rgba(255,255,255,.12)'},
    ink: {background:C.ink, color:'#000', border:'none'},
  };
  return (
    <button className="press" onClick={onClick} style={{
      ...T.bebas, fontSize:14, fontWeight:600, letterSpacing:'.06em',
      padding:'14px 22px', borderRadius:99, cursor:'pointer',
      width:full?'100%':'auto', display:'inline-flex', alignItems:'center', justifyContent:'center', gap:8,
      ...styles[variant], ...style
    }}>
      {icon && <Icon name={icon} size={16} color={variant==='acid'||variant==='ink'?'#000':'#fff'}/>}
      {children}
    </button>
  );
};

const Pill = ({children, color=C.ink2, bg='rgba(255,255,255,.06)', size='sm', dot}) => (
  <span style={{
    ...T.mono, fontSize:size==='xs'?9:10, fontWeight:700,
    padding:size==='xs'?'3px 7px':'4px 9px', borderRadius:99,
    background:bg, color, display:'inline-flex', alignItems:'center', gap:5, letterSpacing:'.08em',
    border:`1px solid ${color}22`,whiteSpace:'nowrap'
  }}>
    {dot && <span style={{width:5,height:5,borderRadius:'50%',background:color,boxShadow:`0 0 6px ${color}`}}/>}
    {children}
  </span>
);

const LivePill = ({min}) => (
  <span style={{...T.mono,fontSize:10,fontWeight:800,padding:'4px 9px',borderRadius:99,background:C.red,color:'#fff',display:'inline-flex',alignItems:'center',gap:5,letterSpacing:'.1em'}}>
    <span style={{width:6,height:6,borderRadius:'50%',background:'#fff',animation:'pulseLive 1.2s ease-in-out infinite'}}/>
    LIVE · {min}'
  </span>
);

const TeamCrest = ({code, c, c2, size=28}) => (
  <div style={{
    width:size, height:size, borderRadius:6, flexShrink:0,
    background:`linear-gradient(135deg, ${c} 50%, ${c2} 50%)`,
    display:'flex', alignItems:'center', justifyContent:'center',
    fontFamily:"'Anton',sans-serif", fontSize:size*.4, color:'#fff',
    textShadow:'0 1px 2px rgba(0,0,0,.5)',
    boxShadow:'inset 0 1px 0 rgba(255,255,255,.2), 0 2px 8px rgba(0,0,0,.4)'
  }}>{code}</div>
);

const Streak = ({days, size='md'}) => {
  const sz = size==='lg'?28:size==='sm'?14:18;
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:4,...T.mono,fontWeight:800,
      fontSize:size==='lg'?20:size==='sm'?12:14,color:C.hot}}>
      <span style={{display:'inline-block',animation:'flameDance 1.6s ease-in-out infinite',transformOrigin:'center bottom'}}>
        <Icon name="flame" size={sz} color={C.hot}/>
      </span>
      {days}
    </span>
  );
};

const Coin = ({value, size='md', color=C.acid, animate}) => {
  const fs = size==='hero'?52:size==='lg'?22:size==='sm'?12:16;
  return (
    <span style={{...T.mono,fontWeight:800,color,fontSize:fs,display:'inline-flex',alignItems:'baseline',gap:5,
      animation:animate?'coinPopBig 600ms ease-out':'none'}}>
      <span style={{fontSize:fs*.85,opacity:.95}}>+</span>
      {typeof value==='number'?value.toLocaleString():value}
      <span style={{...T.bebas,fontSize:fs*.5,opacity:.7,letterSpacing:'.1em'}}>R</span>
    </span>
  );
};

const Confetti = ({count=30, palette=[C.red,C.acid,C.gold,C.blue]}) => {
  const items = useMemo(()=>Array.from({length:count},(_,i)=>({
    x:(Math.random()-.5)*350+'px', dx:(Math.random()-.5)*200+'px',
    c:palette[i%palette.length], d:Math.random()*.5,
    s:5+Math.random()*8, sh:Math.random()>.5?'50%':'2px'
  })),[count]);
  return (<div style={{position:'absolute',inset:0,pointerEvents:'none',overflow:'hidden',zIndex:99}}>
    {items.map((c,i)=>(<div key={i} style={{
      position:'absolute',top:'40%',left:'50%',width:c.s,height:c.s*1.4,background:c.c,borderRadius:c.sh,
      ['--cx']:c.x, ['--cdx']:c.dx,
      animation:`confettiFall ${1.4+Math.random()*1}s ${c.d}s cubic-bezier(.4,0,.6,1) forwards`,
    }}/>))}
  </div>);
};

const RingBurst = () => (
  <div style={{position:'absolute',top:'50%',left:'50%',transform:'translate(-50%,-50%)',pointerEvents:'none',zIndex:90}}>
    {[0,180,360].map(d=>(<div key={d} style={{
      position:'absolute',top:0,left:0,width:120,height:120,marginLeft:-60,marginTop:-60,
      borderRadius:'50%',border:`3px solid ${C.acid}`,
      animation:`ringBurst 1s ${d}ms cubic-bezier(.2,.8,.4,1) forwards`
    }}/>))}
  </div>
);

const CoinFly = () => {
  // 8 coins fly outward
  const coins = useMemo(()=>Array.from({length:10},(_,i)=>({
    fx:((Math.random()-.5)*280)+'px', fy:(-100-Math.random()*180)+'px', d:Math.random()*.3
  })),[]);
  return (<div style={{position:'absolute',top:'50%',left:'50%',pointerEvents:'none',zIndex:95}}>
    {coins.map((c,i)=>(<div key={i} style={{
      position:'absolute',width:18,height:18,marginLeft:-9,marginTop:-9,
      ['--fx']:c.fx,['--fy']:c.fy,
      animation:`coinFly 900ms ${c.d}s cubic-bezier(.2,.6,.4,1) forwards`
    }}>
      <Icon name="coin" size={18} color={C.gold}/>
    </div>))}
  </div>);
};

/* ═══ SCREENS ══════════════════════════════════════════════════════════ */

/* ── HOME ── editorial / cinematic / competitive */
function HomeScreen({t, onMatch, onTipster, onWin, onPredict, streak, onScreen}){
  const [scrolled, setScrolled] = useState(0);
  const liveMatch = MATCHES[0];
  return (
    <div className="scr-enter" onScroll={e=>setScrolled(e.target.scrollTop)} style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:100}}>
      {/* TOP BAR — minimal, dense */}
      <div style={{position:'sticky',top:0,zIndex:30,padding:'52px 18px 12px',
        background: scrolled>10 ? 'rgba(10,10,12,.85)' : 'transparent',
        backdropFilter: scrolled>10 ? 'blur(20px)' : 'none',
        transition:'background 200ms',
        display:'flex',alignItems:'center',justifyContent:'space-between'}}>
        <Logo size={26}/>
        <div style={{display:'flex',alignItems:'center',gap:10}}>
          <button className="press" style={{width:38,height:38,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:'1px solid rgba(255,255,255,.1)',display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',position:'relative'}}>
            <Icon name="bell" size={16} color={C.ink}/>
            <span style={{position:'absolute',top:7,right:8,width:7,height:7,borderRadius:'50%',background:C.red,boxShadow:`0 0 6px ${C.red}`}}/>
          </button>
          <div style={{display:'flex',alignItems:'center',gap:6,padding:'6px 12px 6px 6px',borderRadius:99,background:'rgba(207,255,61,.08)',border:`1px solid ${C.acid}33`}}>
            <Icon name="coin" size={18} color={C.gold}/>
            <span style={{...T.mono,fontSize:13,fontWeight:800,color:C.acid}}>12.3K</span>
          </div>
        </div>
      </div>

      {/* HERO — magazine style */}
      <div style={{padding:'8px 18px 0'}}>
        <div style={{display:'flex',alignItems:'baseline',gap:6,marginBottom:4}}>
          <span style={{...T.mono,fontSize:10,color:C.red,fontWeight:800,letterSpacing:'.2em'}}>● MATCH DAY</span>
          <span style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.1em'}}>· MARDI 22:14</span>
        </div>
        <h1 className="f-display" style={{fontSize:62, color:C.ink, letterSpacing:'-.025em', marginBottom:2}}>
          BONSOIR,<br/>
          <span style={{color:C.red}}>MAXIME.</span>
        </h1>
        <p style={{...T.body,fontSize:14,color:C.ink2,marginTop:8,marginBottom:18}}>
          {t.sub} · <span style={{color:C.acid,fontWeight:700}}>3 matches live</span>
        </p>
      </div>

      {/* STAT STRIP — your edge in 1 row */}
      <div style={{margin:'0 18px 22px',display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8}}>
        <div onClick={()=>onScreen('profile')} className="press tilt" style={{padding:'12px 12px',borderRadius:14,background:`linear-gradient(135deg,${C.hot}22 0%, transparent 60%), ${C.bg2}`,border:`1px solid ${C.hot}44`,cursor:'pointer'}}>
          <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.15em',marginBottom:4}}>STREAK</div>
          <Streak days={streak||7} size="lg"/>
        </div>
        <div onClick={()=>onScreen('leaderboard')} className="press tilt" style={{padding:'12px 12px',borderRadius:14,background:`linear-gradient(135deg,${C.gold}22 0%, transparent 60%), ${C.bg2}`,border:`1px solid ${C.gold}44`,cursor:'pointer'}}>
          <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.15em',marginBottom:4}}>RANG</div>
          <div className="f-display" style={{fontSize:24,color:C.gold,letterSpacing:'-.01em'}}>#42</div>
        </div>
        <div className="press tilt" style={{padding:'12px 12px',borderRadius:14,background:`linear-gradient(135deg,${C.acid}22 0%, transparent 60%), ${C.bg2}`,border:`1px solid ${C.acid}44`}}>
          <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.15em',marginBottom:4}}>WINRATE</div>
          <div className="f-display" style={{fontSize:24,color:C.acid,letterSpacing:'-.01em'}}>72<span style={{fontSize:14,opacity:.6}}>%</span></div>
        </div>
      </div>

      {/* CINEMATIC LIVE MATCH — full-bleed-ish hero card */}
      <div style={{padding:'0 18px',marginBottom:24}}>
        <div className="grain" onClick={()=>onMatch(liveMatch.id)} style={{
          position:'relative',borderRadius:20,overflow:'hidden',cursor:'pointer',
          aspectRatio:'4/5',
          background:`linear-gradient(180deg, transparent 0%, rgba(0,0,0,.4) 50%, rgba(0,0,0,.95) 100%), url(${liveMatch.img}) center/cover`,
          boxShadow:`0 24px 60px rgba(0,0,0,.6), 0 0 0 1px rgba(255,255,255,.06)`
        }}>
          {/* TOP overlay */}
          <div style={{position:'absolute',top:14,left:14,right:14,display:'flex',justifyContent:'space-between',alignItems:'flex-start'}}>
            <div style={{display:'flex',flexDirection:'column',gap:8,alignItems:'flex-start'}}>
              <LivePill min={liveMatch.min}/>
              <span style={{...T.mono,fontSize:10,color:C.ink2,letterSpacing:'.1em',textShadow:'0 1px 4px rgba(0,0,0,.8)'}}>{liveMatch.league}</span>
            </div>
            <div style={{...T.mono,fontSize:10,color:C.ink2,textAlign:'right',textShadow:'0 1px 4px rgba(0,0,0,.8)'}}>
              <div>👥 {liveMatch.attendance}</div>
              <div style={{color:C.acid,marginTop:3}}>🔥 {liveMatch.picks.toLocaleString()} picks</div>
            </div>
          </div>

          {/* SCORE — massive, editorial */}
          <div style={{position:'absolute',bottom:84,left:0,right:0,padding:'0 24px'}}>
            <div style={{display:'flex',alignItems:'flex-end',justifyContent:'space-between',gap:14}}>
              <div style={{flex:1}}>
                <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:6}}>
                  <TeamCrest {...TEAMS[liveMatch.home]} size={26}/>
                  <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.06em'}}>{TEAMS[liveMatch.home].n}</span>
                </div>
              </div>
              <div className="f-display" style={{fontSize:88,color:C.ink,letterSpacing:'-.04em',lineHeight:.85,
                animation:'scoreGlow 2.4s ease-in-out infinite',
                textShadow:`0 4px 30px rgba(0,0,0,.9)`}}>
                {liveMatch.score[0]}<span style={{color:C.red,margin:'0 6px'}}>:</span>{liveMatch.score[1]}
              </div>
              <div style={{flex:1,textAlign:'right'}}>
                <div style={{display:'flex',alignItems:'center',gap:8,justifyContent:'flex-end',marginBottom:6}}>
                  <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.06em'}}>{TEAMS[liveMatch.away].n}</span>
                  <TeamCrest {...TEAMS[liveMatch.away]} size={26}/>
                </div>
              </div>
            </div>
          </div>

          {/* CTA bar bottom */}
          <div style={{position:'absolute',bottom:14,left:14,right:14,display:'flex',gap:8}}>
            <Btn variant="primary" full onClick={(e)=>{e.stopPropagation();onPredict(liveMatch.id);}} icon="bolt">
              PARIER MAINTENANT
            </Btn>
            <button className="press" onClick={(e)=>e.stopPropagation()} style={{width:50,height:50,borderRadius:99,background:'rgba(0,0,0,.5)',border:'1px solid rgba(255,255,255,.18)',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',backdropFilter:'blur(20px)'}}>
              <Icon name="chat" size={18} color={C.ink}/>
            </button>
          </div>
        </div>
      </div>

      {/* RIVALS strip — friends competing this week */}
      <div style={{padding:'0 18px',marginBottom:22}}>
        <div style={{display:'flex',alignItems:'baseline',justifyContent:'space-between',marginBottom:12}}>
          <h2 className="f-display" style={{fontSize:22,color:C.ink,letterSpacing:'-.01em'}}>{t.rivals}</h2>
          <span style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.1em'}}>SEMAINE 14</span>
        </div>
        <div style={{display:'flex',gap:8,overflowX:'auto',marginRight:-18,paddingRight:18}}>
          {[
            {n:'Toi',rank:'#42',pts:1840,wr:72,me:true,av:'https://i.pravatar.cc/100?u=me'},
            {n:'Léo',rank:'#28',pts:2120,wr:68,delta:'+',av:'https://i.pravatar.cc/100?u=leo'},
            {n:'Sarah',rank:'#67',pts:1620,wr:64,delta:'-',av:'https://i.pravatar.cc/100?u=sarah'},
            {n:'Karim',rank:'#19',pts:2380,wr:75,delta:'+',av:'https://i.pravatar.cc/100?u=karim'},
            {n:'Léa',rank:'#102',pts:1340,wr:59,av:'https://i.pravatar.cc/100?u=leaR'},
          ].map((r,i)=>(
            <div key={i} className="press tilt" style={{
              flexShrink:0,width:118,padding:12,borderRadius:14,
              background: r.me?`linear-gradient(180deg, ${C.red}22 0%, ${C.bg2} 100%)`:C.bg2,
              border: r.me?`1px solid ${C.red}66`:`1px solid rgba(255,255,255,.06)`,
              cursor:'pointer'
            }}>
              <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8}}>
                <Avatar src={r.av} size={36} ring={false}/>
                {r.delta && <span style={{...T.mono,fontSize:10,fontWeight:800,color:r.delta==='+'?C.acid:C.red}}>{r.delta==='+'?'▲':'▼'}</span>}
              </div>
              <div style={{...T.mono,fontSize:9,color:r.me?C.red:C.ink3,letterSpacing:'.1em',marginBottom:2}}>{r.rank}</div>
              <div className="f-bebas" style={{fontSize:16,color:C.ink,letterSpacing:'.04em',marginBottom:4}}>{r.n}</div>
              <div style={{...T.mono,fontSize:10,color:C.ink2}}>{r.pts.toLocaleString()} <span style={{color:C.ink3}}>· {r.wr}%</span></div>
            </div>
          ))}
        </div>
      </div>

      {/* TIPSTERS — horizontal scroll, photo-led */}
      <div style={{padding:'0 18px',marginBottom:22}}>
        <div style={{display:'flex',alignItems:'baseline',justifyContent:'space-between',marginBottom:12}}>
          <h2 className="f-display" style={{fontSize:22,color:C.ink,letterSpacing:'-.01em'}}>TIPSTERS À SUIVRE</h2>
          <button onClick={()=>onScreen('social')} style={{...T.mono,fontSize:10,color:C.acid,letterSpacing:'.1em',background:'none',border:'none',cursor:'pointer'}}>VOIR TOUT →</button>
        </div>
        <div style={{display:'flex',gap:10,overflowX:'auto',marginRight:-18,paddingRight:18}}>
          {TIPSTERS.map(tp=>(
            <div key={tp.id} onClick={()=>onTipster(tp.id)} className="press tilt" style={{
              flexShrink:0,width:160,borderRadius:16,overflow:'hidden',cursor:'pointer',
              background:C.bg2,border:'1px solid rgba(255,255,255,.06)'
            }}>
              <div style={{position:'relative',aspectRatio:'1/1',background:`url(${tp.avatar}) center/cover`}}>
                <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg, transparent 40%, rgba(0,0,0,.92) 100%)'}}/>
                <div style={{position:'absolute',top:8,left:8,display:'flex',gap:4}}>
                  <Pill color={tp.division==='ULTRA'?C.gold:tp.division==='CAPTAIN'?C.red:C.ink2} bg="rgba(0,0,0,.5)" size="xs">{tp.division}</Pill>
                </div>
                <div style={{position:'absolute',bottom:8,left:10,right:10}}>
                  <div style={{display:'flex',alignItems:'center',gap:4,marginBottom:2}}>
                    <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.04em'}}>{tp.handle}</span>
                    {tp.verified && <Icon name="verified" size={12} color={C.blue}/>}
                  </div>
                  <div style={{...T.mono,fontSize:10,color:C.ink2}}>{tp.country} · {tp.followers}</div>
                </div>
              </div>
              <div style={{padding:'10px 12px',display:'flex',justifyContent:'space-between',alignItems:'center'}}>
                <div>
                  <div className="f-display" style={{fontSize:22,color:C.acid,letterSpacing:'-.01em'}}>{tp.wr}<span style={{fontSize:11,opacity:.6}}>%</span></div>
                  <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.1em'}}>WIN RATE</div>
                </div>
                <Streak days={tp.streak} size="sm"/>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* MORE MATCHES grid */}
      <div style={{padding:'0 18px'}}>
        <div style={{display:'flex',alignItems:'baseline',justifyContent:'space-between',marginBottom:12}}>
          <h2 className="f-display" style={{fontSize:22,color:C.ink,letterSpacing:'-.01em'}}>{t.todayMatches}</h2>
          <span style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.1em'}}>{MATCHES.length} MATCHES</span>
        </div>
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {MATCHES.slice(1).map(m=>(
            <MatchRow key={m.id} m={m} onClick={()=>onMatch(m.id)} onPredict={()=>onPredict(m.id)}/>
          ))}
        </div>
      </div>
    </div>
  );
}

const MatchRow = ({m, onClick, onPredict}) => {
  const home = TEAMS[m.home], away = TEAMS[m.away];
  return (
    <div onClick={onClick} className="press tilt" style={{
      position:'relative',borderRadius:14,overflow:'hidden',cursor:'pointer',
      background:C.bg2,border:'1px solid rgba(255,255,255,.06)'
    }}>
      <div style={{display:'flex',alignItems:'stretch',gap:0}}>
        <div style={{width:90,position:'relative',background:`url(${m.img}) center/cover`}}>
          <div style={{position:'absolute',inset:0,background:'linear-gradient(90deg, transparent 0%, rgba(17,17,20,.95) 100%)'}}/>
          {m.hot && <div style={{position:'absolute',top:6,left:6}}><Pill color={C.hot} bg="rgba(255,107,0,.15)" size="xs" dot>HOT</Pill></div>}
        </div>
        <div style={{flex:1,padding:'12px 14px',display:'flex',alignItems:'center',gap:14}}>
          <div style={{flex:1,minWidth:0}}>
            <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.1em',marginBottom:6}}>{m.league}</div>
            <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:4}}>
              <TeamCrest {...home} size={20}/>
              <span className="f-bebas" style={{fontSize:13,color:C.ink,letterSpacing:'.04em'}}>{home.n}</span>
              {m.score && <span className="f-mono" style={{fontSize:14,color:C.acid,fontWeight:800,marginLeft:'auto'}}>{m.score[0]}</span>}
            </div>
            <div style={{display:'flex',alignItems:'center',gap:8}}>
              <TeamCrest {...away} size={20}/>
              <span className="f-bebas" style={{fontSize:13,color:C.ink,letterSpacing:'.04em'}}>{away.n}</span>
              {m.score && <span className="f-mono" style={{fontSize:14,color:C.ink2,fontWeight:800,marginLeft:'auto'}}>{m.score[1]}</span>}
            </div>
          </div>
          <div style={{display:'flex',flexDirection:'column',alignItems:'flex-end',gap:6}}>
            {m.status==='live'?<LivePill min={m.min}/>:<Pill bg="rgba(255,255,255,.06)" color={C.ink}><span style={{...T.mono,fontWeight:700}}>{m.kickoff}</span></Pill>}
            <button onClick={(e)=>{e.stopPropagation();onPredict();}} className="press" style={{
              ...T.bebas,fontSize:11,color:C.acid,padding:'5px 12px',borderRadius:99,
              background:`${C.acid}15`,border:`1px solid ${C.acid}55`,cursor:'pointer',letterSpacing:'.08em',fontWeight:600
            }}>PARIER →</button>
          </div>
        </div>
      </div>
    </div>
  );
};

/* ── BOTTOM TAB BAR ── */
function TabBar({active, onChange, t}){
  const tabs = [
    {k:'home',l:t.home,i:'home'},
    {k:'bets',l:t.bets,i:'bolt'},
    {k:'social',l:t.social,i:'users'},
    {k:'leaderboard',l:t.leaderboard,i:'trophy'},
    {k:'profile',l:t.profile,i:'user'},
  ];
  return (
    <div style={{position:'absolute',bottom:0,left:0,right:0,zIndex:40,padding:'8px 14px 22px',
      background:'linear-gradient(180deg, transparent 0%, rgba(10,10,12,.96) 40%)'}}>
      <div className="lg-heavy lg-specular" style={{borderRadius:99,padding:'6px',display:'flex',justifyContent:'space-between',gap:2,
        boxShadow:'0 16px 48px rgba(0,0,0,.6), inset 0 1px 0 rgba(255,255,255,.08)'}}>
        {tabs.map(tab=>{
          const a = active===tab.k;
          return (
            <button key={tab.k} onClick={()=>onChange(tab.k)} className="press" style={{
              flex:1,padding:'10px 4px',borderRadius:99,border:'none',cursor:'pointer',position:'relative',
              background:a?C.red:'transparent',
              boxShadow:a?`0 4px 18px ${C.red}66, inset 0 1px 0 rgba(255,255,255,.18)`:'none',
              transition:'all 200ms',
              display:'flex',flexDirection:'column',alignItems:'center',gap:2
            }}>
              <Icon name={tab.i} size={18} color={a?'#fff':C.ink2}/>
              <span style={{...T.mono,fontSize:8,fontWeight:800,color:a?'#fff':C.ink3,letterSpacing:'.1em',textTransform:'uppercase'}}>{tab.l}</span>
            </button>
          );
        })}
      </div>
    </div>
  );
}

/* ── MATCH SCREEN ── cinematic full-bleed */
function MatchScreen({matchId, onBack, onPredict, t}){
  const m = MATCHES.find(x=>x.id===matchId) || MATCHES[0];
  const home = TEAMS[m.home], away = TEAMS[m.away];
  const [tab, setTab] = useState('overview');
  const events = [
    {min:67,t:'goal',text:'⚽ MBAPPÉ',team:'home',hot:true},
    {min:54,t:'card',text:'🟨 Vinicius Jr',team:'away'},
    {min:38,t:'goal',text:'⚽ Bellingham',team:'away'},
    {min:23,t:'goal',text:'⚽ DEMBÉLÉ',team:'home'},
    {min:0,t:'kickoff',text:'Coup d\'envoi',team:'-'},
  ];
  return (
    <div className="scr-enter" style={{position:'absolute',inset:0,background:C.bg,display:'flex',flexDirection:'column'}}>
      {/* HERO — full-bleed image with score */}
      <div className="grain" style={{
        position:'relative',height:'46%',
        background:`linear-gradient(180deg, rgba(0,0,0,.4) 0%, transparent 30%, rgba(0,0,0,.95) 100%), url(${m.img}) center/cover`,
        animation:'cinematicZoom 600ms cubic-bezier(.2,.8,.2,1)'
      }}>
        {/* top */}
        <div style={{position:'absolute',top:0,left:0,right:0,padding:'52px 18px 12px',display:'flex',justifyContent:'space-between',alignItems:'center'}}>
          <button onClick={onBack} className="press" style={{width:38,height:38,borderRadius:'50%',background:'rgba(0,0,0,.5)',border:'1px solid rgba(255,255,255,.2)',backdropFilter:'blur(20px)',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}>
            <Icon name="back" size={18} color={C.ink}/>
          </button>
          {m.status==='live' && <LivePill min={m.min}/>}
          <button className="press" style={{width:38,height:38,borderRadius:'50%',background:'rgba(0,0,0,.5)',border:'1px solid rgba(255,255,255,.2)',backdropFilter:'blur(20px)',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}>
            <Icon name="bell" size={16} color={C.ink}/>
          </button>
        </div>

        {/* league + meta */}
        <div style={{position:'absolute',top:108,left:0,right:0,textAlign:'center'}}>
          <div style={{...T.mono,fontSize:10,color:C.ink2,letterSpacing:'.2em',textShadow:'0 1px 4px rgba(0,0,0,.8)'}}>{m.league}</div>
        </div>

        {/* SCORE — massive */}
        <div style={{position:'absolute',bottom:24,left:0,right:0,padding:'0 18px'}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:18}}>
            <div style={{flex:1,textAlign:'right'}}>
              <TeamCrest {...home} size={48}/>
              <div className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.06em',marginTop:6}}>{home.n}</div>
            </div>
            {m.score ? (
              <div className="f-display" style={{fontSize:96,color:C.ink,letterSpacing:'-.04em',lineHeight:.9,
                animation:'scoreGlow 2.4s ease-in-out infinite'}}>
                {m.score[0]}<span style={{color:C.red,margin:'0 4px'}}>:</span>{m.score[1]}
              </div>
            ) : (
              <div style={{textAlign:'center'}}>
                <div className="f-display" style={{fontSize:54,color:C.ink}}>VS</div>
                <div style={{...T.mono,fontSize:11,color:C.acid,marginTop:4}}>{m.kickoff}</div>
              </div>
            )}
            <div style={{flex:1}}>
              <TeamCrest {...away} size={48}/>
              <div className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.06em',marginTop:6}}>{away.n}</div>
            </div>
          </div>
        </div>
      </div>

      {/* TABS */}
      <div style={{padding:'14px 18px 8px',display:'flex',gap:6,borderBottom:'1px solid rgba(255,255,255,.06)'}}>
        {['overview','stats','lineup','tipsters'].map(k=>(
          <button key={k} onClick={()=>setTab(k)} className="press" style={{
            ...T.bebas,fontSize:12,padding:'8px 14px',borderRadius:99,border:'none',cursor:'pointer',
            background:tab===k?C.ink:'transparent',color:tab===k?'#000':C.ink2,letterSpacing:'.1em',fontWeight:600
          }}>{k.toUpperCase()}</button>
        ))}
      </div>

      {/* CONTENT */}
      <div style={{flex:1,overflowY:'auto',padding:'14px 18px 100px'}}>
        {tab==='overview' && (
          <>
            {/* Quick prediction CTA */}
            <div style={{padding:14,borderRadius:14,background:`linear-gradient(135deg, ${C.red}22, ${C.bg2})`,border:`1px solid ${C.red}44`,marginBottom:18,display:'flex',alignItems:'center',gap:14}}>
              <div style={{flex:1}}>
                <div style={{...T.mono,fontSize:9,color:C.red,letterSpacing:'.15em',marginBottom:3}}>● BOOSTÉ</div>
                <div className="f-bebas" style={{fontSize:18,color:C.ink,letterSpacing:'.02em'}}>Mbappé à marquer encore</div>
                <div style={{...T.mono,fontSize:11,color:C.ink2,marginTop:2}}>Cote <span style={{color:C.acid,fontWeight:700,fontSize:14}}>2.40</span> → <span style={{color:C.gold,fontWeight:700,fontSize:14}}>3.10</span></div>
              </div>
              <Btn variant="acid" onClick={onPredict}>PARIER</Btn>
            </div>

            {/* Timeline */}
            <h3 className="f-display" style={{fontSize:18,color:C.ink,marginBottom:12,letterSpacing:'-.01em'}}>TIMELINE</h3>
            <div style={{position:'relative',paddingLeft:14}}>
              <div style={{position:'absolute',left:5,top:6,bottom:6,width:2,background:'rgba(255,255,255,.08)'}}/>
              {events.map((e,i)=>(
                <div key={i} style={{position:'relative',paddingBottom:14,display:'flex',alignItems:'center',gap:14}}>
                  <div style={{position:'absolute',left:-14,width:12,height:12,borderRadius:'50%',
                    background:e.t==='goal'?(e.team==='home'?home.c:away.c):e.t==='card'?C.warn:C.ink3,
                    boxShadow:e.hot?`0 0 16px ${C.acid}, 0 0 0 3px ${C.bg}`:`0 0 0 3px ${C.bg}`}}/>
                  <div style={{...T.mono,fontSize:11,color:C.ink2,fontWeight:700,minWidth:30}}>{e.min}'</div>
                  <div style={{flex:1,...T.body,fontSize:13,color:C.ink}}>{e.text}</div>
                  {e.hot && <Pill color={C.acid} bg={`${C.acid}15`} size="xs">+850 R</Pill>}
                </div>
              ))}
            </div>

            {/* Tipsters on this match */}
            <h3 className="f-display" style={{fontSize:18,color:C.ink,marginTop:24,marginBottom:12,letterSpacing:'-.01em'}}>3 TIPSTERS ONT MISÉ</h3>
            <div style={{display:'flex',flexDirection:'column',gap:8}}>
              {TIPSTERS.slice(0,3).map(tp=>(
                <div key={tp.id} className="press tilt" style={{display:'flex',alignItems:'center',gap:12,padding:12,borderRadius:12,background:C.bg2,border:'1px solid rgba(255,255,255,.06)',cursor:'pointer'}}>
                  <Avatar src={tp.avatar} size={42} division={tp.division}/>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{display:'flex',alignItems:'center',gap:4}}>
                      <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.04em'}}>{tp.handle}</span>
                      {tp.verified && <Icon name="verified" size={12} color={C.blue}/>}
                    </div>
                    <div style={{...T.body,fontSize:12,color:C.ink2,marginTop:1}}>{tp.name==='Léa Marchand'?'PSG +1.5 buts · 1.85':'Both teams to score · 1.62'}</div>
                  </div>
                  <Coin value={[500,300,800][TIPSTERS.indexOf(tp)]||500} size="sm"/>
                </div>
              ))}
            </div>
          </>
        )}
        {tab==='stats' && (<div style={{padding:'40px 0',textAlign:'center',color:C.ink3,...T.mono,fontSize:11}}>Stats panel · placeholder</div>)}
        {tab==='lineup' && (<div style={{padding:'40px 0',textAlign:'center',color:C.ink3,...T.mono,fontSize:11}}>Lineup panel · placeholder</div>)}
        {tab==='tipsters' && (<div style={{padding:'40px 0',textAlign:'center',color:C.ink3,...T.mono,fontSize:11}}>Tipsters panel · placeholder</div>)}
      </div>

      {/* Sticky CTA */}
      <div style={{position:'absolute',bottom:0,left:0,right:0,padding:'12px 18px 22px',background:'linear-gradient(180deg, transparent 0%, rgba(10,10,12,.95) 30%)',zIndex:20}}>
        <Btn variant="primary" full onClick={onPredict} icon="bolt">VERROUILLER MON PICK</Btn>
      </div>
    </div>
  );
}

/* ── PREDICT SHEET ── */
function PredictSheet({open, matchId, onClose, onConfirm, t}){
  const m = MATCHES.find(x=>x.id===matchId) || MATCHES[0];
  const home = TEAMS[m.home], away = TEAMS[m.away];
  const [pick, setPick] = useState('home');
  const [stake, setStake] = useState(500);
  const odds = pick==='home'?2.10:pick==='draw'?3.40:3.20;
  const win = Math.round(stake*odds);
  if (!open) return null;
  return (
    <div onClick={onClose} style={{position:'absolute',inset:0,zIndex:70,background:'rgba(0,0,0,.7)',backdropFilter:'blur(8px)',display:'flex',alignItems:'flex-end',animation:'fadeIn 200ms'}}>
      <div onClick={e=>e.stopPropagation()} style={{
        width:'100%',background:C.bg2,borderRadius:'24px 24px 0 0',padding:'12px 18px 28px',
        animation:'sheetUp 320ms cubic-bezier(.2,.8,.2,1)',
        boxShadow:'0 -24px 60px rgba(0,0,0,.6), 0 -1px 0 rgba(255,255,255,.06)'
      }}>
        <div style={{width:38,height:4,background:'rgba(255,255,255,.2)',borderRadius:2,margin:'4px auto 16px'}}/>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14}}>
          <h2 className="f-display" style={{fontSize:24,color:C.ink,letterSpacing:'-.01em'}}>VERROUILLE TON PICK</h2>
          <button onClick={onClose} className="press" style={{width:32,height:32,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:'none',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}>
            <Icon name="x" size={16} color={C.ink}/>
          </button>
        </div>

        {/* match strip */}
        <div style={{display:'flex',alignItems:'center',gap:10,padding:'10px 12px',borderRadius:10,background:C.bg3,marginBottom:18}}>
          <TeamCrest {...home} size={22}/>
          <span className="f-bebas" style={{fontSize:13,color:C.ink,flex:1}}>{home.n}</span>
          <span className="f-mono" style={{fontSize:11,color:C.ink3}}>VS</span>
          <span className="f-bebas" style={{fontSize:13,color:C.ink,flex:1,textAlign:'right'}}>{away.n}</span>
          <TeamCrest {...away} size={22}/>
        </div>

        {/* options */}
        <div style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.15em',marginBottom:8}}>RÉSULTAT FINAL</div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:18}}>
          {[{k:'home',l:home.code,o:2.10},{k:'draw',l:'NUL',o:3.40},{k:'away',l:away.code,o:3.20}].map(opt=>(
            <button key={opt.k} onClick={()=>setPick(opt.k)} className="press" style={{
              padding:'14px 8px',borderRadius:12,border:`2px solid ${pick===opt.k?C.red:'rgba(255,255,255,.08)'}`,
              background:pick===opt.k?`linear-gradient(135deg, ${C.red}22, ${C.bg3})`:C.bg3,cursor:'pointer',
              transition:'all 150ms'
            }}>
              <div className="f-display" style={{fontSize:18,color:C.ink,letterSpacing:'-.01em'}}>{opt.l}</div>
              <div className="f-mono" style={{fontSize:13,color:pick===opt.k?C.acid:C.ink2,fontWeight:700,marginTop:2}}>{opt.o.toFixed(2)}</div>
            </button>
          ))}
        </div>

        {/* stake */}
        <div style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.15em',marginBottom:8}}>{t.risk}</div>
        <div style={{padding:14,borderRadius:12,background:C.bg3,marginBottom:14}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:10,marginBottom:14}}>
            <Icon name="coin" size={28} color={C.gold}/>
            <input type="number" value={stake} onChange={e=>setStake(Math.max(0,+e.target.value||0))}
              className="f-display" style={{
                background:'transparent',border:'none',outline:'none',color:C.ink,
                fontSize:42,letterSpacing:'-.02em',width:160,textAlign:'center'
              }}/>
          </div>
          <div style={{display:'grid',gridTemplateColumns:'repeat(4,1fr)',gap:6}}>
            {[100,500,1000,'MAX'].map(v=>(
              <button key={v} onClick={()=>setStake(v==='MAX'?12340:v)} className="press" style={{
                padding:'8px 4px',borderRadius:8,background:'rgba(255,255,255,.05)',border:'1px solid rgba(255,255,255,.08)',
                ...T.mono,fontSize:11,color:C.ink2,fontWeight:700,cursor:'pointer'
              }}>{typeof v==='number'?v.toLocaleString():v}</button>
            ))}
          </div>
        </div>

        {/* summary */}
        <div style={{display:'flex',justifyContent:'space-between',alignItems:'center',padding:'14px 16px',borderRadius:12,background:`linear-gradient(135deg, ${C.acid}11, transparent), ${C.bg3}`,border:`1px solid ${C.acid}33`,marginBottom:16}}>
          <div>
            <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.15em',marginBottom:2}}>{t.toWin}</div>
            <Coin value={win} size="lg" color={C.acid}/>
          </div>
          <div style={{textAlign:'right'}}>
            <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.15em',marginBottom:2}}>{t.odds}</div>
            <div className="f-display" style={{fontSize:24,color:C.ink,letterSpacing:'-.01em'}}>{odds.toFixed(2)}</div>
          </div>
        </div>

        <Btn variant="primary" full onClick={onConfirm} icon="bolt">{t.confirm}</Btn>
      </div>
    </div>
  );
}

/* ── WIN MODAL ── */
function WinModal({onClose, t}){
  const [count, setCount] = useState(0);
  const target = 1850;
  useEffect(()=>{
    const start=Date.now(),dur=900;
    const id=setInterval(()=>{
      const p=Math.min((Date.now()-start)/dur,1);
      setCount(Math.round(target*(1-Math.pow(1-p,3))));
      if(p>=1)clearInterval(id);
    },24);
    return ()=>clearInterval(id);
  },[]);
  return (
    <div onClick={onClose} style={{position:'absolute',inset:0,zIndex:90,background:'rgba(0,0,0,.85)',backdropFilter:'blur(12px)',display:'flex',alignItems:'center',justifyContent:'center',animation:'fadeIn 250ms'}}>
      <Confetti count={50}/>
      <RingBurst/>
      <CoinFly/>
      <div onClick={e=>e.stopPropagation()} style={{
        width:'88%',maxWidth:340,padding:'32px 24px',borderRadius:24,
        background:`linear-gradient(180deg, ${C.acid}22 0%, ${C.bg2} 100%)`,
        border:`2px solid ${C.acid}`,boxShadow:`0 0 80px ${C.acid}66, 0 24px 80px rgba(0,0,0,.8)`,
        textAlign:'center',position:'relative',animation:'scaleIn 400ms cubic-bezier(.2,.8,.2,1)'
      }}>
        <div style={{...T.mono,fontSize:11,color:C.acid,letterSpacing:'.3em',marginBottom:12}}>● PICK GAGNÉ</div>
        <h1 className="f-display" style={{fontSize:64,color:C.ink,letterSpacing:'-.03em',lineHeight:.9}}>
          T'AS<br/><span style={{color:C.acid}}>EXPLOSÉ.</span>
        </h1>
        <div style={{margin:'24px 0 6px',display:'flex',alignItems:'center',justifyContent:'center',gap:8}}>
          <div style={{animation:'coinSpin 1.4s ease-in-out 1'}}>
            <Icon name="coin" size={36} color={C.gold}/>
          </div>
          <span className="f-display" style={{fontSize:54,color:C.gold,letterSpacing:'-.03em',
            textShadow:`0 0 30px ${C.gold}88`,
            animation:'coinPopBig 700ms ease-out'}}>+{count.toLocaleString()}</span>
        </div>
        <div style={{...T.mono,fontSize:11,color:C.ink2,marginBottom:22,letterSpacing:'.1em'}}>AJOUTÉS À TON WALLET</div>

        {/* mini stats */}
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:24}}>
          <div style={{padding:'10px 6px',borderRadius:10,background:'rgba(0,0,0,.3)'}}>
            <div style={{...T.mono,fontSize:8,color:C.ink3,letterSpacing:'.1em'}}>STREAK</div>
            <div className="f-display" style={{fontSize:20,color:C.hot,marginTop:2}}>+1</div>
          </div>
          <div style={{padding:'10px 6px',borderRadius:10,background:'rgba(0,0,0,.3)'}}>
            <div style={{...T.mono,fontSize:8,color:C.ink3,letterSpacing:'.1em'}}>RANG</div>
            <div className="f-display" style={{fontSize:20,color:C.gold,marginTop:2}}>↑3</div>
          </div>
          <div style={{padding:'10px 6px',borderRadius:10,background:'rgba(0,0,0,.3)'}}>
            <div style={{...T.mono,fontSize:8,color:C.ink3,letterSpacing:'.1em'}}>XP</div>
            <div className="f-display" style={{fontSize:20,color:C.acid,marginTop:2}}>+200</div>
          </div>
        </div>

        <Btn variant="acid" full onClick={onClose} icon="arrow">CONTINUER LA SÉRIE</Btn>
      </div>
    </div>
  );
}

/* ── LEADERBOARD ── editorial podium */
function LeaderboardScreen({t, onTipster}){
  const [tab,setTab] = useState('global');
  const top3 = TIPSTERS.slice(0,3);
  return (
    <div className="scr-enter" style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:100,background:`radial-gradient(ellipse at top, ${C.gold}11 0%, transparent 60%), ${C.bg}`}}>
      <div style={{padding:'52px 18px 8px'}}>
        <div style={{...T.mono,fontSize:10,color:C.gold,letterSpacing:'.2em',marginBottom:4}}>● LIVE RANKING</div>
        <h1 className="f-display" style={{fontSize:54,color:C.ink,letterSpacing:'-.025em',lineHeight:.9}}>
          LE<br/><span style={{color:C.gold}}>TROPHÉE.</span>
        </h1>
        <p style={{...T.body,fontSize:13,color:C.ink2,marginTop:8}}>Saison 14 · finit dans <span style={{color:C.acid,fontWeight:700}}>4j 12h</span></p>
      </div>

      {/* tabs */}
      <div style={{padding:'14px 18px 18px',display:'flex',gap:6}}>
        {[['global','GLOBAL'],['friends','AMIS'],['country','🇫🇷 FRANCE']].map(([k,l])=>(
          <button key={k} onClick={()=>setTab(k)} className="press" style={{
            ...T.bebas,fontSize:11,padding:'8px 14px',borderRadius:99,border:'none',cursor:'pointer',
            background:tab===k?C.ink:'rgba(255,255,255,.04)',color:tab===k?'#000':C.ink2,letterSpacing:'.1em',fontWeight:600
          }}>{l}</button>
        ))}
      </div>

      {/* PODIUM — editorial big card style */}
      <div style={{padding:'0 18px 22px'}}>
        <div className="grain" style={{
          position:'relative',padding:'24px 18px 18px',borderRadius:20,overflow:'hidden',
          background:`linear-gradient(180deg, transparent 0%, rgba(245,197,24,.08) 60%, rgba(0,0,0,.5) 100%), url(${IMG.trophy}) center/cover`,
          aspectRatio:'4/4',
          boxShadow:`0 24px 60px rgba(0,0,0,.6), 0 0 0 1px ${C.gold}33`
        }}>
          <div style={{position:'absolute',inset:0,background:'rgba(0,0,0,.55)'}}/>
          <div style={{position:'relative',zIndex:2,height:'100%',display:'flex',flexDirection:'column'}}>
            <div style={{...T.mono,fontSize:10,color:C.gold,letterSpacing:'.2em',marginBottom:14,textShadow:'0 1px 4px #000'}}>● TOP 3 · CETTE SEMAINE</div>
            <div style={{flex:1,display:'flex',alignItems:'flex-end',justifyContent:'center',gap:8}}>
              {[top3[1],top3[0],top3[2]].map((tp,i)=>{
                const rank = i===0?2:i===1?1:3;
                const c = rank===1?C.gold:rank===2?'#C0C0C0':'#CD7F32';
                const h = rank===1?'100%':rank===2?'72%':'54%';
                return (
                  <div key={tp.id} onClick={()=>onTipster(tp.id)} style={{flex:1,cursor:'pointer',display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
                    <Avatar src={tp.avatar} size={rank===1?64:48} division={tp.division}/>
                    <div className="f-bebas" style={{fontSize:13,color:C.ink,letterSpacing:'.04em',textAlign:'center',textShadow:'0 1px 4px #000'}}>{tp.handle}</div>
                    <div className="press" style={{
                      width:'100%',height:h,minHeight:50,
                      background:`linear-gradient(180deg, ${c}88 0%, ${c}22 100%)`,
                      borderRadius:'12px 12px 0 0',border:`1px solid ${c}`,
                      display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'flex-start',padding:'10px 4px',
                      boxShadow:rank===1?`0 -8px 32px ${c}88, inset 0 1px 0 ${c}`:'none'
                    }}>
                      <div className="f-display" style={{fontSize:rank===1?38:28,color:c,letterSpacing:'-.02em',textShadow:'0 1px 4px #000'}}>{rank}</div>
                      <Coin value={tp.wins*200} size="sm" color={C.ink}/>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </div>

      {/* REST OF LEADERBOARD */}
      <div style={{padding:'0 18px'}}>
        <div style={{display:'flex',flexDirection:'column',gap:6}}>
          {TIPSTERS.slice(1).concat([
            {id:'r4',name:'Julien K.',handle:'@julien_k',avatar:'https://i.pravatar.cc/150?u=julien',wins:425,wr:67,streak:5,division:'CAPTAIN',country:'🇫🇷'},
            {id:'r5',name:'Emma L.',handle:'@emma_l',avatar:'https://i.pravatar.cc/150?u=emma',wins:398,wr:65,streak:3,division:'CAPTAIN',country:'🇧🇪'},
            {id:'r6',name:'Thomas R.',handle:'@thomas_r',avatar:'https://i.pravatar.cc/150?u=tom',wins:356,wr:63,streak:2,division:'STARTER',country:'🇫🇷'},
          ]).map((tp,i)=>(
            <div key={tp.id} onClick={()=>onTipster(tp.id)} className="press tilt" style={{display:'flex',alignItems:'center',gap:12,padding:'10px 14px',borderRadius:12,background:C.bg2,border:'1px solid rgba(255,255,255,.04)',cursor:'pointer'}}>
              <span className="f-display" style={{fontSize:22,color:C.ink3,minWidth:32,letterSpacing:'-.01em'}}>{i+4}</span>
              <Avatar src={tp.avatar} size={40} division={tp.division}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{display:'flex',alignItems:'center',gap:4}}>
                  <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.04em'}}>{tp.handle}</span>
                  {tp.verified && <Icon name="verified" size={11} color={C.blue}/>}
                </div>
                <div style={{...T.mono,fontSize:10,color:C.ink3,marginTop:1}}>{tp.country||'🌍'} · {tp.division}</div>
              </div>
              <div style={{textAlign:'right'}}>
                <div className="f-display" style={{fontSize:18,color:C.acid,letterSpacing:'-.01em'}}>{tp.wr}<span style={{fontSize:9,opacity:.6}}>%</span></div>
                <Streak days={tp.streak} size="sm"/>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* sticky YOUR rank */}
      <div style={{position:'absolute',bottom:84,left:14,right:14,zIndex:25,padding:'12px 14px',borderRadius:14,
        background:`linear-gradient(135deg, ${C.red}33, ${C.bg2})`,
        border:`1px solid ${C.red}66`,
        boxShadow:`0 12px 36px ${C.red}33, 0 16px 48px rgba(0,0,0,.6)`,
        display:'flex',alignItems:'center',gap:12}}>
        <span className="f-display" style={{fontSize:30,color:C.red,letterSpacing:'-.02em',minWidth:48}}>#42</span>
        <Avatar src="https://i.pravatar.cc/100?u=me" size={36} division="CAPTAIN"/>
        <div style={{flex:1}}>
          <div className="f-bebas" style={{fontSize:13,color:C.ink,letterSpacing:'.04em'}}>TOI · MAXIME G.</div>
          <div style={{...T.mono,fontSize:10,color:C.ink2}}>72% WIN · <Streak days={7} size="sm"/></div>
        </div>
        <div style={{textAlign:'right'}}>
          <div style={{...T.mono,fontSize:9,color:C.acid,letterSpacing:'.1em'}}>↑3 RANGS</div>
          <Coin value={840} size="sm" color={C.acid}/>
        </div>
      </div>
    </div>
  );
}

/* ── SOCIAL / TIPSTERS feed ── */
function SocialScreen({t, onTipster}){
  return (
    <div className="scr-enter" style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:100}}>
      <div style={{padding:'52px 18px 12px'}}>
        <div style={{...T.mono,fontSize:10,color:C.acid,letterSpacing:'.2em',marginBottom:4}}>● LE FEED</div>
        <h1 className="f-display" style={{fontSize:54,color:C.ink,letterSpacing:'-.025em',lineHeight:.9}}>
          QUI MISE<br/><span style={{color:C.acid}}>QUOI ?</span>
        </h1>
      </div>

      {/* search */}
      <div style={{padding:'14px 18px'}}>
        <div style={{display:'flex',alignItems:'center',gap:10,padding:'12px 14px',borderRadius:99,background:C.bg2,border:'1px solid rgba(255,255,255,.06)'}}>
          <Icon name="search" size={16} color={C.ink3}/>
          <input placeholder="Cherche un tipster, équipe, match..." style={{flex:1,background:'transparent',border:'none',outline:'none',color:C.ink,...T.body,fontSize:13}}/>
        </div>
      </div>

      {/* tipsters reels — square */}
      <div style={{padding:'8px 18px 18px'}}>
        <div style={{display:'flex',alignItems:'baseline',justifyContent:'space-between',marginBottom:10}}>
          <h3 className="f-display" style={{fontSize:18,color:C.ink,letterSpacing:'-.01em'}}>EN FORME 🔥</h3>
          <span style={{...T.mono,fontSize:10,color:C.ink3,letterSpacing:'.1em'}}>72H</span>
        </div>
        <div style={{display:'flex',gap:8,overflowX:'auto',marginRight:-18,paddingRight:18}}>
          {TIPSTERS.map(tp=>(
            <div key={tp.id} onClick={()=>onTipster(tp.id)} className="press" style={{flexShrink:0,width:74,cursor:'pointer',textAlign:'center'}}>
              <div style={{position:'relative',width:74,height:74,borderRadius:'50%',padding:3,
                background:`conic-gradient(from 0deg, ${C.acid}, ${C.red}, ${C.gold}, ${C.acid})`,
                marginBottom:6}}>
                <img src={tp.avatar} style={{width:'100%',height:'100%',borderRadius:'50%',border:`2px solid ${C.bg}`,objectFit:'cover'}}/>
              </div>
              <div style={{...T.mono,fontSize:10,color:C.ink,fontWeight:700,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tp.handle}</div>
            </div>
          ))}
        </div>
      </div>

      {/* feed cards */}
      <div style={{padding:'0 18px',display:'flex',flexDirection:'column',gap:12}}>
        {FEED.map(f=>(
          <div key={f.id} className="press tilt" style={{borderRadius:16,overflow:'hidden',background:C.bg2,border:'1px solid rgba(255,255,255,.06)',cursor:'pointer'}}>
            {/* header */}
            <div style={{padding:'14px 14px 8px',display:'flex',alignItems:'center',gap:10}}>
              <Avatar src={f.t.avatar} size={42} division={f.t.division}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{display:'flex',alignItems:'center',gap:4}}>
                  <span className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.04em'}}>{f.t.handle}</span>
                  {f.t.verified && <Icon name="verified" size={12} color={C.blue}/>}
                </div>
                <div style={{...T.mono,fontSize:10,color:C.ink3,marginTop:1}}>{f.time} · {f.match}</div>
              </div>
              {f.status==='live' && <LivePill min="56"/>}
            </div>
            {/* pick */}
            <div style={{padding:'4px 14px 12px'}}>
              <div className="f-display" style={{fontSize:22,color:C.ink,letterSpacing:'-.01em',lineHeight:1.05,marginBottom:8}}>
                "{f.bet}"
              </div>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <Pill color={C.acid} bg={`${C.acid}15`}><span style={{...T.mono,fontWeight:800,letterSpacing:'.1em'}}>COTE {f.odds.toFixed(2)}</span></Pill>
                <Pill color={C.gold} bg={`${C.gold}15`}><Icon name="coin" size={10} color={C.gold}/><span style={{...T.mono,fontWeight:800,letterSpacing:'.1em'}}>{f.stake} R</span></Pill>
                <span style={{flex:1}}/>
                <span style={{...T.mono,fontSize:11,color:C.hot,fontWeight:800}}>🔥 {f.heat}</span>
              </div>
            </div>
            {/* actions bar */}
            <div style={{display:'flex',borderTop:'1px solid rgba(255,255,255,.05)'}}>
              <button className="press" style={{flex:1,padding:'12px',background:'none',border:'none',color:C.ink2,...T.bebas,fontSize:11,cursor:'pointer',letterSpacing:'.1em',fontWeight:600}}>♥ TAIL ({f.heat})</button>
              <div style={{width:1,background:'rgba(255,255,255,.05)'}}/>
              <button className="press" style={{flex:1,padding:'12px',background:'none',border:'none',color:C.acid,...T.bebas,fontSize:11,cursor:'pointer',letterSpacing:'.1em',fontWeight:600}}>↗ COPY PICK</button>
              <div style={{width:1,background:'rgba(255,255,255,.05)'}}/>
              <button className="press" style={{flex:1,padding:'12px',background:'none',border:'none',color:C.ink2,...T.bebas,fontSize:11,cursor:'pointer',letterSpacing:'.1em',fontWeight:600}}>💬 12</button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ── TIPSTER PROFILE ── */
function TipsterScreen({tipsterId, onBack, t}){
  const tp = TIPSTERS.find(x=>x.id===tipsterId) || TIPSTERS[0];
  const [following, setFollowing] = useState(false);
  return (
    <div className="scr-enter" style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:100,background:C.bg}}>
      {/* HERO photo */}
      <div className="grain" style={{position:'relative',aspectRatio:'4/3',
        background:`linear-gradient(180deg, rgba(0,0,0,.3) 0%, transparent 30%, rgba(10,10,12,.95) 100%), url(${tp.avatar.replace('150','600')}) center/cover`}}>
        <button onClick={onBack} className="press" style={{position:'absolute',top:52,left:18,width:38,height:38,borderRadius:'50%',background:'rgba(0,0,0,.5)',border:'1px solid rgba(255,255,255,.2)',backdropFilter:'blur(20px)',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}>
          <Icon name="back" size={18} color={C.ink}/>
        </button>
        <div style={{position:'absolute',top:52,right:18,display:'flex',gap:8}}>
          <button onClick={()=>setFollowing(!following)} className="press" style={{
            ...T.bebas,fontSize:12,padding:'10px 18px',borderRadius:99,border:'none',cursor:'pointer',
            background:following?C.ink:C.red,color:following?'#000':'#fff',letterSpacing:'.08em',fontWeight:700,
            boxShadow:`0 4px 16px ${(following?C.ink:C.red)}55`
          }}>{following?'SUIVI ✓':'+ SUIVRE'}</button>
        </div>

        <div style={{position:'absolute',bottom:18,left:18,right:18}}>
          <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:6}}>
            <Pill color={tp.division==='ULTRA'?C.gold:tp.division==='CAPTAIN'?C.red:C.ink2} bg="rgba(0,0,0,.6)"><span style={{...T.mono,fontWeight:800}}>{tp.division}</span></Pill>
            <span style={{...T.mono,fontSize:10,color:C.ink2}}>{tp.country}</span>
          </div>
          <div style={{display:'flex',alignItems:'baseline',gap:8}}>
            <h1 className="f-display" style={{fontSize:42,color:C.ink,letterSpacing:'-.025em',lineHeight:.9,textShadow:'0 2px 12px #000'}}>{tp.name.toUpperCase()}</h1>
            {tp.verified && <Icon name="verified" size={20} color={C.blue}/>}
          </div>
          <div style={{...T.mono,fontSize:12,color:C.ink2,marginTop:4}}>{tp.handle} · {tp.followers} followers</div>
        </div>
      </div>

      {/* STATS strip */}
      <div style={{padding:'18px',display:'grid',gridTemplateColumns:'repeat(4,1fr)',gap:8}}>
        {[
          {l:'WIN',v:tp.wr+'%',c:C.acid},
          {l:'PICKS',v:tp.wins,c:C.ink},
          {l:'STREAK',v:tp.streak,c:C.hot,fl:true},
          {l:'ROI',v:'+24%',c:C.gold},
        ].map((s,i)=>(
          <div key={i} style={{padding:'10px 8px',borderRadius:12,background:C.bg2,border:'1px solid rgba(255,255,255,.06)',textAlign:'center'}}>
            <div style={{...T.mono,fontSize:9,color:C.ink3,letterSpacing:'.1em',marginBottom:4}}>{s.l}</div>
            {s.fl?<Streak days={s.v}/>:<div className="f-display" style={{fontSize:20,color:s.c,letterSpacing:'-.01em'}}>{s.v}</div>}
          </div>
        ))}
      </div>

      {/* recent picks */}
      <div style={{padding:'4px 18px 0'}}>
        <h3 className="f-display" style={{fontSize:18,color:C.ink,letterSpacing:'-.01em',marginBottom:10}}>PICKS RÉCENTS</h3>
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {[
            {bet:'PSG > 1.5 buts', odds:1.85, won:true, gain:925, time:'Hier'},
            {bet:'Both teams to score', odds:1.62, won:true, gain:486, time:'Hier'},
            {bet:'Salah à marquer', odds:2.40, won:false, gain:-500, time:'Lun'},
            {bet:'Bayern clean sheet', odds:2.10, won:true, gain:630, time:'Dim'},
          ].map((p,i)=>(
            <div key={i} className="press tilt" style={{display:'flex',alignItems:'center',gap:12,padding:12,borderRadius:12,background:C.bg2,border:`1px solid ${p.won?C.acid:C.red}22`}}>
              <div style={{width:36,height:36,borderRadius:10,background:p.won?`${C.acid}22`:`${C.red}22`,border:`1px solid ${p.won?C.acid:C.red}55`,display:'flex',alignItems:'center',justifyContent:'center'}}>
                <Icon name={p.won?'check':'x'} size={16} color={p.won?C.acid:C.red}/>
              </div>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...T.body,fontSize:13,color:C.ink,fontWeight:600}}>{p.bet}</div>
                <div style={{...T.mono,fontSize:10,color:C.ink3,marginTop:2}}>{p.time} · cote {p.odds}</div>
              </div>
              <div className="f-mono" style={{fontSize:14,fontWeight:800,color:p.won?C.acid:C.red}}>{p.gain>0?'+':''}{p.gain}</div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

/* ── PROFILE ── */
function ProfileScreen({t, streak, onWin}){
  return (
    <div className="scr-enter" style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:100}}>
      {/* HERO card — your "player card" */}
      <div style={{padding:'52px 18px 18px'}}>
        <div className="grain" style={{position:'relative',padding:'20px',borderRadius:20,overflow:'hidden',
          background:`linear-gradient(135deg, ${C.red}33 0%, ${C.bg2} 60%, ${C.purple}22 100%)`,
          border:`1px solid ${C.red}55`,
          boxShadow:`0 24px 60px rgba(0,0,0,.6), 0 0 40px ${C.red}33`
        }}>
          <div style={{display:'flex',alignItems:'center',gap:14,marginBottom:14}}>
            <Avatar src="https://i.pravatar.cc/200?u=me" size={72} division="CAPTAIN" status="online"/>
            <div style={{flex:1,minWidth:0}}>
              <Pill color={C.red} bg="rgba(20,231,184,.15)"><span style={{...T.mono,fontWeight:800}}>CAPTAIN</span></Pill>
              <h2 className="f-display" style={{fontSize:30,color:C.ink,letterSpacing:'-.02em',marginTop:6,lineHeight:.95}}>MAXIME G.</h2>
              <div style={{...T.mono,fontSize:11,color:C.ink2,marginTop:2}}>@max_picks · 🇫🇷 Paris</div>
            </div>
          </div>
          {/* xp bar */}
          <div style={{marginBottom:14}}>
            <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
              <span style={{...T.mono,fontSize:9,color:C.ink2,letterSpacing:'.15em'}}>CAPTAIN → ULTRA</span>
              <span style={{...T.mono,fontSize:10,color:C.acid,fontWeight:700}}>1840 / 2500 XP</span>
            </div>
            <div style={{height:8,borderRadius:99,background:'rgba(0,0,0,.4)',overflow:'hidden',position:'relative'}}>
              <div style={{height:'100%',width:'73%',background:`linear-gradient(90deg, ${C.red}, ${C.gold})`,boxShadow:`0 0 12px ${C.gold}88`,animation:'barLoad 1s cubic-bezier(.2,.8,.2,1)'}}>
                <div style={{position:'absolute',inset:0,background:'linear-gradient(90deg, transparent, rgba(255,255,255,.3), transparent)',animation:'shimmer 2s linear infinite'}}/>
              </div>
            </div>
          </div>
          <div style={{display:'grid',gridTemplateColumns:'repeat(4,1fr)',gap:8}}>
            {[
              {l:'PICKS',v:847},
              {l:'WIN',v:'72%',c:C.acid},
              {l:'STREAK',v:streak,fl:true,c:C.hot},
              {l:'COINS',v:'12.3K',c:C.gold},
            ].map((s,i)=>(
              <div key={i} style={{textAlign:'center',padding:'8px 4px',borderRadius:8,background:'rgba(0,0,0,.3)'}}>
                <div style={{...T.mono,fontSize:8,color:C.ink3,letterSpacing:'.1em',marginBottom:2}}>{s.l}</div>
                {s.fl?<div style={{display:'flex',justifyContent:'center'}}><Streak days={s.v} size="md"/></div>:<div className="f-display" style={{fontSize:18,color:s.c||C.ink,letterSpacing:'-.01em'}}>{s.v}</div>}
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* form last 7 */}
      <div style={{padding:'0 18px 18px'}}>
        <h3 className="f-display" style={{fontSize:16,color:C.ink,letterSpacing:'-.01em',marginBottom:10}}>FORME · 7 DERNIERS</h3>
        <div style={{display:'flex',gap:6}}>
          {['W','W','L','W','D','W','W'].map((r,i)=>{
            const c = r==='W'?C.acid:r==='L'?C.red:C.warn;
            return (<div key={i} style={{flex:1,minHeight:36,borderRadius:8,
              background:`${c}18`,border:`1px solid ${c}55`,
              display:'flex',alignItems:'center',justifyContent:'center',
              ...T.bebas,fontSize:13,color:c,fontWeight:700,letterSpacing:'.06em'}}>{r}</div>);
          })}
        </div>
      </div>

      {/* trigger win demo + actions */}
      <div style={{padding:'0 18px',display:'flex',flexDirection:'column',gap:10}}>
        <Btn variant="acid" full onClick={onWin} icon="bolt">🎉 SIMULER UNE VICTOIRE</Btn>
        {[
          {l:'WALLET',sub:'12,340 R',i:'coin',c:C.gold},
          {l:'BOUTIQUE',sub:'5 packs disponibles',i:'star',c:C.purple},
          {l:'INVITER',sub:'+500 R par ami',i:'plus',c:C.acid},
          {l:'PARAMÈTRES',sub:'Compte, langue, notifs',i:'arrow',c:C.ink2},
        ].map((it,i)=>(
          <div key={i} className="press tilt" style={{display:'flex',alignItems:'center',gap:14,padding:14,borderRadius:12,background:C.bg2,border:'1px solid rgba(255,255,255,.06)',cursor:'pointer'}}>
            <div style={{width:42,height:42,borderRadius:10,background:`${it.c}18`,border:`1px solid ${it.c}44`,display:'flex',alignItems:'center',justifyContent:'center'}}>
              <Icon name={it.i} size={18} color={it.c}/>
            </div>
            <div style={{flex:1}}>
              <div className="f-bebas" style={{fontSize:14,color:C.ink,letterSpacing:'.06em'}}>{it.l}</div>
              <div style={{...T.mono,fontSize:10,color:C.ink3,marginTop:2}}>{it.sub}</div>
            </div>
            <Icon name="arrow" size={16} color={C.ink3}/>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ═══ APP SHELL ════════════════════════════════════════════════════════ */
const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "lang": "fr",
  "reduceMotion": false,
  "streak": 7,
  "screen": "home"
}/*EDITMODE-END*/;

function App(){
  const [tw, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const [screen, setScreen] = useState(tw.screen||'home');
  const [matchId, setMatchId] = useState('m1');
  const [tipsterId, setTipsterId] = useState('t1');
  const [predictOpen, setPredictOpen] = useState(false);
  const [winOpen, setWinOpen] = useState(false);

  useEffect(()=>{ if (screen!==tw.screen) setTweak('screen', screen); }, [screen]);
  useEffect(()=>{ if (tw.screen && tw.screen!==screen) setScreen(tw.screen); }, [tw.screen]);

  const lang = tw.lang||'fr';
  const t = STR[lang]||STR.fr;
  const dir = lang==='ar'?'rtl':'ltr';

  useEffect(()=>{
    document.documentElement.lang = lang;
    document.documentElement.dir = dir;
  }, [lang, dir]);

  const onMatch = (id)=>{ setMatchId(id); setScreen('match'); };
  const onPredict = (id)=>{ setMatchId(id); setPredictOpen(true); };
  const onTipster = (id)=>{ setTipsterId(id); setScreen('tipster'); };
  const onWin = ()=>{
    setPredictOpen(false);
    if (navigator.vibrate) navigator.vibrate([10,30,20,40,30]);
    setTimeout(()=>setWinOpen(true), 200);
  };

  const showTabs = ['home','social','leaderboard','profile','bets'].includes(screen);

  const renderScreen = () => {
    switch (screen){
      case 'home': return <HomeScreen t={t} streak={tw.streak} onMatch={onMatch} onTipster={onTipster} onWin={onWin} onPredict={onPredict} onScreen={setScreen}/>;
      case 'match': return <MatchScreen matchId={matchId} onBack={()=>setScreen('home')} onPredict={()=>setPredictOpen(true)} t={t}/>;
      case 'leaderboard': return <LeaderboardScreen t={t} onTipster={onTipster}/>;
      case 'social': return <SocialScreen t={t} onTipster={onTipster}/>;
      case 'tipster': return <TipsterScreen tipsterId={tipsterId} onBack={()=>setScreen('social')} t={t}/>;
      case 'profile': return <ProfileScreen t={t} streak={tw.streak} onWin={()=>{setWinOpen(true);if(navigator.vibrate)navigator.vibrate([10,30,20,40,30]);}}/>;
      case 'bets': return <SocialScreen t={t} onTipster={onTipster}/>;
      default: return <HomeScreen t={t} streak={tw.streak} onMatch={onMatch} onTipster={onTipster} onWin={onWin} onPredict={onPredict} onScreen={setScreen}/>;
    }
  };

  return (
    <div className={tw.reduceMotion?'rm-on':''} style={{
      width:'100vw',height:'100vh',display:'flex',alignItems:'center',justifyContent:'center',
      background:'radial-gradient(ellipse at 50% 30%, #1a0a0a 0%, #000 70%)',
      overflow:'hidden',position:'relative'
    }}>
      <div dir={dir} style={{
        position:'relative',width:390,height:844,borderRadius:54,overflow:'hidden',
        background:C.bg, border:'10px solid #0a0a0c',
        boxShadow:'0 0 0 2px #1a1a1c, 0 40px 100px rgba(0,0,0,.8), 0 0 80px rgba(20,231,184,.1)',
        flexShrink:0
      }}>
        {/* status bar */}
        <div style={{position:'absolute',top:0,left:0,right:0,height:47,zIndex:50,display:'flex',alignItems:'flex-end',justifyContent:'space-between',padding:'0 28px 8px',pointerEvents:'none'}}>
          <span style={{...T.mono,fontSize:14,color:C.ink,fontWeight:700}}>9:41</span>
          <div style={{position:'absolute',top:11,left:'50%',transform:'translateX(-50%)',width:120,height:32,borderRadius:99,background:'#000'}}/>
          <div style={{display:'flex',alignItems:'center',gap:6}}>
            <svg width="17" height="11" viewBox="0 0 17 11" fill={C.ink}><rect x="0" y="7" width="3" height="4" rx="1"/><rect x="5" y="5" width="3" height="6" rx="1"/><rect x="10" y="2" width="3" height="9" rx="1"/></svg>
            <svg width="27" height="12" viewBox="0 0 27 12"><rect x="0" y="0" width="22" height="12" rx="3" fill="none" stroke={C.ink} strokeOpacity=".4"/><rect x="2" y="2" width="18" height="8" rx="1.5" fill={C.ink}/></svg>
          </div>
        </div>

        {/* screen */}
        <div style={{position:'absolute',inset:0,zIndex:2}} key={screen}>
          {renderScreen()}
        </div>

        {/* home indicator */}
        <div style={{position:'absolute',bottom:8,left:'50%',transform:'translateX(-50%)',width:134,height:5,borderRadius:99,background:C.ink,opacity:.85,zIndex:60,pointerEvents:'none'}}/>

        {/* tab bar */}
        {showTabs && <TabBar active={screen} onChange={setScreen} t={t}/>}

        {/* sheets */}
        <PredictSheet open={predictOpen} matchId={matchId} onClose={()=>setPredictOpen(false)} onConfirm={onWin} t={t}/>
        {winOpen && <WinModal onClose={()=>setWinOpen(false)} t={t}/>}
      </div>

      {/* tweaks */}
      <TweaksPanel title="Tweaks">
        <TweakSection title="Demo">
          <TweakSelect label="Screen" value={tw.screen||'home'} onChange={v=>{setTweak('screen',v);setScreen(v);}}
            options={[
              {value:'home',label:'Home (cinematic)'},
              {value:'match',label:'Match — full hero'},
              {value:'social',label:'Social feed'},
              {value:'tipster',label:'Tipster profile'},
              {value:'leaderboard',label:'Leaderboard podium'},
              {value:'profile',label:'My profile'},
            ]}/>
          <TweakButton onClick={()=>{setWinOpen(true);if(navigator.vibrate)navigator.vibrate([10,30,20,40,30]);}}>🎉 Trigger win celebration</TweakButton>
          <TweakButton onClick={()=>setPredictOpen(true)}>📲 Open prediction sheet</TweakButton>
        </TweakSection>
        <TweakSection title="Locale">
          <TweakRadio label="Language" value={tw.lang||'fr'} onChange={v=>setTweak('lang',v)}
            options={[{value:'fr',label:'FR'},{value:'en',label:'EN'},{value:'ar',label:'AR'}]}/>
        </TweakSection>
        <TweakSection title="Vibe">
          <TweakToggle label="Reduce motion" value={!!tw.reduceMotion} onChange={v=>setTweak('reduceMotion',v)}/>
          <TweakSlider label="Streak (days)" min={0} max={30} step={1} value={tw.streak??7} onChange={v=>setTweak('streak',v)}/>
        </TweakSection>
      </TweaksPanel>
    </div>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
