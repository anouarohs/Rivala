
const { useState, useEffect } = React;

// ─── SLIDER BG HELPER ─────────────────────────────────────────────────────────
const sliderBg = (v,min,max) => {
  const p = ((v-min)/(max-min))*100;
  return `linear-gradient(90deg, ${T.primary} ${p}%, #1A2A37 ${p}%)`;
};

// ─── STREAK BANNER ────────────────────────────────────────────────────────────
function StreakBanner({ days }) {
  return (
    <div style={{ margin:'8px 16px 0',borderRadius:16,backdropFilter:'blur(16px)',WebkitBackdropFilter:'blur(16px)',background:'rgba(245,165,36,0.09)',border:'1px solid rgba(245,165,36,0.32)',padding:'11px 14px',display:'flex',alignItems:'center',gap:10,animation:'fadeSlideUp 0.4s ease-out both' }}>
      <svg width="20" height="24" viewBox="0 0 20 24" fill={T.warn} style={{ flexShrink:0,animation:'flamePulse 0.75s ease-in-out infinite alternate' }}>
        <path d="M10 1C10 1 3 8 3 14a7 7 0 0 0 14 0c0-2.5-1.2-4.2-2.4-5.8C13.6 10.5 12.8 11 12 11S10 7 10 1z"/>
        <circle cx="10" cy="16" r="2" fill="rgba(245,165,36,0.4)"/>
      </svg>
      <div style={{ flex:1 }}>
        <div style={{ color:T.warn,fontFamily:'Space Grotesk',fontWeight:800,fontSize:14,letterSpacing:0.3 }}>
          Streak <span style={{ fontFamily:'JetBrains Mono' }}>{days}</span> jours — Continue !
        </div>
        <div style={{ color:'rgba(245,165,36,0.65)',fontFamily:'Inter',fontSize:12,marginTop:1 }}>
          Il te reste 1 connexion pour garder ta flamme
        </div>
      </div>
      <div style={{ textAlign:'right',flexShrink:0 }}>
        <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:17,lineHeight:1 }}>+50</div>
        <div style={{ color:'rgba(245,165,36,0.5)',fontFamily:'Inter',fontSize:9,marginTop:1 }}>COINS</div>
      </div>
    </div>
  );
}

// ─── LIVE HERO CARD ───────────────────────────────────────────────────────────
function LiveHeroCard({ match, onPredict }) {
  const [viewCount] = useState(match.viewers??312);
  return (
    <div style={{ position:'relative',borderRadius:22,overflow:'hidden',cursor:'pointer',
      boxShadow:`0 0 0 2px rgba(20,231,184,0.7),0 0 50px rgba(20,231,184,0.2),0 16px 48px rgba(0,0,0,0.6)`,
      margin:'0 16px' }} onClick={onPredict}>
      {/* Conic ring */}
      <div style={{ position:'absolute',inset:-3,borderRadius:25,zIndex:0,
        background:'conic-gradient(from var(--angle,0deg),#14E7B8,#1FD5FF,#A46EF0,#050E12,#14E7B8)',
        animation:'conicSpin 2.8s linear infinite' }}/>
      {/* Stadium bg */}
      <div style={{ position:'absolute',inset:2,borderRadius:21,overflow:'hidden',zIndex:1 }}>
        <img src={IMAGES.stadium1} style={{ width:'100%',height:'100%',objectFit:'cover',opacity:0.28 }} alt="stadium" loading="lazy"/>
        <div style={{ position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(5,14,18,0.5) 0%,rgba(5,14,18,0.75) 55%,rgba(5,14,18,0.95) 100%)' }}/>
      </div>
      <div style={{ position:'relative',zIndex:2,padding:'14px 18px 16px' }}>
        {/* Top row */}
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14 }}>
          <div style={{ display:'flex',alignItems:'center',gap:6,background:'rgba(255,68,68,0.15)',border:'1px solid rgba(255,68,68,0.4)',borderRadius:20,padding:'4px 10px' }}>
            <span style={{ width:6,height:6,borderRadius:'50%',background:'#FF4444',display:'inline-block',animation:'pulseOpacity 1s ease-in-out infinite' }}/>
            <span style={{ color:'#FF6B6B',fontFamily:'Space Grotesk',fontWeight:800,fontSize:10,letterSpacing:1.5 }}>LIVE</span>
            <span style={{ color:'rgba(255,107,107,0.7)',fontFamily:'JetBrains Mono',fontSize:10 }}>{match.min}'</span>
          </div>
          <div style={{ display:'flex',alignItems:'center',gap:4 }}>
            <svg width="11" height="11" viewBox="0 0 24 24" fill={T.muted}><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
            <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>{(viewCount).toLocaleString()} live</span>
          </div>
        </div>
        {/* Score */}
        <div style={{ display:'flex',alignItems:'center',gap:12,marginBottom:16 }}>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.hc} size={50}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,marginTop:6 }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center',minWidth:80 }}>
            <div style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:50,color:'#fff',lineHeight:1,letterSpacing:3,animation:'scoreGlow 3s ease-in-out infinite' }}>
              {match.hs}<span style={{ color:T.muted,fontWeight:300,fontSize:32 }}> – </span>{match.as}
            </div>
            <div style={{ color:T.primary,fontFamily:'JetBrains Mono',fontSize:11,fontWeight:700,marginTop:4 }}>{match.comp}</div>
          </div>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.ac} size={50}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,marginTop:6 }}>{match.away}</div>
          </div>
        </div>
        {/* Crowd pick bar */}
        <div style={{ marginBottom:14 }}>
          <div style={{ display:'flex',justifyContent:'space-between',marginBottom:5 }}>
            <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontSize:10,fontWeight:700 }}>45%</span>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:10 }}>Crowd picks</span>
            <span style={{ color:T.accent,fontFamily:'JetBrains Mono',fontSize:10,fontWeight:700 }}>38%</span>
          </div>
          <div style={{ height:5,borderRadius:3,overflow:'hidden',display:'flex' }}>
            <div style={{ width:'45%',background:`linear-gradient(90deg,${T.primary},${T.primary}BB)` }}/>
            <div style={{ width:'17%',background:T.s3 }}/>
            <div style={{ flex:1,background:`linear-gradient(90deg,${T.accent}BB,${T.accent})` }}/>
          </div>
          <div style={{ display:'flex',justifyContent:'space-between',marginTop:4 }}>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>{match.home}</span>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Nul 17%</span>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>{match.away}</span>
          </div>
        </div>
        <ArenaButton onClick={onPredict} style={{ borderRadius:12,fontSize:14,padding:'13px 20px' }}>
          ⚡ FAIRE MA PRÉDICTION →
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── DERBY COUNTDOWN ─────────────────────────────────────────────────────────
function DerbyCountdown({ match, onPredict }) {
  const [sec,setSec] = useState(18*3600+42*60+7);
  useEffect(()=>{ const id=setInterval(()=>setSec(s=>Math.max(0,s-1)),1000); return()=>clearInterval(id); },[]);
  const h=Math.floor(sec/3600), m=Math.floor((sec%3600)/60), s=sec%60;
  const p=n=>String(n).padStart(2,'0');
  const isUrgent = sec < 30*60;
  return (
    <div style={{ margin:'0 16px',animation:'fadeSlideUp 0.42s ease-out both',animationDelay:'0.07s' }}>
      <ArenaCard level="heavy" glow={isUrgent?`${T.loss}66`:`${T.primary}55`} padding={16}>
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14 }}>
          <span style={{ color:T.primary,fontFamily:'Space Grotesk',fontWeight:800,fontSize:10,letterSpacing:2.5,textTransform:'uppercase' }}>{match.comp} · À venir</span>
          <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>⚡ {match.preds.toLocaleString()} en attente</span>
        </div>
        <div style={{ display:'flex',alignItems:'center',gap:14,marginBottom:14 }}>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.hc} size={48}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,marginTop:5 }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ display:'flex',gap:5,marginBottom:6 }}>
              {[[p(h),'H'],[p(m),'M'],[p(s),'S']].map(([v,l])=>(
                <div key={l} style={{ background:isUrgent?'rgba(217,54,54,0.12)':T.s3,borderRadius:10,padding:'6px 8px',textAlign:'center',minWidth:40,border:`1px solid ${isUrgent?T.loss+'44':'rgba(255,255,255,0.06)'}` }}>
                  <div style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:18,color:isUrgent?T.loss:T.fg,lineHeight:1,animation:isUrgent?'timerPulse 1s ease-in-out infinite':undefined }}>{v}</div>
                  <div style={{ fontFamily:'Inter',fontSize:7,color:T.muted,marginTop:2,letterSpacing:0.5 }}>{l}</div>
                </div>
              ))}
            </div>
            <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>Dem. 20:00</div>
          </div>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.ac} size={48}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,marginTop:5 }}>{match.away}</div>
          </div>
        </div>
        <ArenaButton onClick={onPredict} style={{ fontSize:14,padding:'13px 20px' }}>VERROUILLER MON PICK →</ArenaButton>
      </ArenaCard>
    </div>
  );
}

// ─── ACTIVE PICK CARD ─────────────────────────────────────────────────────────
function ActivePickCard({ pick }) {
  const rc = pick.result==='win'?T.profit:pick.result==='pending'?T.warn:T.loss;
  const rl = pick.result==='win'?'GAGNÉ':pick.result==='pending'?'EN COURS':'PERDU';
  return (
    <ArenaCard level="subtle" padding={12} animate={false} style={{ minWidth:172,flexShrink:0 }}
      glow={pick.result==='win'?`${T.profit}44`:undefined}>
      <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:7 }}>
        <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9,textTransform:'uppercase',letterSpacing:0.8 }}>{pick.comp}</span>
        <span style={{ color:rc,fontFamily:'Space Grotesk',fontWeight:800,fontSize:9,background:`${rc}15`,border:`1px solid ${rc}33`,borderRadius:6,padding:'2px 7px',letterSpacing:0.5 }}>{rl}</span>
      </div>
      <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12,marginBottom:3 }}>{pick.home} vs {pick.away}</div>
      <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:9 }}>{pick.pickLabel}</div>
      <div style={{ display:'flex',justifyContent:'space-between' }}>
        <div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Mise</div>
          <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>⚡{pick.stake}</div>
        </div>
        <div style={{ textAlign:'right' }}>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>{pick.result==='pending'?'Potentiel':'Résultat'}</div>
          <div style={{ color:rc,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:15 }}>
            {pick.result==='pending'?`+${pick.reward}`:pick.result==='win'?`+${pick.reward}`:`−${pick.stake}`}
          </div>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── TRENDING TIPSTER CARD ────────────────────────────────────────────────────
function TrendingTipsterCard({ tipster, pick }) {
  const [following,setFollowing]=useState(false);
  return (
    <div style={{ minWidth:200,flexShrink:0,borderRadius:18,overflow:'hidden',
      background:T.s2,border:`1px solid ${T.primary}44`,
      boxShadow:`0 0 18px rgba(20,231,184,0.1)` }}>
      <div style={{ padding:'13px 13px 0' }}>
        <div style={{ display:'flex',alignItems:'center',gap:8,marginBottom:9 }}>
          <RivalaAvatar seed={tipster.name} division={tipster.division} size={38} photo={tipster.photo}/>
          <div style={{ flex:1,minWidth:0 }}>
            <div style={{ display:'flex',alignItems:'center',gap:4 }}>
              <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12 }}>{tipster.handle}</span>
              <svg width="12" height="12" viewBox="0 0 24 24" fill={T.accent}><path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
            </div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:1 }}>Vient de verrouiller ·<span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:600 }}> {tipster.winRate}% win</span></div>
          </div>
        </div>
        <div style={{ background:'rgba(20,231,184,0.06)',borderRadius:10,padding:'8px 10px',marginBottom:10,border:`1px solid rgba(20,231,184,0.12)` }}>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11 }}>{pick.match}</div>
          <div style={{ color:T.primary,fontFamily:'Inter',fontSize:11,marginTop:2,fontWeight:500 }}>
            <span style={{ fontFamily:'JetBrains Mono',fontWeight:700 }}>Locked in:</span> {pick.pick}
            <span style={{ color:T.muted }}>  ×{pick.odds}</span>
          </div>
        </div>
      </div>
      <button onClick={()=>setFollowing(f=>!f)} style={{ width:'100%',padding:'9px 0',borderRadius:'0 0 18px 18px',background:following?`rgba(20,231,184,0.1)`:'transparent',border:'none',borderTop:`1px solid rgba(255,255,255,0.06)`,color:following?T.primary:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12,cursor:'pointer',letterSpacing:0.5 }}>
        {following?'✓ Suivi':'Follow'}
      </button>
    </div>
  );
}

// ─── FRIENDS ACTIVITY ────────────────────────────────────────────────────────
function FriendsActivity() {
  const friends = [
    { name:'Sarah',   division:'elite',   photo:IMAGES.av2, action:'Locking in...' },
    { name:'Mike',    division:'ultra',   photo:IMAGES.av5, action:'Locking in...' },
    { name:'Chloe',   division:'captain', photo:IMAGES.av4, action:'Locking in...' },
    { name:'Karim',   division:'legend',  photo:IMAGES.av1, action:'Just locked!' },
  ];
  return (
    <ArenaCard level="subtle" padding={13} animate={false}>
      <div style={{ display:'flex',alignItems:'center',gap:10,overflowX:'auto' }}>
        {friends.map((f,i)=>(
          <div key={i} style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:5,flexShrink:0,minWidth:56 }}>
            <div style={{ position:'relative' }}>
              <RivalaAvatar seed={f.name} division={f.division} size={38} photo={f.photo}/>
              <div style={{ position:'absolute',bottom:-1,right:-1,width:10,height:10,borderRadius:'50%',background:T.primary,border:`1.5px solid ${T.bg}` }}/>
            </div>
            <span style={{ color:T.fg,fontFamily:'Inter',fontWeight:500,fontSize:10,whiteSpace:'nowrap' }}>{f.name}</span>
            <span style={{ color:T.primary,fontFamily:'Inter',fontSize:9,whiteSpace:'nowrap' }}>{f.action}</span>
          </div>
        ))}
        <div style={{ flexShrink:0,paddingLeft:8,borderLeft:`1px solid rgba(255,255,255,0.07)` }}>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12 }}>4 amis</div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:2 }}>jouent maintenant</div>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── LIVE MATCH ROW ───────────────────────────────────────────────────────────
function LiveMatchRow({ match, onClick }) {
  const isLive = match.status==='live';
  return (
    <div onClick={onClick} className="rv-card-hover" style={{ display:'flex',alignItems:'center',gap:12,padding:'12px 14px',borderRadius:14,background:T.s3,border:`1px solid ${isLive?T.primary+'44':'rgba(255,255,255,0.05)'}`,cursor:'pointer',marginBottom:8,
      boxShadow:isLive?`0 0 20px rgba(20,231,184,0.08)`:undefined }}>
      <div style={{ minWidth:64,display:'flex',alignItems:'center',gap:5 }}>
        {isLive&&<span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite',flexShrink:0 }}/>}
        <span style={{ color:isLive?T.primary:T.muted,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>
          {isLive?`LIVE ${match.min}'`:match.time}
        </span>
      </div>
      <div style={{ flex:1,overflow:'hidden' }}>
        <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis' }}>
          {match.home} {(isLive||match.status==='settled')?`${match.hs}–${match.as}`:''} {match.away}
        </div>
        <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10,marginTop:2 }}>{match.preds.toLocaleString()} locking</div>
      </div>
      <button onClick={e=>{e.stopPropagation();onClick();}} style={{ padding:'7px 16px',borderRadius:20,background:'transparent',border:`1px solid ${T.primary}55`,color:T.primary,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,cursor:'pointer',flexShrink:0,letterSpacing:0.5 }}>Predict</button>
    </div>
  );
}

// ─── NATION WAR ───────────────────────────────────────────────────────────────
const NATIONS = [
  { flag:'🇲🇦', name:'Maroc',    pts:145800, color:T.primary,  mine:true  },
  { flag:'🇩🇿', name:'Algérie',  pts:132400, color:T.accent,   mine:false },
  { flag:'🇹🇳', name:'Tunisie',  pts:98200,  color:T.warn,     mine:false },
  { flag:'🇪🇬', name:'Égypte',   pts:87500,  color:T.loss,     mine:false },
  { flag:'🇸🇦', name:'Arabie S.',pts:76300,  color:T.profit,   mine:false },
];

function NationWar() {
  const max = NATIONS[0].pts;
  return (
    <ArenaCard level="standard" padding={14} animate={false}>
      {NATIONS.map((n,i)=>(
        <div key={n.name} style={{ display:'flex',alignItems:'center',gap:10,marginBottom:i<NATIONS.length-1?11:0 }}>
          <span style={{ fontSize:14,flexShrink:0 }}>{n.flag}</span>
          <span style={{ fontFamily:'Inter',fontWeight:n.mine?700:400,fontSize:12,color:n.mine?T.fg:T.fg2,width:58,flexShrink:0 }}>{n.name}</span>
          <div style={{ flex:1,height:5,borderRadius:3,background:T.s3,overflow:'hidden' }}>
            <div style={{ height:'100%',borderRadius:3,width:`${(n.pts/max)*100}%`,
              background:i===0?`linear-gradient(90deg,${T.primary},${T.accent})`:n.color,
              transition:'width 1.2s cubic-bezier(0.4,0,0.2,1)' }}/>
          </div>
          <span style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10,color:n.mine?T.primary:T.fg2,width:38,textAlign:'right',flexShrink:0 }}>{(n.pts/1000).toFixed(0)}K</span>
          {n.mine&&<span style={{ color:T.primary,fontSize:8,fontFamily:'Space Grotesk',fontWeight:700 }}>TU</span>}
        </div>
      ))}
    </ArenaCard>
  );
}

// ─── HOME SCREEN ─────────────────────────────────────────────────────────────
const ACTIVE_PICKS = [
  { id:1, comp:'BOTOLA PRO', home:'Wydad',   away:'Raja',    pickLabel:'Wydad Win · ×1.85', stake:250, reward:462, result:'pending' },
  { id:2, comp:'EGYPT CL',   home:'Al-Ahly', away:'Zamalek', pickLabel:'+2.5 buts · ×1.60', stake:100, reward:160, result:'win'     },
  { id:3, comp:'CAN 2026',   home:'Maroc',   away:'Algérie', pickLabel:'Maroc Win · ×2.10', stake:50,  reward:105, result:'pending' },
];

const TRENDING_DATA = [
  { tipster:TIPSTERS[0], pick:{ match:'Wydad vs Raja',        pick:'Wydad Win',   odds:'1.85' } },
  { tipster:TIPSTERS[1], pick:{ match:'Al-Ahly vs Zamalek',   pick:'+2.5 buts',   odds:'1.60' } },
  { tipster:TIPSTERS[2], pick:{ match:'Maroc vs Algérie',     pick:'BTTS: Oui',   odds:'1.72' } },
];

function HomeScreen({ onMatchTap, onNavigate, streakDays=5, showStreak=true }) {
  const live     = MATCHES.filter(m=>m.status==='live');
  const upcoming = MATCHES.filter(m=>m.status==='upcoming');

  return (
    <div data-screen-label="01 Home" style={{ height:'100%',overflowY:'auto',overflowX:'hidden',paddingBottom:90 }}>

      {/* Sticky Header */}
      <div style={{ position:'sticky',top:0,zIndex:50,display:'flex',alignItems:'center',gap:10,padding:'12px 16px',backdropFilter:'blur(26px)',WebkitBackdropFilter:'blur(26px)',background:'rgba(5,14,18,0.92)',borderBottom:'0.5px solid rgba(255,255,255,0.06)' }}>
        <div style={{ flex:1 }}><RivalaLogo size="md"/></div>
        {/* Streak pill */}
        {showStreak&&<div style={{ display:'flex',alignItems:'center',gap:4,background:'rgba(245,165,36,0.13)',border:'1px solid rgba(245,165,36,0.3)',borderRadius:20,padding:'4px 10px' }}>
          <svg width="12" height="14" viewBox="0 0 20 24" fill={T.warn} style={{ animation:'flamePulse 0.7s ease-in-out infinite alternate' }}><path d="M10 1C10 1 3 8 3 14a7 7 0 0 0 14 0c0-2.5-1.2-4.2-2.4-5.8C13.6 10.5 12.8 11 12 11S10 7 10 1z"/></svg>
          <span style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:12 }}>{streakDays}</span>
        </div>}
        <CoinChip balance={2450}/>
        <div style={{ position:'relative',cursor:'pointer',padding:2 }}>
          <BellIcon/>
          <div style={{ position:'absolute',top:2,right:2,width:7,height:7,borderRadius:'50%',background:T.primary,border:`1.5px solid ${T.bg}` }}/>
        </div>
        <RivalaAvatar seed="ZizouFan93" division="captain" size={32} photo={IMAGES.av5}/>
      </div>

      {/* LIVE HERO */}
      <div style={{ padding:'14px 0 0' }}>
        <LiveHeroCard match={live[0]} onPredict={()=>onMatchTap(live[0])}/>
      </div>

      {/* ACTIVE PICKS */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Active Picks" onAction={()=>{}} actionLabel="Tout voir"/>
      </div>
      <div style={{ display:'flex',gap:10,padding:'0 16px 4px',overflowX:'auto' }}>
        {ACTIVE_PICKS.map(p=><ActivePickCard key={p.id} pick={p}/>)}
      </div>

      {/* TRENDING NOW */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Trending Now 🔥" onAction={()=>onNavigate(1)} accent/>
      </div>
      <div style={{ display:'flex',gap:10,padding:'0 16px 4px',overflowX:'auto' }}>
        {TRENDING_DATA.map((d,i)=><TrendingTipsterCard key={i} tipster={d.tipster} pick={d.pick}/>)}
      </div>

      {/* FRIENDS ACTIVITY */}
      <div style={{ padding:'16px 16px 0' }}>
        <SectionHeader title="Amis en action"/>
        <FriendsActivity/>
      </div>

      {/* DERBY */}
      <div style={{ padding:'20px 0 0' }}>
        <div style={{ padding:'0 16px' }}><SectionHeader title="Ton Derby"/></div>
        <DerbyCountdown match={MATCHES[2]} onPredict={()=>onMatchTap(MATCHES[2])}/>
      </div>

      {/* GUERRE DES NATIONS */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Guerre des nations"/>
        <NationWar/>
      </div>

      {/* EN CE MOMENT */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="En ce moment" onAction={()=>onNavigate(2)}/>
        {[...live,...upcoming].map(m=><LiveMatchRow key={m.id} match={m} onClick={()=>onMatchTap(m)}/>)}
      </div>
    </div>
  );
}

window.HomeScreen = HomeScreen;
