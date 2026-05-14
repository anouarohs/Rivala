
const { useState, useEffect } = React;

// ─── MISSIONS / ARENA ─────────────────────────────────────────────────────────
function MissionsScreen() {
  const [resetSec,setResetSec]=useState(4*3600+23*60+17);
  useEffect(()=>{ const id=setInterval(()=>setResetSec(s=>Math.max(0,s-1)),1000); return()=>clearInterval(id); },[]);
  const rh=Math.floor(resetSec/3600), rm=Math.floor((resetSec%3600)/60), rs=resetSec%60;
  const p=n=>String(n).padStart(2,'0');

  const missions=[
    { id:1,icon:'⚽',title:'Prédiction du jour',   desc:"Fais 3 prédictions aujourd'hui",  prog:2,total:3,xp:50, done:false },
    { id:2,icon:'🧠',title:'Quiz de la semaine',   desc:'Réponds à 5 questions de foot',    prog:3,total:5,xp:100,done:false },
    { id:3,icon:'🔥',title:'Streak de 7 jours',    desc:'7 connexions consécutives',        prog:5,total:7,xp:200,done:false },
    { id:4,icon:'🏆',title:'Première victoire',    desc:'Gagne ta première prédiction',     prog:1,total:1,xp:75, done:true  },
    { id:5,icon:'👥',title:'Invite un ami',        desc:'Partage ton lien de parrainage',   prog:0,total:1,xp:120,done:false },
  ];

  return (
    <div data-screen-label="03 Arena" style={{ height:'100%',overflowY:'auto',paddingBottom:90 }}>
      <div style={{ padding:'16px 16px 0' }}>
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:16 }}>
          <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:24 }}>ARENA <span style={{ color:T.warn }}>⚡</span></span>
          <div style={{ display:'flex',alignItems:'center',gap:6,background:T.s3,border:'1px solid rgba(255,255,255,0.07)',borderRadius:12,padding:'7px 12px' }}>
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="2"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:11 }}>Reset </span>
            <span style={{ color:T.fg,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:12 }}>{p(rh)}:{p(rm)}:{p(rs)}</span>
          </div>
        </div>

        {/* XP global bar */}
        <div style={{ marginBottom:22,background:T.s3,borderRadius:14,padding:'12px 14px',border:'1px solid rgba(255,255,255,0.07)' }}>
          <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8 }}>
            <div style={{ display:'flex',alignItems:'center',gap:6 }}>
              <DivisionBadge division="elite" showLabel/>
              <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>Division Elite</span>
            </div>
            <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:11 }}>8,340 / 10,000 XP</span>
          </div>
          <div style={{ height:7,borderRadius:4,background:T.bg,overflow:'visible',position:'relative' }}>
            <div style={{ height:'100%',width:'83.4%',borderRadius:4,background:`linear-gradient(90deg,${T.primary},${T.accent})`,boxShadow:`0 0 14px rgba(20,231,184,0.45)` }}/>
            {/* Overflow hint */}
            <div style={{ position:'absolute',top:0,right:-4,height:'100%',width:8,borderRadius:'0 4px 4px 0',background:`linear-gradient(90deg,${T.accent}44,transparent)`,opacity:0.6 }}/>
          </div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:5 }}>Prochain : <span style={{ color:T.div.legend }}>Legend</span> — encore 1,660 XP</div>
        </div>

        <SectionHeader title="Missions quotidiennes"/>
        <div style={{ display:'flex',flexDirection:'column',gap:10,marginBottom:24 }}>
          {missions.map(m=>(
            <ArenaCard key={m.id} level="subtle" padding={14} animate={false} glow={m.done?`${T.profit}33`:undefined}>
              <div style={{ display:'flex',alignItems:'flex-start',gap:12 }}>
                <div style={{ width:42,height:42,borderRadius:12,flexShrink:0,background:m.done?`rgba(24,200,102,0.14)`:T.s3,border:`1px solid ${m.done?T.profit:'rgba(255,255,255,0.07)'}`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:20 }}>{m.icon}</div>
                <div style={{ flex:1 }}>
                  <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:3 }}>
                    <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>{m.title}</span>
                    <span style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>+{m.xp} XP</span>
                  </div>
                  <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:7 }}>{m.desc}</div>
                  <div style={{ height:4,borderRadius:2,background:T.bg,overflow:'hidden' }}>
                    <div style={{ height:'100%',borderRadius:2,width:`${(m.prog/m.total)*100}%`,background:m.done?T.profit:`linear-gradient(90deg,${T.primary},${T.accent})`,transition:'width 1.2s ease' }}/>
                  </div>
                  <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10,marginTop:3 }}>{m.prog}/{m.total}</div>
                </div>
                {m.done
                  ?<div style={{ flexShrink:0,width:30,height:30,borderRadius:'50%',background:`rgba(24,200,102,0.1)`,border:`1.5px solid ${T.profit}`,display:'flex',alignItems:'center',justifyContent:'center' }}><CheckIcon n={14}/></div>
                  :<button style={{ flexShrink:0,padding:'7px 14px',borderRadius:10,background:`linear-gradient(135deg,${T.primary},${T.accent})`,border:'none',cursor:'pointer',color:T.bg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:11,boxShadow:`0 4px 14px rgba(20,231,184,0.3)` }}>Go</button>
                }
              </div>
            </ArenaCard>
          ))}
        </div>

        <SectionHeader title="Mini-Jeux"/>
        <div style={{ display:'grid',gridTemplateColumns:'1fr 1fr',gap:10 }}>
          {[
            { label:'Tir au But',    sub:'⚡30 / tir',   icon:'⚽',c:T.primary,  locked:false },
            { label:'Roue Fortune',  sub:'⚡×3 chance',  icon:'🎰',c:T.warn,     locked:false },
            { label:'Quiz du Jour',  sub:'+100 XP',      icon:'🧠',c:T.purple,   locked:false },
            { label:'Prédiction ×2', sub:'Division CPT+',icon:'⚡',c:T.accent,   locked:true  },
          ].map(g=>(
            <ArenaCard key={g.label} level="subtle" glow={g.locked?undefined:`${g.c}2A`} padding={14} style={{ cursor:'pointer',textAlign:'center',opacity:g.locked?0.5:1 }}>
              {g.locked&&<div style={{ position:'absolute',top:8,right:8,fontSize:12 }}>🔒</div>}
              <div style={{ fontSize:30,marginBottom:8 }}>{g.icon}</div>
              <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>{g.label}</div>
              <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:2 }}>{g.sub}</div>
            </ArenaCard>
          ))}
        </div>
      </div>
    </div>
  );
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────────
function ProfileScreen() {
  const user={ username:'ZizouFan93',division:'captain',country:'🇲🇦 Maroc',picks:342,wins:232,winRate:68,roi:'+12.4%',streak:5,bestStreak:14,coins:2450,xp:7400,xpMax:10000 };
  const BADGES=[
    { icon:'🏆',name:'Prédicteur Élite', color:T.div.captain, locked:false },
    { icon:'🔥',name:'Streak ×5',        color:T.warn,        locked:false },
    { icon:'⚽',name:'But de l\'année',  color:T.primary,     locked:false },
    { icon:'🧠',name:'Analyste',         color:T.purple,      locked:true  },
    { icon:'🌟',name:'Legend 100',       color:T.div.legend,  locked:true  },
    { icon:'⚡',name:'Flash Pick',       color:T.accent,      locked:true  },
  ];
  const recentPicks=[
    { m:'Wydad vs Raja',    pick:'Wydad Win',  result:'win',  c:'+340' },
    { m:'Maroc vs Algérie', pick:'+2.5 buts',  result:'win',  c:'+280' },
    { m:'PSG vs OM',        pick:'PSG Win',    result:'loss', c:'−100' },
    { m:'Al-Ahly',          pick:'BTTS: Oui',  result:'win',  c:'+175' },
    { m:'Barça vs Real',    pick:'Nul',        result:'win',  c:'+310' },
  ];

  return (
    <div data-screen-label="05 Profil" style={{ height:'100%',overflowY:'auto',paddingBottom:90 }}>
      {/* UHD Header */}
      <div style={{ position:'relative' }}>
        <img src={IMAGES.stadium1} style={{ width:'100%',height:170,objectFit:'cover',opacity:0.25,display:'block' }} alt="" loading="lazy"/>
        <div style={{ position:'absolute',inset:0,background:`linear-gradient(180deg,rgba(5,14,18,0.4) 0%,rgba(5,14,18,0.97) 100%)` }}/>
        <div style={{ position:'absolute',top:12,right:12 }}>
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="1.8" strokeLinecap="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
        </div>
        <div style={{ position:'absolute',bottom:0,left:0,right:0,display:'flex',flexDirection:'column',alignItems:'center',paddingBottom:16 }}>
          <RivalaAvatar seed={user.username} division={user.division} size={80} photo={IMAGES.av5}/>
          <div style={{ display:'flex',alignItems:'center',gap:8,marginTop:10 }}>
            <span style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:20 }}>@{user.username}</span>
            <DivisionBadge division={user.division} showLabel/>
          </div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:13,marginTop:4 }}>{user.country}</div>
        </div>
      </div>

      <div style={{ padding:'0 16px' }}>
        {/* Stats grid 2×3 */}
        <div style={{ display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:16,marginTop:10 }}>
          {[
            { l:'Prédictions', v:user.picks,     c:T.fg      },
            { l:'Win Rate',    v:`${user.winRate}%`,c:T.profit},
            { l:'Streak 🔥',   v:user.streak,    c:T.warn    },
            { l:'Victoires',   v:user.wins,      c:T.profit  },
            { l:'ROI',         v:user.roi,       c:T.profit  },
            { l:'Meilleure S.',v:user.bestStreak, c:T.fg2    },
          ].map(s=>(
            <div key={s.l} style={{ background:T.s3,borderRadius:14,padding:'12px 8px',textAlign:'center',border:'1px solid rgba(255,255,255,0.07)' }}>
              <div style={{ color:s.c,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:20,lineHeight:1 }}>{s.v}</div>
              <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:4 }}>{s.l}</div>
            </div>
          ))}
        </div>

        {/* XP bar */}
        <div style={{ background:T.s3,borderRadius:16,padding:'14px',border:'1px solid rgba(255,255,255,0.07)',marginBottom:16 }}>
          <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8 }}>
            <div style={{ display:'flex',alignItems:'center',gap:6 }}>
              <DivisionBadge division={user.division} showLabel/>
              <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>Captain</span>
            </div>
            <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:11 }}>{user.xp.toLocaleString()} / {user.xpMax.toLocaleString()}</span>
          </div>
          <div style={{ height:6,borderRadius:3,background:T.bg,overflow:'hidden',position:'relative' }}>
            <div style={{ height:'100%',width:`${(user.xp/user.xpMax)*100}%`,background:`linear-gradient(90deg,${T.div.captain},${T.primary})`,boxShadow:`0 0 12px rgba(16,185,129,0.4)`,borderRadius:3 }}/>
          </div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:6 }}>Prochain : <span style={{ color:T.div.ultra }}>Ultra</span> — encore {(user.xpMax-user.xp).toLocaleString()} XP</div>
        </div>

        {/* Hex badges */}
        <SectionHeader title="Mes badges"/>
        <div style={{ display:'flex',gap:12,overflowX:'auto',padding:'4px 0 16px' }}>
          {BADGES.map((b,i)=><HexBadge key={i} icon={b.icon} name={b.name} color={b.color} locked={b.locked}/>)}
        </div>

        {/* Recent picks */}
        <SectionHeader title="Picks récents"/>
        <div style={{ display:'flex',flexDirection:'column',gap:8,marginBottom:16 }}>
          {recentPicks.map((p,i)=>(
            <div key={i} style={{ display:'flex',alignItems:'center',gap:10,padding:'11px 14px',borderRadius:14,background:T.s3,border:`1px solid ${p.result==='win'?T.profit+'22':p.result==='loss'?T.loss+'22':'rgba(255,255,255,0.05)'}` }}>
              <span style={{ fontSize:16 }}>{p.result==='win'?'✅':'❌'}</span>
              <div style={{ flex:1 }}>
                <div style={{ color:T.fg,fontFamily:'Inter',fontWeight:500,fontSize:12 }}>{p.m}</div>
                <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:1 }}>{p.pick}</div>
              </div>
              <span style={{ color:p.result==='win'?T.profit:T.loss,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>{p.c}</span>
            </div>
          ))}
        </div>

        {/* Quick links */}
        {[['📋','Historique des prédictions'],['🏆','Collection de badges'],['⚡','Boutique'],['🎒','Inventaire']].map(([icon,label])=>(
          <div key={label} style={{ display:'flex',alignItems:'center',gap:12,padding:'13px 14px',borderRadius:12,marginBottom:8,background:T.s3,border:'1px solid rgba(255,255,255,0.05)',cursor:'pointer' }}>
            <span style={{ fontSize:18 }}>{icon}</span>
            <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontWeight:500,fontSize:14 }}>{label}</span>
            <ChevRight/>
          </div>
        ))}
        <div style={{ margin:'8px 0 0',padding:'13px 14px',borderRadius:12,background:'rgba(217,54,54,0.07)',border:'1px solid rgba(217,54,54,0.18)',cursor:'pointer',display:'flex',alignItems:'center',gap:12 }}>
          <span style={{ fontSize:18 }}>🚪</span>
          <span style={{ flex:1,color:T.loss,fontFamily:'Inter',fontWeight:500,fontSize:14 }}>Se déconnecter</span>
        </div>
      </div>
    </div>
  );
}

// ─── LEADERBOARD SCREEN ───────────────────────────────────────────────────────
function LeaderboardScreen({ onBack }) {
  const [seg,setSeg]=useState('Global');
  const segs=['Global','Friends','Ma Ligue'];
  const leaders=[
    { rank:1,u:'AtlasLion93',    d:'legend',  pts:48200,trend:'+2',isMe:false,photo:IMAGES.av1 },
    { rank:2,u:'KingPredik',     d:'elite',   pts:41500,trend:'—', isMe:false,photo:IMAGES.av5 },
    { rank:3,u:'FootballGuru',   d:'ultra',   pts:38900,trend:'+1',isMe:false,photo:IMAGES.av6 },
    { rank:4,u:'MaghrebAnalyst', d:'ultra',   pts:34100,trend:'−1',isMe:false,photo:IMAGES.av3 },
    { rank:5,u:'ZizouFan93',     d:'captain', pts:28400,trend:'+3',isMe:true, photo:IMAGES.av5 },
    { rank:6,u:'DzFootball',     d:'captain', pts:24800,trend:'—', isMe:false,photo:null },
    { rank:7,u:'NileStar',       d:'starter', pts:19200,trend:'+1',isMe:false,photo:null },
    { rank:8,u:'PhoenixSA',      d:'starter', pts:15600,trend:'−2',isMe:false,photo:null },
  ];
  const podC=['#D4AF37','#C0C0C0','#CD7F32'];
  const podH=[110,130,90];
  const podOrder=[leaders[1],leaders[0],leaders[2]];
  const podSz=[64,80,56];

  return (
    <div data-screen-label="Leaderboard" style={{ height:'100%',display:'flex',flexDirection:'column' }}>
      {/* Header */}
      <div style={{ display:'flex',alignItems:'center',gap:10,padding:'12px 16px',flexShrink:0,backdropFilter:'blur(22px)',WebkitBackdropFilter:'blur(22px)',background:'rgba(5,14,18,0.95)',borderBottom:'0.5px solid rgba(255,255,255,0.06)' }}>
        <button onClick={onBack} style={{ background:'rgba(255,255,255,0.06)',border:'1px solid rgba(255,255,255,0.1)',borderRadius:10,cursor:'pointer',padding:'5px 8px',display:'flex' }}><BackIcon/></button>
        <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:20,flex:1 }}>CLASSEMENT 🏆</span>
      </div>

      {/* Segments */}
      <div style={{ padding:'12px 16px 0',flexShrink:0 }}>
        <div style={{ display:'flex',gap:6 }}>
          {segs.map(s=>(
            <button key={s} onClick={()=>setSeg(s)} style={{ padding:'7px 14px',borderRadius:99,flex:1,background:seg===s?T.primary:T.s3,border:`1px solid ${seg===s?T.primary:'rgba(255,255,255,0.07)'}`,color:seg===s?T.bg:T.muted,fontFamily:'Space Grotesk',fontWeight:seg===s?800:500,fontSize:12,cursor:'pointer',transition:'all 0.15s' }}>{s}</button>
          ))}
        </div>
      </div>

      {/* 3D Podium */}
      <div style={{ flexShrink:0,padding:'18px 16px 10px',
        background:`radial-gradient(ellipse at 50% 0%,rgba(164,110,240,0.15) 0%,transparent 70%),linear-gradient(180deg,rgba(13,25,36,0.8) 0%,transparent 100%)`,
        borderBottom:'1px solid rgba(255,255,255,0.05)',position:'relative' }}>
        {/* Floating particles */}
        {[...Array(6)].map((_,i)=>(
          <div key={i} style={{ position:'absolute',borderRadius:'50%',background:T.div.elite,opacity:0.4,
            width:3,height:3,
            left:`${20+i*13}%`, top:`${10+i*8}%`,
            animation:`floatUp ${2+i*0.4}s ${i*0.3}s ease-in-out infinite` }}/>
        ))}
        <div style={{ display:'flex',alignItems:'flex-end',justifyContent:'center',gap:6 }}>
          {podOrder.map((l,i)=>(
            <div key={l.u} style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:5 }}>
              <RivalaAvatar seed={l.u} division={l.d} size={podSz[i]} photo={l.photo}/>
              <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,textAlign:'center',maxWidth:72,overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap' }}>{l.u}</span>
              <span style={{ color:podC[i],fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>{(l.pts/1000).toFixed(1)}K</span>
              {/* Podium block */}
              <div style={{ width:74,height:podH[i],borderRadius:'10px 10px 0 0',
                background:`linear-gradient(180deg,${podC[i]}28,${podC[i]}10)`,
                border:`1px solid ${podC[i]}44`,borderBottom:'none',
                display:'flex',alignItems:'flex-start',justifyContent:'center',paddingTop:10,
                boxShadow:`0 -6px 20px ${podC[i]}22` }}>
                <span style={{ color:podC[i],fontFamily:'Space Grotesk',fontWeight:900,fontSize:[24,20,18][i] }}>#{[2,1,3][i]}</span>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* List */}
      <div style={{ flex:1,overflowY:'auto',padding:'10px 16px 70px' }}>
        {leaders.slice(3).map(l=>(
          <div key={l.u} style={{ display:'flex',alignItems:'center',gap:10,padding:'10px 12px',borderRadius:14,marginBottom:7,
            background:l.isMe?'rgba(20,231,184,0.06)':T.s3,
            border:`1px solid ${l.isMe?'rgba(20,231,184,0.22)':'rgba(255,255,255,0.05)'}`,
            boxShadow:l.isMe?`0 0 20px rgba(20,231,184,0.08)`:undefined }}>
            <span style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13,color:T.muted,width:24 }}>#{l.rank}</span>
            <RivalaAvatar seed={l.u} division={l.d} size={32} photo={l.photo}/>
            <div style={{ flex:1 }}>
              <div style={{ display:'flex',alignItems:'center',gap:5 }}>
                <span style={{ color:l.isMe?T.primary:T.fg,fontFamily:'Space Grotesk',fontWeight:l.isMe?700:500,fontSize:13 }}>{l.u}</span>
                {l.isMe&&<span style={{ color:T.muted,fontFamily:'Inter',fontSize:10 }}>(toi)</span>}
              </div>
              <DivisionBadge division={l.d} size="xs"/>
            </div>
            <span style={{ color:T.fg2,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{(l.pts/1000).toFixed(1)}K</span>
            <span style={{ fontFamily:'JetBrains Mono',fontSize:11,fontWeight:700,width:28,textAlign:'right',color:l.trend.startsWith('+')?T.profit:l.trend==='—'?T.muted:T.loss }}>{l.trend}</span>
          </div>
        ))}
      </div>

      {/* YOUR RANK footer */}
      <div style={{ position:'absolute',bottom:0,left:0,right:0,padding:'12px 16px 16px',
        background:`linear-gradient(180deg,transparent,rgba(5,14,18,0.97) 30%)`,
        backdropFilter:'blur(16px)',WebkitBackdropFilter:'blur(16px)',
        borderTop:`1px solid ${T.primary}33` }}>
        <div style={{ background:`rgba(20,231,184,0.09)`,border:`1px solid ${T.primary}33`,borderRadius:14,padding:'10px 14px',display:'flex',alignItems:'center',justifyContent:'space-between' }}>
          <div style={{ display:'flex',alignItems:'center',gap:8 }}>
            <RivalaAvatar seed="ZizouFan93" division="captain" size={32} photo={IMAGES.av5}/>
            <div>
              <div style={{ color:T.primary,fontFamily:'Space Grotesk',fontWeight:800,fontSize:13 }}>Tu es #5</div>
              <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>28,400 pts</div>
            </div>
          </div>
          <div style={{ textAlign:'right' }}>
            <div style={{ color:T.fg,fontFamily:'Inter',fontSize:11 }}>Encore <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700 }}>5,700 pts</span></div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10 }}>pour dépasser #4</div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ─── ONBOARDING ───────────────────────────────────────────────────────────────
function OnboardingScreen({ onDone }) {
  const [slide,setSlide]=useState(0);
  const slides=[
    {
      key:'splash',
      bg:`radial-gradient(ellipse at 50% 35%,rgba(20,231,184,0.22) 0%,rgba(164,110,240,0.12) 40%,transparent 70%)`,
      content: (
        <div style={{ display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',height:'100%',gap:28 }}>
          {/* Conic ring around logo */}
          <div style={{ position:'relative',display:'flex',alignItems:'center',justifyContent:'center' }}>
            <div style={{ position:'absolute',width:160,height:160,borderRadius:'50%',border:`2px solid transparent`,
              background:`conic-gradient(${T.primary},${T.accent},${T.purple},${T.primary}) border-box`,
              WebkitMask:'linear-gradient(#fff 0 0) padding-box, linear-gradient(#fff 0 0)',
              WebkitMaskComposite:'destination-out',
              animation:'conicSpin 4s linear infinite' }}/>
            <div style={{ width:130,height:130,borderRadius:'50%',background:'rgba(20,231,184,0.06)',border:'1px solid rgba(20,231,184,0.2)',display:'flex',alignItems:'center',justifyContent:'center' }}>
              <RivalaLogo size="lg"/>
            </div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:26,letterSpacing:2,lineHeight:1.2 }}>
              {'LA RIVALITÉ\nCOMMENCE ICI'.split('\n').map((l,i)=><div key={i}>{i===1?<span style={{ color:T.primary }}>{l}</span>:l}</div>)}
            </div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:14,marginTop:12,lineHeight:1.5 }}>Le réseau social football MENA-first</div>
          </div>
        </div>
      )
    },
    {
      key:'predict',
      bg:`radial-gradient(ellipse at 20% 50%,rgba(20,231,184,0.15) 0%,transparent 55%)`,
      content: (
        <div style={{ display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',height:'100%',padding:'0 28px',gap:24 }}>
          <div style={{ fontSize:64,animation:'flamePulse 0.8s ease-in-out infinite alternate' }}>⚡</div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:28,lineHeight:1.2 }}>
              Prédit. Gagne.<br/><span style={{ color:T.primary }}>Domine.</span>
            </div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:14,marginTop:14,lineHeight:1.6 }}>
              Fais tes prédictions sur les matchs en direct. Accumule des coins. Monte en division.
            </div>
          </div>
          <div style={{ display:'flex',flexDirection:'column',gap:10,width:'100%' }}>
            {['Prédictions en temps réel','Classements par division','Gains de coins à chaque victoire'].map((b,i)=>(
              <div key={i} style={{ display:'flex',alignItems:'center',gap:10,animation:`fadeSlideUp 0.4s ease-out both`,animationDelay:`${i*0.1}s` }}>
                <div style={{ width:22,height:22,borderRadius:'50%',background:`rgba(20,231,184,0.15)`,border:`1px solid ${T.primary}44`,display:'flex',alignItems:'center',justifyContent:'center' }}>
                  <CheckIcon n={12}/>
                </div>
                <span style={{ color:T.fg,fontFamily:'Inter',fontSize:13 }}>{b}</span>
              </div>
            ))}
          </div>
        </div>
      )
    },
    {
      key:'nation',
      bg:`radial-gradient(ellipse at 80% 50%,rgba(31,213,255,0.15) 0%,transparent 55%)`,
      content: (
        <div style={{ display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',height:'100%',padding:'0 24px',gap:24 }}>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:26,lineHeight:1.2 }}>Rejoins<br/><span style={{ color:T.accent }}>ta nation</span></div>
          </div>
          {/* World map style dots */}
          <div style={{ width:'100%',height:140,position:'relative',borderRadius:16,overflow:'hidden',background:`rgba(7,16,24,0.6)`,border:'1px solid rgba(255,255,255,0.07)' }}>
            {[
              { x:'22%', y:'38%', s:10, c:T.primary, pulse:true  },
              { x:'48%', y:'40%', s: 8, c:T.accent,  pulse:false },
              { x:'55%', y:'35%', s: 6, c:T.primary, pulse:true  },
              { x:'60%', y:'42%', s: 7, c:T.purple,  pulse:false },
              { x:'50%', y:'55%', s: 5, c:T.warn,    pulse:false },
              { x:'35%', y:'45%', s: 9, c:T.primary, pulse:true  },
            ].map((d,i)=>(
              <div key={i} style={{ position:'absolute',left:d.x,top:d.y,width:d.s,height:d.s,borderRadius:'50%',background:d.c,boxShadow:`0 0 10px ${d.c}`,animation:d.pulse?`pulseOpacity 1.5s ease-in-out infinite`:undefined }}/>
            ))}
            <div style={{ position:'absolute',inset:0,display:'flex',alignItems:'center',justifyContent:'center' }}>
              <div style={{ textAlign:'center' }}>
                <div style={{ color:'#fff',fontFamily:'JetBrains Mono',fontWeight:800,fontSize:28 }}>280K+</div>
                <div style={{ color:T.muted,fontFamily:'Inter',fontSize:12 }}>prédicteurs actifs</div>
              </div>
            </div>
          </div>
          <div style={{ color:T.muted,fontFamily:'Inter',fontSize:13,textAlign:'center',lineHeight:1.5 }}>
            MENA · Europe · Monde entier.<br/>Prouve ta valeur sur le terrain.
          </div>
        </div>
      )
    },
    {
      key:'cta',
      bg:`radial-gradient(ellipse at 50% 60%,rgba(20,231,184,0.18) 0%,rgba(164,110,240,0.1) 40%,transparent 70%)`,
      content: (
        <div style={{ display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',height:'100%',padding:'0 24px',gap:20 }}>
          <RivalaLogo size="lg"/>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:26,lineHeight:1.2 }}>Prêt à prouver<br/><span style={{ color:T.primary }}>ta valeur ?</span></div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:14,marginTop:10 }}>Rejoins 280K+ prédicteurs</div>
          </div>
          <div style={{ width:'100%',display:'flex',flexDirection:'column',gap:10 }}>
            <ArenaButton onClick={onDone}>REJOINDRE LA RIVALITÉ</ArenaButton>
            <ArenaButton variant="outline" onClick={onDone}>Connexion</ArenaButton>
            <div style={{ display:'flex',gap:10,justifyContent:'center',marginTop:6 }}>
              {[['🍎','Apple'],['🔍','Google']].map(([icon,label])=>(
                <button key={label} onClick={onDone} style={{ flex:1,padding:'11px 8px',borderRadius:14,background:T.s3,border:'1px solid rgba(255,255,255,0.1)',color:T.fg,fontFamily:'Inter',fontWeight:500,fontSize:13,cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',gap:6 }}>
                  <span>{icon}</span>{label}
                </button>
              ))}
            </div>
          </div>
        </div>
      )
    },
  ];

  const cur = slides[slide];
  return (
    <div style={{ height:'100%',position:'relative',overflow:'hidden',background:T.bg }}>
      <FieldPattern/>
      <div style={{ position:'absolute',inset:0,background:cur.bg,transition:'background 0.6s ease' }}/>
      <div style={{ position:'relative',zIndex:1,height:'100%',display:'flex',flexDirection:'column' }}>
        <div style={{ flex:1,animation:`fadeSlideUp 0.4s ease-out both` }}>
          {cur.content}
        </div>
        {/* Dots + nav */}
        <div style={{ padding:'16px 24px 40px',display:'flex',flexDirection:'column',alignItems:'center',gap:16 }}>
          <div style={{ display:'flex',gap:6 }}>
            {slides.map((_,i)=>(
              <div key={i} onClick={()=>setSlide(i)} style={{ width:i===slide?24:7,height:7,borderRadius:4,background:i===slide?T.primary:'rgba(255,255,255,0.2)',transition:'all 0.3s ease',cursor:'pointer' }}/>
            ))}
          </div>
          <div style={{ display:'flex',gap:10,width:'100%' }}>
            {slide>0&&<button onClick={()=>setSlide(s=>s-1)} style={{ flex:1,padding:'13px',borderRadius:14,background:'transparent',border:'1px solid rgba(255,255,255,0.15)',color:T.fg,fontFamily:'Space Grotesk',fontWeight:600,fontSize:14,cursor:'pointer' }}>←</button>}
            <button onClick={()=>slide<slides.length-1?setSlide(s=>s+1):onDone()} style={{ flex:3,padding:'14px',borderRadius:14,background:`linear-gradient(135deg,${T.primary},${T.accent})`,border:'none',color:T.bg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:14,cursor:'pointer',boxShadow:`0 4px 24px rgba(20,231,184,0.38)` }}>
              {slide<slides.length-1?'Continuer →':'COMMENCER'}
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}

Object.assign(window, { MissionsScreen, ProfileScreen, LeaderboardScreen, OnboardingScreen });
