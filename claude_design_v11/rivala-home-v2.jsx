
const { useState, useEffect } = React;

// ─── STREAK BANNER ────────────────────────────────────────────────────────────
function StreakBanner({ days }) {
  return (
    <div style={{ margin:'8px 16px 0',borderRadius:16,backdropFilter:'blur(12px)',WebkitBackdropFilter:'blur(12px)',background:'rgba(245,165,36,0.09)',border:'1px solid rgba(245,165,36,0.3)',padding:'11px 14px',display:'flex',alignItems:'center',gap:10,animation:'fadeSlideUp 0.4s ease-out both' }}>
      <svg width="20" height="22" viewBox="0 0 20 24" fill={T.warn} style={{ flexShrink:0,animation:'flamePulse 0.7s ease-in-out infinite alternate' }}>
        <path d="M10 1C10 1 3 8 3 14a7 7 0 0 0 14 0c0-2.5-1.2-4.2-2.4-5.8C13.6 10.5 12.8 11 12 11S10 7 10 1z"/>
        <path d="M10 14c0 0-2 1.5-2 3a2 2 0 0 0 4 0c0-1.5-2-3-2-3z" fill="rgba(245,165,36,0.4)"/>
      </svg>
      <div style={{ flex:1 }}>
        <div style={{ color:T.warn,fontFamily:'Space Grotesk',fontWeight:800,fontSize:14 }}>
          Streak de <span style={{ fontFamily:'JetBrains Mono' }}>{days}</span> jours — Continue !
        </div>
        <div style={{ color:'rgba(245,165,36,0.6)',fontFamily:'Inter',fontSize:12,marginTop:1 }}>+50 coins si tu joues ce soir</div>
      </div>
      <div style={{ textAlign:'right',flexShrink:0 }}>
        <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:16,lineHeight:1 }}>+50</div>
        <div style={{ color:'rgba(245,165,36,0.55)',fontFamily:'Inter',fontSize:10 }}>coins</div>
      </div>
    </div>
  );
}

// ─── LIVE RIVALRY HERO ────────────────────────────────────────────────────────
function LiveRivalryHero({ match, onPredict }) {
  return (
    <div style={{ margin:'12px 16px 0',borderRadius:22,overflow:'hidden',position:'relative',cursor:'pointer',
      boxShadow:`0 0 0 1.5px ${T.primary}66,0 0 40px rgba(20,231,184,0.18),0 12px 40px rgba(0,0,0,0.5)` }}
      onClick={onPredict}>
      {/* Animated sweep border */}
      <div style={{ position:'absolute',inset:-3,borderRadius:25,zIndex:0,background:`conic-gradient(from 0deg,${T.primary}EE,${T.accent}AA,${T.purple}66,${T.primary}EE)`,animation:'liveSweep 2.5s linear infinite' }}/>
      {/* Stadium backdrop */}
      <div style={{ position:'absolute',inset:2,borderRadius:22,zIndex:1,
        background:`radial-gradient(ellipse at 50% -15%,rgba(20,231,184,0.28) 0%,transparent 55%),radial-gradient(ellipse at 10% 40%,rgba(255,255,255,0.08) 0%,transparent 40%),radial-gradient(ellipse at 90% 40%,rgba(255,255,255,0.08) 0%,transparent 40%),linear-gradient(180deg,#0b2535 0%,#071018 100%)` }}/>
      <div style={{ position:'relative',zIndex:2,padding:'16px 18px 14px' }}>
        {/* Label */}
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14 }}>
          <div style={{ display:'flex',alignItems:'center',gap:6 }}>
            <span style={{ width:6,height:6,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>
            <span style={{ color:T.primary,fontFamily:'Space Grotesk',fontWeight:800,fontSize:11,letterSpacing:2,textTransform:'uppercase' }}>Live Rivalry</span>
          </div>
          <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10,textTransform:'uppercase',letterSpacing:1 }}>{match.comp}</span>
        </div>
        {/* Score block */}
        <div style={{ display:'flex',alignItems:'center',gap:12,marginBottom:14 }}>
          <div style={{ flex:1,display:'flex',flexDirection:'column',alignItems:'center',gap:6 }}>
            <TeamCrest name={match.home} color={match.hc} size={46}/>
            <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,textAlign:'center' }}>{match.home}</span>
          </div>
          <div style={{ textAlign:'center',flexShrink:0 }}>
            <div style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:46,color:'#fff',lineHeight:1,letterSpacing:2,animation:'scoreGlow 3s ease-in-out infinite' }}>
              {match.hs}<span style={{ color:T.muted,fontSize:28,fontWeight:400 }}> – </span>{match.as}
            </div>
            <div style={{ display:'inline-flex',alignItems:'center',gap:5,marginTop:6,background:'rgba(20,231,184,0.12)',border:`1px solid ${T.primary}44`,borderRadius:20,padding:'4px 10px' }}>
              <span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>
              <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>LIVE {match.min}'</span>
            </div>
          </div>
          <div style={{ flex:1,display:'flex',flexDirection:'column',alignItems:'center',gap:6 }}>
            <TeamCrest name={match.away} color={match.ac} size={46}/>
            <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,textAlign:'center' }}>{match.away}</span>
          </div>
        </div>
        {/* CTA */}
        <ArenaButton onClick={onPredict} style={{ borderRadius:12,fontSize:14,padding:'12px 20px' }}>
          FAIRE MA PRÉDICTION →
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── ACTIVE PICK CARD ─────────────────────────────────────────────────────────
function ActivePickCard({ pick }) {
  const isWin  = pick.result==='win';
  const isPend = pick.result==='pending';
  const resColor = isWin?T.profit:isPend?T.warn:T.loss;
  return (
    <ArenaCard level="subtle" padding={12} animate={false} style={{ minWidth:168,flexShrink:0 }}>
      <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8 }}>
        <span style={{ color:T.muted,fontFamily:'Inter',fontSize:10,textTransform:'uppercase',letterSpacing:0.8 }}>{pick.comp}</span>
        <span style={{ color:resColor,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10,background:`${resColor}15`,border:`1px solid ${resColor}33`,borderRadius:6,padding:'1px 6px' }}>
          {isPend?'EN COURS':isWin?'GAGNÉ':'PERDU'}
        </span>
      </div>
      <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13,marginBottom:4 }}>{pick.home} vs {pick.away}</div>
      <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:8 }}>{pick.pickLabel}</div>
      <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center' }}>
        <div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Mise</div>
          <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>⚡{pick.stake}</div>
        </div>
        <div style={{ textAlign:'right' }}>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>{isPend?'Potentiel':'Résultat'}</div>
          <div style={{ color:resColor,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>{isPend?`+${pick.reward}`:(isWin?`+${pick.reward}`:`−${pick.stake}`)}</div>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── DERBY COUNTDOWN ─────────────────────────────────────────────────────────
function DerbyCard({ match, onPredict }) {
  const [sec,setSec] = useState(18*3600+42*60+7);
  useEffect(()=>{ const id=setInterval(()=>setSec(s=>Math.max(0,s-1)),1000); return()=>clearInterval(id); },[]);
  const h=Math.floor(sec/3600), m=Math.floor((sec%3600)/60), s=sec%60;
  const p=n=>String(n).padStart(2,'0');
  return (
    <div style={{ margin:'0 16px',animation:'fadeSlideUp 0.4s ease-out both',animationDelay:'0.06s' }}>
      <ArenaCard level="heavy" glow={`${T.primary}55`} padding={18}>
        <div style={{ textAlign:'center',marginBottom:14 }}>
          <span style={{ color:T.primary,fontFamily:'Space Grotesk',fontWeight:800,fontSize:10,letterSpacing:2.5,textTransform:'uppercase' }}>{match.comp} · Prochain match</span>
        </div>
        <div style={{ display:'flex',alignItems:'center',gap:14,marginBottom:16 }}>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.hc} size={50}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:11,marginBottom:8 }}>Dem. 20:00</div>
            <div style={{ display:'flex',gap:5 }}>
              {[[p(h),'H'],[p(m),'M'],[p(s),'S']].map(([v,l])=>(
                <div key={l} style={{ background:T.s3,borderRadius:10,padding:'6px 8px',textAlign:'center',minWidth:38,border:'1px solid rgba(255,255,255,0.06)' }}>
                  <div style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:17,color:T.fg,lineHeight:1 }}>{v}</div>
                  <div style={{ fontFamily:'Inter',fontSize:8,color:T.muted,marginTop:2 }}>{l}</div>
                </div>
              ))}
            </div>
          </div>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.ac} size={50}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.away}</div>
          </div>
        </div>
        <ArenaButton onClick={onPredict} style={{ fontSize:14,padding:'13px 20px' }}>Verrouiller ma prédiction</ArenaButton>
      </ArenaCard>
    </div>
  );
}

// ─── TRENDING TIPSTER ROW ─────────────────────────────────────────────────────
function TrendingRow({ tipster, pick }) {
  const [following,setFollowing]=useState(false);
  return (
    <ArenaCard level="subtle" padding={12} animate={false} style={{ minWidth:200,flexShrink:0 }}>
      <div style={{ display:'flex',alignItems:'center',gap:8,marginBottom:8 }}>
        <RivalaAvatar seed={tipster.name} division={tipster.division} size={34}/>
        <div style={{ flex:1,minWidth:0 }}>
          <div style={{ display:'flex',alignItems:'center',gap:4 }}>
            <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>{tipster.handle}</span>
            <svg width="11" height="11" viewBox="0 0 24 24" fill={T.accent}><path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
          </div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:1 }}>Vient de verrouiller</div>
        </div>
        <DivisionBadge division={tipster.division} size="xs"/>
      </div>
      <div style={{ background:'rgba(20,231,184,0.06)',border:`1px solid ${T.primary}22`,borderRadius:10,padding:'8px 10px',marginBottom:8 }}>
        <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12 }}>{pick.match}</div>
        <div style={{ color:T.primary,fontFamily:'Inter',fontSize:11,marginTop:2 }}>{pick.pick} <span style={{ color:T.muted }}>· ×{pick.odds}</span></div>
      </div>
      <button onClick={()=>setFollowing(f=>!f)} style={{ width:'100%',padding:'6px 0',borderRadius:8,background:following?'rgba(20,231,184,0.15)':'transparent',border:`1px solid ${following?T.primary:'rgba(255,255,255,0.1)'}`,color:following?T.primary:T.muted,fontFamily:'Inter',fontWeight:500,fontSize:11,cursor:'pointer' }}>
        {following?'✓ Suivi':'+ Suivre'}
      </button>
    </ArenaCard>
  );
}

// ─── FRIENDS ACTIVITY ────────────────────────────────────────────────────────
function FriendsActivity() {
  const friends = [
    { name:'AtlasLion93',division:'legend'  },
    { name:'KingPredik', division:'elite'   },
    { name:'DzFootball', division:'ultra'   },
    { name:'NileStar',   division:'starter' },
  ];
  return (
    <ArenaCard level="subtle" padding={14} animate={false}>
      <div style={{ display:'flex',alignItems:'center',gap:-8 }}>
        {friends.slice(0,4).map((f,i)=>(
          <div key={f.name} style={{ marginLeft: i>0?-10:0,zIndex:4-i,position:'relative' }}>
            <RivalaAvatar seed={f.name} division={f.division} size={34}/>
          </div>
        ))}
        <div style={{ marginLeft:8,flex:1 }}>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:600,fontSize:12 }}>4 amis jouent maintenant</div>
          <div style={{ display:'flex',alignItems:'center',gap:4,marginTop:3 }}>
            <span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>
            <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontSize:10,fontWeight:600 }}>En train de verrouiller...</span>
          </div>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── LIVE MATCH ROW ───────────────────────────────────────────────────────────
function LiveMatchRow({ match, onClick }) {
  const isLive = match.status==='live';
  const statusColor = isLive?T.primary:T.muted;
  return (
    <div onClick={onClick} style={{ display:'flex',alignItems:'center',gap:12,padding:'12px 14px',borderRadius:14,background:T.s3,border:`1px solid ${isLive?T.primary+'33':'rgba(255,255,255,0.05)'}`,cursor:'pointer',marginBottom:8,
      boxShadow:isLive?`0 0 16px rgba(20,231,184,0.08)`:undefined }}>
      <div style={{ display:'flex',alignItems:'center',gap:6,minWidth:60 }}>
        {isLive&&<span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>}
        <span style={{ color:statusColor,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>
          {isLive?`LIVE ${match.min}'`:match.time}
        </span>
      </div>
      <div style={{ flex:1,display:'flex',alignItems:'center',gap:8,overflow:'hidden' }}>
        <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:600,fontSize:13,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis' }}>
          {match.home} {(isLive||match.status==='settled')?`${match.hs}–${match.as}`:''} {match.away}
        </span>
        <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10,flexShrink:0 }}>{match.preds.toLocaleString()} locking</span>
      </div>
      <button onClick={e=>{e.stopPropagation();onClick();}} style={{ padding:'6px 14px',borderRadius:8,background:'transparent',border:`1px solid ${T.primary}44`,color:T.primary,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,cursor:'pointer',flexShrink:0 }}>Predict</button>
    </div>
  );
}

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────
const TRENDING_DATA = [
  { tipster:TIPSTERS[0], pick:{ match:'Wydad vs Raja', pick:'Wydad Win',  odds:'1.85' } },
  { tipster:TIPSTERS[1], pick:{ match:'Al-Ahly vs Zamalek', pick:'+2.5 buts', odds:'1.60' } },
  { tipster:TIPSTERS[2], pick:{ match:'Maroc vs Algérie', pick:'BTTS: Oui', odds:'1.72' } },
];

const ACTIVE_PICKS = [
  { id:1, comp:'BOTOLA PRO', home:'Wydad',  away:'Raja',   pickLabel:'Wydad Win · ×1.85', stake:250, reward:462, result:'pending' },
  { id:2, comp:'EGYPT CL',   home:'Al-Ahly',away:'Zamalek',pickLabel:'+2.5 buts · ×1.60', stake:100, reward:160, result:'win'    },
];

function HomeScreen({ onMatchTap, onNavigate, streakActive=true }) {
  const live     = MATCHES.filter(m=>m.status==='live');
  const upcoming = MATCHES.filter(m=>m.status==='upcoming');

  return (
    <div data-screen-label="01 Home" style={{ height:'100%',overflowY:'auto',overflowX:'hidden',paddingBottom:90 }}>

      {/* ── Sticky header ── */}
      <div style={{ position:'sticky',top:0,zIndex:50,display:'flex',alignItems:'center',gap:8,padding:'13px 16px',backdropFilter:'blur(24px)',WebkitBackdropFilter:'blur(24px)',background:'rgba(5,14,18,0.9)',borderBottom:'0.5px solid rgba(255,255,255,0.05)' }}>
        <div style={{ flex:1 }}><RivalaLogo size="md"/></div>
        <CoinChip balance={2450}/>
        <div style={{ position:'relative',cursor:'pointer',padding:4 }}>
          <BellIcon/>
          <div style={{ position:'absolute',top:4,right:4,width:7,height:7,borderRadius:'50%',background:T.primary,border:`1.5px solid ${T.bg}` }}/>
        </div>
        <RivalaAvatar seed="ZizouFan93" division="captain" size={32}/>
      </div>

      {/* Streak */}
      {streakActive&&<StreakBanner days={5}/>}

      {/* ── LIVE RIVALRY hero ── */}
      <LiveRivalryHero match={live[0]} onPredict={()=>onMatchTap(live[0])}/>

      {/* ── ACTIVE PICKS ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Active Picks" onAction={()=>{}} actionLabel="Tout voir"/>
      </div>
      <div style={{ display:'flex',gap:10,padding:'0 16px 4px',overflowX:'auto' }}>
        {ACTIVE_PICKS.map(p=><ActivePickCard key={p.id} pick={p}/>)}
      </div>

      {/* ── TRENDING NOW ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Trending Now" onAction={()=>onNavigate(1)} accent/>
      </div>
      <div style={{ display:'flex',gap:10,padding:'0 16px 4px',overflowX:'auto' }}>
        {TRENDING_DATA.map((d,i)=><TrendingRow key={i} tipster={d.tipster} pick={d.pick}/>)}
      </div>

      {/* ── FRIENDS ACTIVITY ── */}
      <div style={{ padding:'16px 16px 0' }}>
        <SectionHeader title="Activité des amis"/>
        <FriendsActivity/>
      </div>

      {/* ── Derby card ── */}
      <div style={{ padding:'20px 0 0' }}>
        <div style={{ padding:'0 16px' }}><SectionHeader title="Ton derby"/></div>
        <DerbyCard match={MATCHES[2]} onPredict={()=>onMatchTap(MATCHES[2])}/>
      </div>

      {/* ── Live matches ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="En ce moment" onAction={()=>onNavigate(2)}/>
        {[...live,...upcoming].slice(0,4).map(m=>(
          <LiveMatchRow key={m.id} match={m} onClick={()=>onMatchTap(m)}/>
        ))}
      </div>
    </div>
  );
}

window.HomeScreen = HomeScreen;
