
const { useState } = React;

// ─── EXPLORE SCREEN ───────────────────────────────────────────────────────────
function ExploreScreen({ onTipsterTap }) {
  const [filter, setFilter] = useState('all');
  const [search, setSearch] = useState('');
  const filters = ['Tous','Hot','Vérifiés','Premium','Suivis'];

  const visible = TIPSTERS.filter(t =>
    !search || t.name.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div data-screen-label="02 Explore" style={{ height:'100%', overflowY:'auto', paddingBottom:90, scrollbarWidth:'none' }}>
      <div style={{ padding:'16px 16px 0' }}>
        <h1 style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:24, margin:'0 0 14px' }}>Tipsters</h1>

        {/* Search */}
        <div style={{
          display:'flex', alignItems:'center', gap:10,
          background:T.s3, borderRadius:12, padding:'10px 14px',
          border:'1px solid rgba(255,255,255,0.06)', marginBottom:12,
        }}>
          <SearchIcon />
          <input value={search} onChange={e=>setSearch(e.target.value)}
            placeholder="Rechercher un tipster..."
            style={{ flex:1, background:'none', border:'none', outline:'none', color:T.fg, fontFamily:'Inter', fontSize:14 }}
          />
        </div>

        {/* Filter chips */}
        <div style={{ display:'flex', gap:6, overflowX:'auto', scrollbarWidth:'none', marginBottom:18 }}>
          {filters.map(f => (
            <button key={f} onClick={() => setFilter(f)} style={{
              padding:'6px 14px', borderRadius:20, flexShrink:0,
              background: filter===f ? T.primary : T.s3,
              border:`1px solid ${filter===f ? T.primary : 'rgba(255,255,255,0.06)'}`,
              color: filter===f ? T.bg : T.muted,
              fontFamily:'Inter', fontWeight: filter===f ? 600 : 400, fontSize:13,
              cursor:'pointer',
            }}>{f}</button>
          ))}
        </div>

        {/* Top 3 hero carousel */}
        <SectionHeader title="Top tipsters · semaine" />
      </div>

      <div style={{ display:'flex', gap:12, padding:'0 16px 20px', overflowX:'auto', scrollbarWidth:'none' }}>
        {TIPSTERS.slice(0,3).map((t,i) => (
          <HeroTipsterCard key={t.id} tipster={t} rank={i+1} onClick={() => onTipsterTap?.(t)} />
        ))}
      </div>

      {/* Grid */}
      <div style={{ padding:'0 16px' }}>
        <SectionHeader title="Tous les tipsters" />
        <div style={{ display:'grid', gridTemplateColumns:'1fr 1fr', gap:10 }}>
          {visible.map(t => (
            <TipsterGridCard key={t.id} tipster={t} onClick={() => onTipsterTap?.(t)} />
          ))}
        </div>
      </div>
    </div>
  );
}

function HeroTipsterCard({ tipster, rank, onClick }) {
  const [following, setFollowing] = useState(false);
  const rankColors = [T.div.elite, '#C0C0C0', '#CD7F32'];
  const rc = rankColors[rank-1] ?? T.muted;
  return (
    <ArenaCard level="standard" style={{ minWidth:158, flexShrink:0 }} padding={14} onClick={onClick}>
      <div style={{ position:'relative', display:'flex', justifyContent:'center', marginBottom:10 }}>
        <div style={{
          position:'absolute', top:-6, left:-4,
          width:22, height:22, borderRadius:'50%',
          background:rc, display:'flex', alignItems:'center', justifyContent:'center',
          fontFamily:'JetBrains Mono', fontWeight:700, fontSize:10, color:T.bg,
        }}>#{rank}</div>
        <RivalaAvatar seed={tipster.name} division={tipster.division} size={50} />
      </div>
      <div style={{ textAlign:'center', marginBottom:10 }}>
        <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:13 }}>{tipster.name}</div>
        <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, marginTop:2 }}>{tipster.handle}</div>
        <div style={{ marginTop:4 }}><DivisionBadge division={tipster.division} size="xs" /></div>
      </div>
      <div style={{ display:'flex', justifyContent:'space-around', marginBottom:10 }}>
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.profit, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:15 }}>{tipster.winRate}%</div>
          <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Win rate</div>
        </div>
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.warn, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:15 }}>{tipster.streak}</div>
          <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Streak</div>
        </div>
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.fg2, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:14 }}>{tipster.followers}</div>
          <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Abonnés</div>
        </div>
      </div>
      <button onClick={e=>{e.stopPropagation();setFollowing(f=>!f)}} style={{
        width:'100%', padding:'7px 0', borderRadius:10,
        background: following ? 'rgba(20,231,184,0.15)' : 'transparent',
        border:`1px solid ${following ? T.primary : 'rgba(255,255,255,0.1)'}`,
        color: following ? T.primary : T.muted,
        fontFamily:'Inter', fontWeight:500, fontSize:12, cursor:'pointer',
      }}>{following ? '✓ Suivi' : 'Suivre'}</button>
    </ArenaCard>
  );
}

function TipsterGridCard({ tipster, onClick }) {
  const [following, setFollowing] = useState(false);
  return (
    <ArenaCard level="subtle" padding={12} onClick={onClick}>
      <div style={{ display:'flex', flexDirection:'column', alignItems:'center', gap:7 }}>
        <RivalaAvatar seed={tipster.name} division={tipster.division} size={42} />
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:12 }}>{tipster.name}</div>
          <div style={{ marginTop:3 }}><DivisionBadge division={tipster.division} size="xs" /></div>
        </div>
        <div style={{ display:'flex', gap:10 }}>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.profit, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13 }}>{tipster.winRate}%</div>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Win</div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.fg2, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:13 }}>{tipster.followers}</div>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Abonnés</div>
          </div>
        </div>
        <button onClick={e=>{e.stopPropagation();setFollowing(f=>!f)}} style={{
          width:'100%', padding:'5px 0', borderRadius:8,
          background: following ? 'rgba(20,231,184,0.15)' : 'transparent',
          border:`1px solid ${following ? T.primary : 'rgba(255,255,255,0.1)'}`,
          color: following ? T.primary : T.muted,
          fontFamily:'Inter', fontWeight:500, fontSize:11, cursor:'pointer',
        }}>{following ? 'Suivi' : 'Suivre'}</button>
      </div>
    </ArenaCard>
  );
}

// ─── CHAT ROOMS ───────────────────────────────────────────────────────────────
const CHAT_ROOMS = [
  { id:1, name:'Maroc vs Algérie',  matchId:3, members:1247, unread:8,  isLive:false, lastUser:'AtlasLion93',    lastMsg:"Je mets tout sur Maroc ce soir !" },
  { id:2, name:'Wydad vs Raja',     matchId:1, members:892,  unread:3,  isLive:true,  lastUser:'DzFootball',     lastMsg:'But à la 67ème ! 1-1 incroyable' },
  { id:3, name:'CAN 2026 · Général',matchId:null,members:4521,unread:0,  isLive:false, lastUser:'FootballGuru',   lastMsg:'Groupes confirmés pour la phase de poules' },
  { id:4, name:'Al-Ahly vs Zamalek',matchId:2, members:2103, unread:14, isLive:true,  lastUser:'KingPredik',     lastMsg:'0-1 à la 34ème ! Zamalek tient bon' },
];

function ChatRoomsScreen({ onRoomTap }) {
  const [search, setSearch] = useState('');
  const visible = CHAT_ROOMS.filter(r => !search || r.name.toLowerCase().includes(search.toLowerCase()));

  return (
    <div data-screen-label="04 Chat" style={{ height:'100%', overflowY:'auto', paddingBottom:90, scrollbarWidth:'none' }}>
      <div style={{ padding:'16px 16px 0' }}>
        <h1 style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:24, margin:'0 0 14px' }}>Salons</h1>
        <div style={{
          display:'flex', alignItems:'center', gap:10,
          background:T.s3, borderRadius:12, padding:'10px 14px',
          border:'1px solid rgba(255,255,255,0.06)', marginBottom:16,
        }}>
          <SearchIcon />
          <input value={search} onChange={e=>setSearch(e.target.value)}
            placeholder="Rechercher un salon..."
            style={{ flex:1, background:'none', border:'none', outline:'none', color:T.fg, fontFamily:'Inter', fontSize:14 }}
          />
        </div>
        <div style={{ display:'flex', flexDirection:'column', gap:10 }}>
          {visible.map(room => (
            <ChatRoomCard key={room.id} room={room} onClick={() => onRoomTap(room)} />
          ))}
        </div>
      </div>
    </div>
  );
}

function ChatRoomCard({ room, onClick }) {
  return (
    <ArenaCard level="subtle" padding={14} onClick={onClick} animate={false}>
      <div style={{ display:'flex', alignItems:'center', gap:12 }}>
        <div style={{
          width:44, height:44, borderRadius:12, flexShrink:0,
          background: room.isLive ? 'rgba(255,68,68,0.12)' : T.s3,
          border:`1px solid ${room.isLive ? 'rgba(255,68,68,0.3)' : 'rgba(255,255,255,0.06)'}`,
          display:'flex', alignItems:'center', justifyContent:'center', fontSize:20,
        }}>⚽</div>
        <div style={{ flex:1, minWidth:0 }}>
          <div style={{ display:'flex', alignItems:'center', gap:6, marginBottom:3 }}>
            <span style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:14 }}>{room.name}</span>
            {room.isLive && (
              <span style={{
                background:'rgba(255,68,68,0.18)', border:'1px solid rgba(255,68,68,0.35)',
                color:'#FF4444', fontFamily:'JetBrains Mono', fontWeight:700, fontSize:8,
                padding:'1px 5px', borderRadius:4, letterSpacing:0.5, flexShrink:0,
              }}>LIVE</span>
            )}
          </div>
          <div style={{ display:'flex', alignItems:'center', gap:4, overflow:'hidden' }}>
            <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontSize:10, fontWeight:600, flexShrink:0 }}>{room.lastUser}</span>
            <span style={{ color:T.muted, fontFamily:'Inter', fontSize:12, fontStyle:'italic', overflow:'hidden', textOverflow:'ellipsis', whiteSpace:'nowrap' }}>: {room.lastMsg}</span>
          </div>
        </div>
        <div style={{ display:'flex', flexDirection:'column', alignItems:'flex-end', gap:5, flexShrink:0 }}>
          {room.unread>0 && (
            <div style={{
              background:T.primary, borderRadius:10, minWidth:18, height:18,
              display:'flex', alignItems:'center', justifyContent:'center',
              color:T.bg, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:10,
              padding:'0 5px',
            }}>{room.unread}</div>
          )}
          <span style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:10 }}>{(room.members/1000).toFixed(1)}K</span>
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── CHAT ROOM SCREEN ─────────────────────────────────────────────────────────
function ChatRoomScreen({ room, onBack }) {
  const [msgs, setMsgs] = useState([
    { id:1, user:'AtlasLion93',    div:'legend',  text:'Match de folie ce soir, Maroc va tout déchirer !',          self:false, time:'20:12' },
    { id:2, user:'KingPredik',     div:'elite',   text:'Je suis sur 2-0 Maroc, En-Nesyri va marquer à coup sûr',    self:false, time:'20:14' },
    { id:3, user:'ZizouFan93',     div:'captain', text:'Ma prédiction : 1-0 Maroc, ça va être très serré',          self:true,  time:'20:15' },
    { id:4, user:'MaghrebAnalyst', div:'ultra',   text:'62% de prob pour + 2.5 buts selon mes stats',               self:false, time:'20:17' },
  ]);
  const [input, setInput] = useState('');

  const send = () => {
    if (!input.trim()) return;
    setMsgs(prev => [...prev, { id:prev.length+1, user:'ZizouFan93', div:'captain', text:input, self:true, time:'maintenant' }]);
    setInput('');
  };

  return (
    <div data-screen-label="Chat Room" style={{ height:'100%', display:'flex', flexDirection:'column' }}>
      {/* Header */}
      <div style={{
        display:'flex', alignItems:'center', gap:10, padding:'12px 16px', flexShrink:0,
        backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
        background:'rgba(5,14,18,0.92)', borderBottom:'0.5px solid rgba(255,255,255,0.05)',
      }}>
        <button onClick={onBack} style={{ background:'none', border:'none', cursor:'pointer', padding:4 }}><BackIcon /></button>
        <div style={{ flex:1 }}>
          <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:15 }}>{room.name}</div>
          <div style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:10, marginTop:1 }}>{(room.members/1000).toFixed(1)}K membres</div>
        </div>
        {room.isLive && (
          <div style={{ display:'flex', alignItems:'center', gap:4, color:'#FF4444', fontFamily:'JetBrains Mono', fontWeight:700, fontSize:11 }}>
            <span style={{ width:6, height:6, borderRadius:'50%', background:'#FF4444', display:'inline-block', animation:'pulseOpacity 1.4s ease-in-out infinite' }} />
            LIVE
          </div>
        )}
      </div>

      {/* Messages */}
      <div style={{ flex:1, overflowY:'auto', padding:'14px 16px', scrollbarWidth:'none', display:'flex', flexDirection:'column', gap:12 }}>
        {msgs.map(m => (
          <div key={m.id} style={{ display:'flex', gap:8, flexDirection: m.self?'row-reverse':'row', animation:'fadeSlideUp 0.25s ease-out both' }}>
            {!m.self && <RivalaAvatar seed={m.user} division={m.div} size={30} />}
            <div style={{ maxWidth:'74%' }}>
              {!m.self && (
                <div style={{ display:'flex', alignItems:'center', gap:4, marginBottom:3 }}>
                  <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:10 }}>{m.user}</span>
                  <DivisionBadge division={m.div} size="xs" />
                </div>
              )}
              <div style={{
                padding:'8px 12px',
                borderRadius: m.self ? '14px 4px 14px 14px' : '4px 14px 14px 14px',
                background: m.self ? 'rgba(20,231,184,0.10)' : T.s3,
                border:`1px solid ${m.self ? 'rgba(20,231,184,0.18)' : 'rgba(255,255,255,0.05)'}`,
                borderLeft: !m.self ? `2px solid ${T.div[m.div]}` : undefined,
              }}>
                <span style={{ color:T.fg, fontFamily:'Inter', fontSize:13 }}>{m.text}</span>
              </div>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, marginTop:3, textAlign: m.self?'right':'left' }}>{m.time}</div>
            </div>
          </div>
        ))}
      </div>

      {/* Input */}
      <div style={{
        display:'flex', gap:8, padding:'10px 16px 14px', flexShrink:0,
        backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
        background:'rgba(5,14,18,0.92)', borderTop:'0.5px solid rgba(255,255,255,0.05)',
      }}>
        <div style={{
          flex:1, display:'flex', alignItems:'center',
          background:T.s3, borderRadius:24, padding:'8px 14px',
          border:'1px solid rgba(255,255,255,0.08)',
        }}>
          <input value={input} onChange={e=>setInput(e.target.value)}
            onKeyDown={e=>e.key==='Enter'&&send()}
            placeholder="Message..."
            style={{ flex:1, background:'none', border:'none', outline:'none', color:T.fg, fontFamily:'Inter', fontSize:14 }}
          />
        </div>
        <button onClick={send} style={{
          width:40, height:40, borderRadius:'50%', flexShrink:0,
          background: input.trim() ? T.primary : T.s3,
          border:'none', cursor:'pointer', display:'flex', alignItems:'center', justifyContent:'center',
          transition:'background 0.15s',
        }}>
          <SendIcon color={input.trim() ? T.bg : T.muted} />
        </button>
      </div>
    </div>
  );
}

// ─── PROFILE SCREEN ───────────────────────────────────────────────────────────
function ProfileScreen() {
  const user = { username:'ZizouFan93', division:'captain', country:'Maroc', picks:342, winRate:68, roi:12.4, followers:189, coins:2450, xp:7400, xpMax:10000 };

  return (
    <div data-screen-label="05 Profile" style={{ height:'100%', overflowY:'auto', paddingBottom:90, scrollbarWidth:'none' }}>
      {/* UHD Header */}
      <div style={{ background:'linear-gradient(180deg,rgba(20,231,184,0.06) 0%,transparent 100%)', padding:'20px 16px 0', position:'relative' }}>
        <div style={{ position:'absolute', top:16, right:16, cursor:'pointer' }}><SettingsIcon /></div>

        <div style={{ display:'flex', flexDirection:'column', alignItems:'center', marginBottom:16 }}>
          <RivalaAvatar seed={user.username} division={user.division} size={88} />
          <h2 style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:22, margin:'12px 0 0' }}>@{user.username}</h2>
          <div style={{ display:'flex', alignItems:'center', gap:6, marginTop:4 }}>
            <span style={{ color:T.muted, fontFamily:'Inter', fontSize:13 }}>{user.country}</span>
            <DivisionBadge division={user.division} showLabel size="sm" />
          </div>
          <p style={{ color:T.muted, fontFamily:'Inter', fontSize:13, textAlign:'center', marginTop:8, lineHeight:1.5, maxWidth:260 }}>
            Fan du foot MENA depuis 2008. Spécialiste CAN & Ligue des Champions.
          </p>
        </div>

        {/* Stats grid */}
        <div style={{ display:'grid', gridTemplateColumns:'repeat(4,1fr)', gap:8, marginBottom:16 }}>
          {[
            { l:'Prédictions', v:user.picks,                    c:T.fg    },
            { l:'Win rate',    v:`${user.winRate}%`,            c:T.profit },
            { l:'ROI',         v:`+${user.roi}%`,               c:T.profit },
            { l:'Abonnés',     v:user.followers,                c:T.fg    },
          ].map(s=>(
            <ArenaCard key={s.l} level="subtle" padding={10} style={{ textAlign:'center' }} animate={false}>
              <div style={{ color:s.c, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:15 }}>{s.v}</div>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, marginTop:2 }}>{s.l}</div>
            </ArenaCard>
          ))}
        </div>
      </div>

      <div style={{ padding:'0 16px' }}>
        {/* Division progress */}
        <ArenaCard level="standard" padding={16} style={{ marginBottom:12 }} animate={false}>
          <div style={{ display:'flex', alignItems:'center', justifyContent:'space-between', marginBottom:10 }}>
            <div>
              <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:14 }}>Division Captain</div>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:12, marginTop:2 }}>Prochain palier : <span style={{ color:T.div.ultra }}>Ultra</span></div>
            </div>
            <DivisionBadge division="captain" showLabel />
          </div>
          <div style={{ height:5, borderRadius:3, background:T.s3, overflow:'hidden' }}>
            <div style={{
              height:'100%', borderRadius:3, transition:'width 1.2s ease',
              width:`${(user.xp/user.xpMax)*100}%`,
              background:`linear-gradient(90deg,${T.div.captain},${T.primary})`,
            }} />
          </div>
          <div style={{ display:'flex', justifyContent:'space-between', marginTop:4 }}>
            <span style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:10 }}>{user.xp.toLocaleString()} XP</span>
            <span style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:10 }}>{user.xpMax.toLocaleString()} XP</span>
          </div>
        </ArenaCard>

        {/* Quick links */}
        {[
          { label:'Historique des prédictions', icon:'📋' },
          { label:'Collection de badges',        icon:'🏆' },
          { label:'Boutique',                    icon:'⚡' },
          { label:'Inventaire',                  icon:'🎒' },
          { label:'Mes divisions',               icon:'🛡️' },
        ].map(item=>(
          <div key={item.label} style={{
            display:'flex', alignItems:'center', gap:12, padding:'13px 14px',
            borderRadius:12, marginBottom:8,
            background:T.s3, border:'1px solid rgba(255,255,255,0.05)',
            cursor:'pointer',
          }}>
            <span style={{ fontSize:18 }}>{item.icon}</span>
            <span style={{ flex:1, color:T.fg, fontFamily:'Inter', fontWeight:500, fontSize:14 }}>{item.label}</span>
            <ChevronRight />
          </div>
        ))}

        <div style={{ margin:'8px 0 0', padding:'13px 14px', borderRadius:12, background:'rgba(217,54,54,0.08)', border:'1px solid rgba(217,54,54,0.2)', cursor:'pointer', display:'flex', alignItems:'center', gap:12 }}>
          <span style={{ fontSize:18 }}>🚪</span>
          <span style={{ flex:1, color:T.loss, fontFamily:'Inter', fontWeight:500, fontSize:14 }}>Se déconnecter</span>
        </div>
      </div>
    </div>
  );
}

// ─── MISSIONS / ARENA SCREEN ──────────────────────────────────────────────────
function MissionsScreen() {
  const missions = [
    { id:1, title:'Prédiction du jour',   desc:"Fais 3 prédictions aujourd'hui", progress:2, total:3, reward:50,  icon:'⚽', done:false },
    { id:2, title:'Quiz de la semaine',   desc:'Réponds à 5 questions de foot',   progress:3, total:5, reward:100, icon:'🧠', done:false },
    { id:3, title:'Streak de 7 jours',    desc:'7 connexions consécutives',        progress:5, total:7, reward:200, icon:'🔥', done:false },
    { id:4, title:'Première victoire',    desc:'Gagne ta première prédiction',     progress:1, total:1, reward:75,  icon:'🏆', done:true  },
  ];
  const [hm] = useState('04'); const [mm] = useState('32'); const [sm] = useState('18');

  return (
    <div data-screen-label="03 Arena" style={{ height:'100%', overflowY:'auto', paddingBottom:90, scrollbarWidth:'none' }}>
      <div style={{ padding:'16px 16px 0' }}>
        <h1 style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:24, margin:'0 0 4px' }}>Arena</h1>

        {/* Reset timer */}
        <div style={{
          display:'inline-flex', alignItems:'center', gap:7, marginBottom:18,
          padding:'7px 14px', borderRadius:12, background:T.s3,
          border:'1px solid rgba(255,255,255,0.06)',
        }}>
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="2"><circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/></svg>
          <span style={{ color:T.muted, fontFamily:'Inter', fontSize:12 }}>Reset dans </span>
          <span style={{ color:T.fg, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:12 }}>{hm}:{mm}:{sm}</span>
        </div>

        <SectionHeader title="Missions quotidiennes" />
        <div style={{ display:'flex', flexDirection:'column', gap:10, marginBottom:24 }}>
          {missions.map(m => <MissionCard key={m.id} mission={m} />)}
        </div>

        <SectionHeader title="Mini-jeux" />
        <div style={{ display:'grid', gridTemplateColumns:'1fr 1fr', gap:10 }}>
          {[
            { label:'Quiz de foot',    sub:'Gagne 100 coins', icon:'🧠', c:T.purple },
            { label:'Roue du rival',   sub:'Chance × 3',       icon:'🎡', c:T.warn   },
            { label:'Shootout',        sub:'+coins par tir',   icon:'⚽', c:T.primary},
            { label:'Défi du jour',    sub:'Prédiction spéciale',icon:'🎯',c:T.accent },
          ].map(g=>(
            <ArenaCard key={g.label} level="subtle" glow={`${g.c}33`} padding={14} style={{ cursor:'pointer', textAlign:'center' }}>
              <div style={{ fontSize:28, marginBottom:8 }}>{g.icon}</div>
              <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:13 }}>{g.label}</div>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:11, marginTop:2 }}>{g.sub}</div>
            </ArenaCard>
          ))}
        </div>
      </div>
    </div>
  );
}

function MissionCard({ mission }) {
  const pct = mission.done ? 100 : (mission.progress/mission.total)*100;
  return (
    <ArenaCard level="subtle" padding={14} glow={mission.done ? `${T.profit}33` : undefined} animate={false}>
      <div style={{ display:'flex', alignItems:'flex-start', gap:12 }}>
        <div style={{
          width:40, height:40, borderRadius:10, flexShrink:0,
          background: mission.done ? `rgba(24,200,102,0.14)` : T.s3,
          border:`1px solid ${mission.done ? T.profit : 'rgba(255,255,255,0.06)'}`,
          display:'flex', alignItems:'center', justifyContent:'center', fontSize:20,
        }}>{mission.icon}</div>
        <div style={{ flex:1 }}>
          <div style={{ display:'flex', justifyContent:'space-between', alignItems:'center', marginBottom:2 }}>
            <span style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:14 }}>{mission.title}</span>
            <span style={{ color:T.warn, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:12 }}>⚡{mission.reward}</span>
          </div>
          <div style={{ color:T.muted, fontFamily:'Inter', fontSize:12, marginBottom:7 }}>{mission.desc}</div>
          <div style={{ height:4, borderRadius:2, background:T.s3, overflow:'hidden' }}>
            <div style={{ height:'100%', borderRadius:2, width:`${pct}%`, background: mission.done ? T.profit : T.primary, transition:'width 1s ease' }} />
          </div>
          <div style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:10, marginTop:3 }}>{mission.progress}/{mission.total}</div>
        </div>
        {mission.done
          ? <div style={{ flexShrink:0, width:28, height:28, borderRadius:'50%', background:`rgba(24,200,102,0.12)`, border:`1px solid ${T.profit}`, display:'flex', alignItems:'center', justifyContent:'center' }}>
              <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke={T.profit} strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5"/></svg>
            </div>
          : <button style={{ flexShrink:0, padding:'6px 12px', borderRadius:8, background:T.primary, border:'none', cursor:'pointer', color:T.bg, fontFamily:'Inter', fontWeight:600, fontSize:12 }}>Go</button>
        }
      </div>
    </ArenaCard>
  );
}

// ─── LEADERBOARD SCREEN ───────────────────────────────────────────────────────
function LeaderboardScreen({ onBack }) {
  const [seg, setSeg] = useState('Global');
  const segs = ['Global','Pays','Club','Amis'];
  const leaders = [
    { rank:1, user:'AtlasLion93',    div:'legend',  pts:48200, trend:'+2', isMe:false },
    { rank:2, user:'KingPredik',     div:'elite',   pts:41500, trend:'—',  isMe:false },
    { rank:3, user:'FootballGuru',   div:'ultra',   pts:38900, trend:'+1', isMe:false },
    { rank:4, user:'MaghrebAnalyst', div:'ultra',   pts:34100, trend:'-1', isMe:false },
    { rank:5, user:'ZizouFan93',     div:'captain', pts:28400, trend:'+3', isMe:true  },
    { rank:6, user:'DzFootball',     div:'captain', pts:24800, trend:'—',  isMe:false },
    { rank:7, user:'NileStar',       div:'starter', pts:19200, trend:'+1', isMe:false },
    { rank:8, user:'PhoenixSA',      div:'starter', pts:15600, trend:'-2', isMe:false },
  ];
  const top3Colors = [T.div.elite,'#C0C0C0','#CD7F32'];
  const podiumOrder = [leaders[1],leaders[0],leaders[2]];
  const podiumH = [80,104,64];

  return (
    <div data-screen-label="Leaderboard" style={{ height:'100%', display:'flex', flexDirection:'column' }}>
      {/* Header */}
      <div style={{ display:'flex', alignItems:'center', gap:10, padding:'12px 16px', flexShrink:0, backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)', background:'rgba(5,14,18,0.92)', borderBottom:'0.5px solid rgba(255,255,255,0.05)' }}>
        <button onClick={onBack} style={{ background:'none', border:'none', cursor:'pointer', padding:4 }}><BackIcon /></button>
        <h2 style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:20, flex:1, margin:0 }}>Classement</h2>
      </div>

      {/* Segments */}
      <div style={{ padding:'12px 16px 0', flexShrink:0 }}>
        <div style={{ display:'flex', gap:6 }}>
          {segs.map(s=>(
            <button key={s} onClick={()=>setSeg(s)} style={{
              padding:'7px 16px', borderRadius:20, flex:1,
              background: seg===s ? T.primary : T.s3,
              border:`1px solid ${seg===s ? T.primary : 'rgba(255,255,255,0.06)'}`,
              color: seg===s ? T.bg : T.muted,
              fontFamily:'Inter', fontWeight: seg===s ? 600 : 400, fontSize:12,
              cursor:'pointer',
            }}>{s}</button>
          ))}
        </div>
      </div>

      {/* Podium */}
      <div style={{ padding:'18px 16px 0', flexShrink:0 }}>
        <div style={{ display:'flex', alignItems:'flex-end', gap:8, justifyContent:'center' }}>
          {podiumOrder.map((l,i)=>(
            <div key={l.user} style={{ display:'flex', flexDirection:'column', alignItems:'center', gap:4 }}>
              <RivalaAvatar seed={l.user} division={l.div} size={i===1?46:36} />
              <span style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:10 }}>{l.user.substring(0,8)}</span>
              <div style={{
                width:68, height:podiumH[i], borderRadius:'8px 8px 0 0',
                background:`${top3Colors[i]}18`,
                border:`1px solid ${top3Colors[i]}33`, borderBottom:'none',
                display:'flex', alignItems:'flex-start', justifyContent:'center', paddingTop:7,
              }}>
                <span style={{ color:top3Colors[i], fontFamily:'JetBrains Mono', fontWeight:700, fontSize:i===1?20:16 }}>#{[2,1,3][i]}</span>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* List */}
      <div style={{ flex:1, overflowY:'auto', padding:'12px 16px', scrollbarWidth:'none' }}>
        {leaders.slice(3).map(l=>(
          <div key={l.user} style={{
            display:'flex', alignItems:'center', gap:10, padding:'10px 12px',
            borderRadius:12, marginBottom:7,
            background: l.isMe ? 'rgba(20,231,184,0.07)' : T.s3,
            border:`1px solid ${l.isMe ? 'rgba(20,231,184,0.2)' : 'rgba(255,255,255,0.04)'}`,
          }}>
            <span style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13, color:T.muted, width:22 }}>#{l.rank}</span>
            <RivalaAvatar seed={l.user} division={l.div} size={30} />
            <div style={{ flex:1 }}>
              <div style={{ display:'flex', alignItems:'center', gap:5 }}>
                <span style={{ color: l.isMe?T.primary:T.fg, fontFamily:'Space Grotesk', fontWeight: l.isMe?700:500, fontSize:13 }}>{l.user}</span>
                {l.isMe && <span style={{ color:T.muted, fontFamily:'Inter', fontSize:10 }}>(toi)</span>}
              </div>
              <DivisionBadge division={l.div} size="xs" />
            </div>
            <span style={{ color:T.fg2, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13 }}>{(l.pts/1000).toFixed(1)}K</span>
            <span style={{ fontFamily:'JetBrains Mono', fontSize:11, fontWeight:600, width:26, textAlign:'right', color: l.trend.startsWith('+')?T.profit:l.trend==='—'?T.muted:T.loss }}>{l.trend}</span>
          </div>
        ))}
      </div>
    </div>
  );
}

Object.assign(window, {
  ExploreScreen, ChatRoomsScreen, ChatRoomScreen,
  ProfileScreen, MissionsScreen, LeaderboardScreen, CHAT_ROOMS,
});
