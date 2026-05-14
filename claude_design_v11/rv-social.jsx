
const { useState } = React;

// ─── EXPLORE ─────────────────────────────────────────────────────────────────
function ExploreScreen({ onTipsterTap }) {
  const [filter, setFilter] = useState('Tous');
  const [search, setSearch] = useState('');
  const filters = ['Tous','Tipsters','Live','Demain','CL','Ligue 1','Premier League'];
  const visible  = TIPSTERS.filter(t=>!search||t.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div data-screen-label="02 Explore" style={{ height:'100%',overflowY:'auto',paddingBottom:90 }}>
      {/* Search */}
      <div style={{ padding:'16px 16px 0' }}>
        <div style={{ display:'flex',alignItems:'center',gap:10,background:T.s3,borderRadius:14,padding:'11px 14px',border:'1px solid rgba(255,255,255,0.07)',marginBottom:12 }}>
          <SearchIcon/>
          <input value={search} onChange={e=>setSearch(e.target.value)}
            placeholder="Chercher tipsters, matchs, ligues..."
            style={{ flex:1,background:'none',border:'none',outline:'none',color:T.fg,fontFamily:'Inter',fontSize:14 }}/>
        </div>
        <div style={{ display:'flex',gap:6,overflowX:'auto',marginBottom:20 }}>
          {filters.map(f=>(
            <button key={f} onClick={()=>setFilter(f)} style={{ padding:'7px 16px',borderRadius:99,flexShrink:0,background:filter===f?T.primary:T.s3,border:`1px solid ${filter===f?T.primary:'rgba(255,255,255,0.07)'}`,color:filter===f?T.bg:T.muted,fontFamily:'Inter',fontWeight:filter===f?700:400,fontSize:12,cursor:'pointer',transition:'all 0.15s' }}>{f}</button>
          ))}
        </div>
        <SectionHeader title="Top Tipsters MENA" onAction={()=>{}}/>
      </div>

      {/* Hero tipster carousel */}
      <div style={{ display:'flex',gap:12,padding:'0 16px 20px',overflowX:'auto' }}>
        {visible.slice(0,3).map((t,i)=><HeroTipsterCard key={t.id} tipster={t} rank={i+1} onClick={()=>onTipsterTap?.(t)}/>)}
      </div>

      {/* Grid */}
      <div style={{ padding:'0 16px' }}>
        <SectionHeader title="Tous les tipsters"/>
        <div style={{ display:'grid',gridTemplateColumns:'1fr 1fr',gap:10 }}>
          {visible.map(t=><TipsterGridCard key={t.id} tipster={t} onClick={()=>onTipsterTap?.(t)}/>)}
        </div>
      </div>
    </div>
  );
}

function HeroTipsterCard({ tipster, rank, onClick }) {
  const [following,setFollowing]=useState(false);
  const rankC = [T.div.elite,'#C0C0C0','#CD7F32'][rank-1]??T.muted;
  return (
    <div onClick={onClick} className="rv-card-hover" style={{ minWidth:168,flexShrink:0,borderRadius:20,overflow:'hidden',background:T.s2,border:`1px solid rgba(255,255,255,0.08)`,cursor:'pointer' }}>
      {/* Header with stadium bg */}
      <div style={{ height:72,position:'relative',overflow:'hidden' }}>
        <img src={IMAGES.stadium1} style={{ width:'100%',height:'100%',objectFit:'cover',opacity:0.25 }} alt="" loading="lazy"/>
        <div style={{ position:'absolute',inset:0,background:'linear-gradient(180deg,transparent,rgba(7,16,24,0.9))' }}/>
        {/* Rank badge */}
        <div style={{ position:'absolute',top:8,left:8,width:22,height:22,borderRadius:'50%',background:rankC,display:'flex',alignItems:'center',justifyContent:'center',fontFamily:'JetBrains Mono',fontWeight:800,fontSize:10,color:T.bg }}>{rank}</div>
        {/* Avatar centered */}
        <div style={{ position:'absolute',bottom:-20,left:'50%',transform:'translateX(-50%)' }}>
          <RivalaAvatar seed={tipster.name} division={tipster.division} size={48} photo={tipster.photo}/>
        </div>
      </div>
      <div style={{ padding:'24px 13px 13px',textAlign:'center' }}>
        <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>{tipster.name}</div>
        <div style={{ marginTop:3,marginBottom:8 }}><DivisionBadge division={tipster.division} size="xs"/></div>
        <div style={{ display:'flex',justifyContent:'space-around',marginBottom:10 }}>
          <div>
            <div style={{ color:T.profit,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:15 }}>{tipster.winRate}%</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Win</div>
          </div>
          <div>
            <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:15 }}>{tipster.streak}</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Streak</div>
          </div>
          <div>
            <div style={{ color:T.fg2,fontFamily:'JetBrains Mono',fontWeight:600,fontSize:14 }}>{tipster.followers}</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Followers</div>
          </div>
        </div>
        <button onClick={e=>{e.stopPropagation();setFollowing(f=>!f);}} style={{ width:'100%',padding:'7px 0',borderRadius:10,background:following?'rgba(20,231,184,0.12)':'transparent',border:`1px solid ${following?T.primary:'rgba(255,255,255,0.1)'}`,color:following?T.primary:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,cursor:'pointer',letterSpacing:0.5 }}>
          {following?'✓ Suivi':'+ Follow'}
        </button>
      </div>
    </div>
  );
}

function TipsterGridCard({ tipster, onClick }) {
  const [following,setFollowing]=useState(false);
  return (
    <ArenaCard level="subtle" padding={12} onClick={onClick}>
      <div style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:7 }}>
        <RivalaAvatar seed={tipster.name} division={tipster.division} size={44} photo={tipster.photo}/>
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:12 }}>{tipster.name}</div>
          <div style={{ marginTop:3 }}><DivisionBadge division={tipster.division} size="xs"/></div>
        </div>
        <div style={{ display:'flex',gap:10 }}>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.profit,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:14 }}>{tipster.winRate}%</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Win</div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.fg2,fontFamily:'JetBrains Mono',fontWeight:600,fontSize:14 }}>{tipster.followers}</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>Followers</div>
          </div>
        </div>
        <button onClick={e=>{e.stopPropagation();setFollowing(f=>!f);}} style={{ width:'100%',padding:'6px 0',borderRadius:8,background:following?'rgba(20,231,184,0.12)':'transparent',border:`1px solid ${following?T.primary:'rgba(255,255,255,0.1)'}`,color:following?T.primary:T.muted,fontFamily:'Inter',fontWeight:600,fontSize:11,cursor:'pointer' }}>
          {following?'✓ Suivi':'Follow'}
        </button>
      </div>
    </ArenaCard>
  );
}

// ─── TIPSTER PROFILE ─────────────────────────────────────────────────────────
function TipsterProfileScreen({ tipster, onBack }) {
  const [following,setFollowing]=useState(false);
  const BADGES=[
    { icon:'🏆',name:'Top Prédicteur', color:T.div.elite,  locked:false },
    { icon:'🔥',name:'Streak ×15',     color:T.warn,       locked:false },
    { icon:'⚡',name:'Flash Pick',     color:T.primary,    locked:false },
    { icon:'🧠',name:'Analyste IA',    color:T.purple,     locked:false },
    { icon:'🛡️',name:'Défenseur',      color:T.accent,     locked:true  },
    { icon:'🌟',name:'Legend',         color:T.div.legend, locked:true  },
  ];
  const recentPicks=[
    { match:'Wydad vs Raja',       pick:'Wydad Win',   result:'win',    coins:'+340' },
    { match:'Maroc vs Algérie',    pick:'+2.5 buts',   result:'win',    coins:'+280' },
    { match:'PSG vs OM',           pick:'PSG Win',     result:'loss',   coins:'−100' },
    { match:'Al-Ahly vs Zamalek',  pick:'BTTS: Oui',   result:'win',    coins:'+175' },
    { match:'Barça vs Real',       pick:'Nul',         result:'pending',coins:'?'    },
  ];

  return (
    <div data-screen-label="Tipster Profile" style={{ height:'100%',overflowY:'auto',paddingBottom:90 }}>
      {/* Stadium header */}
      <div style={{ position:'relative',height:200,overflow:'hidden' }}>
        <img src={IMAGES.stadium3} style={{ width:'100%',height:'100%',objectFit:'cover',opacity:0.35 }} alt="" loading="lazy"/>
        <div style={{ position:'absolute',inset:0,background:`linear-gradient(180deg,rgba(5,14,18,0.5) 0%,rgba(5,14,18,0.95) 100%)` }}/>
        <div style={{ position:'absolute',top:0,left:0,right:0,height:3,background:`conic-gradient(from var(--angle,0deg),${T.div.elite},${T.warn},${T.div.elite})`,animation:'conicSpin 3s linear infinite' }}/>
        <button onClick={onBack} style={{ position:'absolute',top:14,left:14,background:'rgba(255,255,255,0.08)',border:'1px solid rgba(255,255,255,0.12)',borderRadius:10,cursor:'pointer',padding:'6px 9px',display:'flex' }}><BackIcon/></button>
        <div style={{ position:'absolute',bottom:16,left:0,right:0,display:'flex',flexDirection:'column',alignItems:'center',gap:6 }}>
          <RivalaAvatar seed={tipster.name} division={tipster.division} size={80} photo={tipster.photo}/>
          <div style={{ display:'flex',alignItems:'center',gap:7 }}>
            <span style={{ color:'#fff',fontFamily:'Space Grotesk',fontWeight:800,fontSize:20 }}>{tipster.name}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill={T.accent}><path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
          </div>
          <div style={{ display:'flex',alignItems:'center',gap:6 }}>
            <span style={{ color:T.div.elite,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,background:'rgba(212,175,55,0.15)',border:'1px solid rgba(212,175,55,0.4)',borderRadius:20,padding:'3px 10px' }}>TIPSTER ★</span>
            <DivisionBadge division={tipster.division} showLabel/>
          </div>
        </div>
      </div>

      {/* Stats row */}
      <div style={{ display:'flex',gap:8,padding:'12px 16px' }}>
        {[
          { l:'Win Rate', v:`${tipster.winRate}%`, c:T.profit },
          { l:'Streak 🔥', v:tipster.streak, c:T.warn },
          { l:'ROI',       v:tipster.roi,     c:T.profit },
          { l:'Followers', v:tipster.followers,c:T.fg },
        ].map(s=>(
          <div key={s.l} style={{ flex:1,background:T.s3,borderRadius:14,padding:'10px 8px',textAlign:'center',border:'1px solid rgba(255,255,255,0.06)' }}>
            <div style={{ color:s.c,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:16,lineHeight:1 }}>{s.v}</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:9,marginTop:4 }}>{s.l}</div>
          </div>
        ))}
      </div>

      {/* Hex Badges */}
      <div style={{ padding:'0 16px 16px' }}>
        <SectionHeader title="Badges"/>
        <div style={{ display:'flex',gap:10,overflowX:'auto',padding:'4px 0' }}>
          {BADGES.map((b,i)=><HexBadge key={i} icon={b.icon} name={b.name} color={b.color} locked={b.locked}/>)}
        </div>
      </div>

      {/* Recent picks */}
      <div style={{ padding:'0 16px' }}>
        <SectionHeader title="Picks récents"/>
        <div style={{ display:'flex',flexDirection:'column',gap:8 }}>
          {recentPicks.map((p,i)=>(
            <div key={i} style={{ display:'flex',alignItems:'center',gap:10,padding:'11px 14px',borderRadius:14,background:T.s3,border:`1px solid ${p.result==='win'?T.profit+'22':p.result==='loss'?T.loss+'22':'rgba(255,255,255,0.05)'}` }}>
              <span style={{ fontSize:16 }}>{p.result==='win'?'✅':p.result==='loss'?'❌':'⏳'}</span>
              <div style={{ flex:1 }}>
                <div style={{ color:T.fg,fontFamily:'Inter',fontWeight:500,fontSize:12 }}>{p.match}</div>
                <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:1 }}>{p.pick}</div>
              </div>
              <span style={{ color:p.result==='win'?T.profit:p.result==='loss'?T.loss:T.muted,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{p.coins}</span>
            </div>
          ))}
        </div>
      </div>

      {/* CTA */}
      <div style={{ padding:'20px 16px' }}>
        <ArenaButton onClick={()=>setFollowing(f=>!f)} variant={following?'outline':'primary'}>
          {following?'✓ Suivi — Se désabonner':'SUIVRE CE TIPSTER'}
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── CHAT ROOMS ───────────────────────────────────────────────────────────────
const CHAT_ROOMS = [
  { id:1,name:'Maroc vs Algérie',  matchId:3,members:1247,unread:8,  isLive:false,score:null,   lastUser:'AtlasLion93',  lastMsg:'Je mets tout sur Maroc ce soir !' },
  { id:2,name:'Wydad vs Raja',     matchId:1,members:892, unread:3,  isLive:true, score:'1-1',  lastUser:'DzFootball',   lastMsg:'But à la 67ème ! 1-1 incroyable'   },
  { id:3,name:'CAN 2026 · Général',matchId:null,members:4521,unread:0,isLive:false,score:null,  lastUser:'FootballGuru', lastMsg:'Groupes confirmés pour la phase de poules' },
  { id:4,name:'Al-Ahly vs Zamalek',matchId:2,members:2103,unread:14, isLive:true, score:'0-1',  lastUser:'KingPredik',   lastMsg:'0-1 à la 34ème ! Zamalek tient bon'  },
];

function ChatRoomsScreen({ onRoomTap }) {
  const [search,setSearch]=useState('');
  const visible = CHAT_ROOMS.filter(r=>!search||r.name.toLowerCase().includes(search.toLowerCase()));
  return (
    <div data-screen-label="04 Chat" style={{ height:'100%',overflowY:'auto',paddingBottom:90 }}>
      <div style={{ padding:'16px 16px 0' }}>
        <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14 }}>
          <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:24 }}>Salons</span>
          <div style={{ display:'flex',alignItems:'center',gap:4,color:T.primary,fontFamily:'JetBrains Mono',fontSize:11,fontWeight:700 }}>
            <span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>
            4 actifs
          </div>
        </div>
        <div style={{ display:'flex',alignItems:'center',gap:10,background:T.s3,borderRadius:14,padding:'11px 14px',border:'1px solid rgba(255,255,255,0.07)',marginBottom:14 }}>
          <SearchIcon/>
          <input value={search} onChange={e=>setSearch(e.target.value)} placeholder="Rechercher un salon..." style={{ flex:1,background:'none',border:'none',outline:'none',color:T.fg,fontFamily:'Inter',fontSize:14 }}/>
        </div>
        <div style={{ display:'flex',flexDirection:'column',gap:10 }}>
          {visible.map(room=><ChatRoomCard key={room.id} room={room} onClick={()=>onRoomTap(room)}/>)}
        </div>
      </div>
    </div>
  );
}

function ChatRoomCard({ room, onClick }) {
  return (
    <ArenaCard level="subtle" padding={14} onClick={onClick} animate={false}
      glow={room.isLive?`rgba(255,68,68,0.15)`:undefined}>
      <div style={{ display:'flex',alignItems:'center',gap:12 }}>
        <div style={{ width:46,height:46,borderRadius:14,flexShrink:0,background:room.isLive?'rgba(255,68,68,0.1)':T.s3,border:`1px solid ${room.isLive?'rgba(255,68,68,0.3)':'rgba(255,255,255,0.07)'}`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:20 }}>⚽</div>
        <div style={{ flex:1,minWidth:0 }}>
          <div style={{ display:'flex',alignItems:'center',gap:6,marginBottom:3 }}>
            <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>{room.name}</span>
            {room.isLive&&<span style={{ background:'rgba(255,68,68,0.15)',border:'1px solid rgba(255,68,68,0.4)',color:'#FF6B6B',fontFamily:'Space Grotesk',fontWeight:800,fontSize:8,padding:'1px 6px',borderRadius:20,letterSpacing:0.5 }}>LIVE {room.score&&`· ${room.score}`}</span>}
          </div>
          <div style={{ display:'flex',alignItems:'center',gap:3,overflow:'hidden' }}>
            <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:600,fontSize:10,flexShrink:0 }}>{room.lastUser}</span>
            <span style={{ color:T.muted,fontFamily:'Inter',fontSize:11,fontStyle:'italic',overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap' }}>: {room.lastMsg}</span>
          </div>
        </div>
        <div style={{ display:'flex',flexDirection:'column',alignItems:'flex-end',gap:5,flexShrink:0 }}>
          {room.unread>0&&<div style={{ background:T.primary,borderRadius:10,minWidth:19,height:19,display:'flex',alignItems:'center',justifyContent:'center',color:T.bg,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:10,padding:'0 5px' }}>{room.unread}</div>}
          <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>{(room.members/1000).toFixed(1)}K</span>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── CHAT ROOM SCREEN ─────────────────────────────────────────────────────────
function ChatRoomScreen({ room, onBack }) {
  const [msgs,setMsgs] = useState([
    { id:1,u:'AtlasLion93',  d:'legend',  t:'Match de folie ce soir, Maroc va tout déchirer !',            self:false,time:'20:12',isPick:false },
    { id:2,u:'ZizouFan93',   d:'captain', t:'Ma prédiction : 1-0 Maroc, ça va être très serré',            self:true, time:'20:15',isPick:false },
    { id:3,u:'KingPredik',   d:'elite',   t:null, self:false,time:'20:17',
      isPick:true, pick:{ match:'Maroc vs Algérie',team:'Maroc Win',odds:'×2.10',status:'pending' } },
    { id:4,u:'MaghrebAnalyst',d:'ultra',  t:'62% de prob pour + 2.5 buts selon mes stats',                 self:false,time:'20:19',isPick:false },
  ]);
  const [input,setInput]=useState('');
  const send=()=>{ if(!input.trim()) return; setMsgs(p=>[...p,{ id:p.length+1,u:'ZizouFan93',d:'captain',t:input,self:true,time:'maintenant',isPick:false }]); setInput(''); };

  return (
    <div data-screen-label="Chat Room" style={{ height:'100%',display:'flex',flexDirection:'column' }}>
      {/* Header */}
      <div style={{ display:'flex',alignItems:'center',gap:10,padding:'11px 16px',flexShrink:0,backdropFilter:'blur(22px)',WebkitBackdropFilter:'blur(22px)',background:'rgba(5,14,18,0.95)',borderBottom:'0.5px solid rgba(255,255,255,0.06)' }}>
        <button onClick={onBack} style={{ background:'rgba(255,255,255,0.06)',border:'1px solid rgba(255,255,255,0.1)',borderRadius:10,cursor:'pointer',padding:'5px 8px',display:'flex' }}><BackIcon/></button>
        <div style={{ flex:1 }}>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:15 }}>{room.name}</div>
          <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10,marginTop:1 }}>{(room.members/1000).toFixed(1)}K membres</div>
        </div>
        {room.isLive&&(
          <div style={{ display:'flex',alignItems:'center',gap:4,background:'rgba(255,68,68,0.12)',border:'1px solid rgba(255,68,68,0.3)',borderRadius:20,padding:'4px 10px' }}>
            <span style={{ width:5,height:5,borderRadius:'50%',background:'#FF4444',display:'inline-block',animation:'pulseOpacity 1s ease-in-out infinite' }}/>
            <span style={{ color:'#FF6B6B',fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>LIVE {room.score}</span>
          </div>
        )}
      </div>

      {/* Messages */}
      <div style={{ flex:1,overflowY:'auto',padding:'14px 16px',display:'flex',flexDirection:'column',gap:12 }}>
        {msgs.map(m=>(
          <div key={m.id} style={{ display:'flex',gap:8,flexDirection:m.self?'row-reverse':'row',animation:'fadeSlideUp 0.25s ease-out both' }}>
            {!m.self&&<RivalaAvatar seed={m.u} division={m.d} size={30}/>}
            <div style={{ maxWidth:'78%' }}>
              {!m.self&&<div style={{ display:'flex',alignItems:'center',gap:4,marginBottom:3 }}>
                <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>{m.u}</span>
                <DivisionBadge division={m.d} size="xs"/>
                <span style={{ color:T.muted,fontFamily:'Inter',fontSize:9 }}>{m.time}</span>
              </div>}
              {m.isPick
                ? <div style={{ background:'rgba(20,231,184,0.07)',border:`1px solid ${T.primary}33`,borderRadius:14,padding:'10px 12px',borderLeft:`3px solid ${T.primary}` }}>
                    <div style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10,marginBottom:5,letterSpacing:0.5 }}>⚡ PRÉDICTION PARTAGÉE</div>
                    <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:13 }}>{m.pick.match}</div>
                    <div style={{ display:'flex',alignItems:'center',justifyContent:'space-between',marginTop:5 }}>
                      <span style={{ color:T.fg2,fontFamily:'Inter',fontSize:12 }}>{m.pick.team} <span style={{ color:T.warn }}>{m.pick.odds}</span></span>
                      <span style={{ color:T.warn,fontFamily:'JetBrains Mono',fontSize:10,fontWeight:700,background:`rgba(245,165,36,0.1)`,border:`1px solid rgba(245,165,36,0.25)`,borderRadius:6,padding:'2px 6px' }}>⏳ EN COURS</span>
                    </div>
                  </div>
                : <div style={{ padding:'9px 13px',borderRadius:m.self?'16px 4px 16px 16px':'4px 16px 16px 16px',background:m.self?'rgba(20,231,184,0.1)':T.s3,border:`1px solid ${m.self?'rgba(20,231,184,0.2)':'rgba(255,255,255,0.05)'}`,borderLeft:!m.self?`2.5px solid ${T.div[m.d]}`:undefined }}>
                    <span style={{ color:T.fg,fontFamily:'Inter',fontSize:13 }}>{m.t}</span>
                  </div>
              }
              {m.self&&<div style={{ color:T.muted,fontFamily:'Inter',fontSize:9,marginTop:3,textAlign:'right' }}>{m.time}</div>}
            </div>
          </div>
        ))}
      </div>

      {/* Input */}
      <div style={{ display:'flex',gap:8,padding:'10px 16px 16px',flexShrink:0,backdropFilter:'blur(22px)',WebkitBackdropFilter:'blur(22px)',background:'rgba(5,14,18,0.95)',borderTop:'0.5px solid rgba(255,255,255,0.06)' }}>
        <div style={{ flex:1,display:'flex',alignItems:'center',background:T.s3,borderRadius:24,padding:'9px 14px',border:'1px solid rgba(255,255,255,0.09)' }}>
          <input value={input} onChange={e=>setInput(e.target.value)} onKeyDown={e=>e.key==='Enter'&&send()}
            placeholder="Ton pronostic..." style={{ flex:1,background:'none',border:'none',outline:'none',color:T.fg,fontFamily:'Inter',fontSize:14 }}/>
        </div>
        <button onClick={send} style={{ width:42,height:42,borderRadius:'50%',flexShrink:0,background:input.trim()?T.primary:T.s3,border:'none',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',transition:'background 0.15s',boxShadow:input.trim()?`0 0 18px rgba(20,231,184,0.4)`:undefined }}>
          <SendIcon color={input.trim()?T.bg:T.muted}/>
        </button>
      </div>
    </div>
  );
}

Object.assign(window, { ExploreScreen, TipsterProfileScreen, ChatRoomsScreen, ChatRoomScreen, CHAT_ROOMS });
