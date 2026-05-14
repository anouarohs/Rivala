
const { useState, useEffect } = React;

function App() {
  const [tab,         setTab]         = useState(0);
  const [pushed,      setPushed]       = useState(null); // { type, payload }
  const [showTweaks,  setShowTweaks]   = useState(false);

  const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
    "language":    "FR",
    "division":    "captain",
    "liveMatches": true,
    "streakActive": true,
    "coins":       2450
  }/*EDITMODE-END*/;

  const [tweaks, setTweaks] = useState(TWEAK_DEFAULTS);

  const applyTweak = (key, val) => {
    setTweaks(prev => {
      const next = { ...prev, [key]: val };
      window.parent.postMessage({ type:'__edit_mode_set_keys', edits: next }, '*');
      return next;
    });
  };

  // Tweaks panel protocol
  useEffect(() => {
    const handler = e => {
      if (e.data?.type === '__activate_edit_mode')   setShowTweaks(true);
      if (e.data?.type === '__deactivate_edit_mode') setShowTweaks(false);
    };
    window.addEventListener('message', handler);
    window.parent.postMessage({ type: '__edit_mode_available' }, '*');
    return () => window.removeEventListener('message', handler);
  }, []);

  const navigate = payload => setPushed(payload);
  const goBack   = ()      => setPushed(null);

  // Scale frame to viewport
  const [scale, setScale] = useState(1);
  useEffect(() => {
    const compute = () => setScale(Math.min(
      (window.innerHeight - 32) / 844,
      (window.innerWidth  - 40) / 390,
      1,
    ));
    compute();
    window.addEventListener('resize', compute);
    return () => window.removeEventListener('resize', compute);
  }, []);

  // ── Screen renderer ──────────────────────────────────────────────────────
  const renderMain = () => {
    if (pushed?.type === 'match')        return <MatchDetailScreen match={pushed.match} onBack={goBack} />;
    if (pushed?.type === 'chatroom')     return <ChatRoomScreen    room={pushed.room}   onBack={goBack} />;
    if (pushed?.type === 'leaderboard')  return <LeaderboardScreen onBack={goBack} />;

    switch (tab) {
      case 0: return <HomeScreen
        onMatchTap={m => navigate({ type:'match', match:m })}
        onNavigate={setTab}
        streakActive={tweaks.streakActive}
      />;
      case 1: return <ExploreScreen />;
      case 2: return <MissionsScreen />;
      case 3: return <ChatRoomsScreen onRoomTap={r => navigate({ type:'chatroom', room:r })} />;
      case 4: return <ProfileScreen />;
      default: return null;
    }
  };

  const hasPushed = pushed !== null;

  return (
    <div style={{
      width:'100vw', height:'100vh',
      display:'flex', alignItems:'center', justifyContent:'center',
      background:'#020A0D',
      fontFamily:'Inter, sans-serif',
    }}>
      {/* ── Phone frame ── */}
      <div style={{
        width:390, height:844,
        transform:`scale(${scale})`,
        transformOrigin:'center center',
        borderRadius:42,
        overflow:'hidden',
        boxShadow:`
          0 0 0 1px rgba(255,255,255,0.08),
          0 0 80px rgba(20,231,184,0.06),
          0 40px 100px rgba(0,0,0,0.7)
        `,
        position:'relative',
        background:T.bg,
        flexShrink:0,
      }}>
        <FieldPattern />

        {/* Screen */}
        <div style={{ position:'absolute', inset:0, display:'flex', flexDirection:'column', zIndex:1 }}>
          {renderMain()}
        </div>

        {/* Bottom nav (only for root tabs) */}
        {!hasPushed && (
          <BottomNav
            currentTab={tab}
            onTabChange={setTab}
            hasUnread={true}
            hasLive={tweaks.liveMatches}
          />
        )}
      </div>

      {/* ── Tweaks panel ── */}
      {showTweaks && (
        <div style={{
          position:'fixed', bottom:24, right:24, zIndex:9999,
          background:'rgba(13,25,36,0.97)',
          backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
          borderRadius:20, border:'1px solid rgba(255,255,255,0.1)',
          padding:20, width:256,
          boxShadow:'0 8px 40px rgba(0,0,0,0.6)',
          fontFamily:'Inter',
        }}>
          <div style={{ display:'flex', justifyContent:'space-between', alignItems:'center', marginBottom:18 }}>
            <span style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:15 }}>Tweaks</span>
            <button onClick={()=>{ setShowTweaks(false); window.parent.postMessage({type:'__edit_mode_dismissed'},'*'); }}
              style={{ background:'none', border:'none', cursor:'pointer', color:T.muted, fontSize:18, lineHeight:1 }}>×</button>
          </div>

          <TRow label="Langue">
            <div style={{ display:'flex', gap:4 }}>
              {['FR','AR','EN'].map(l=>(
                <Pill key={l} active={tweaks.language===l} onClick={()=>applyTweak('language',l)}>{l}</Pill>
              ))}
            </div>
          </TRow>

          <TRow label="Matchs live">
            <Toggle value={tweaks.liveMatches} onChange={v=>applyTweak('liveMatches',v)} />
          </TRow>

          <TRow label="Streak actif">
            <Toggle value={tweaks.streakActive} onChange={v=>applyTweak('streakActive',v)} />
          </TRow>

          <TRow label="Division">
            <select value={tweaks.division} onChange={e=>applyTweak('division',e.target.value)} style={{
              background:T.s3, border:'1px solid rgba(255,255,255,0.1)',
              borderRadius:8, color:T.fg, fontFamily:'Inter', fontSize:12,
              padding:'4px 8px', cursor:'pointer', outline:'none',
            }}>
              {['rookie','starter','captain','ultra','elite','legend'].map(d=>(
                <option key={d} value={d}>{d.charAt(0).toUpperCase()+d.slice(1)}</option>
              ))}
            </select>
          </TRow>

          <TRow label="Accès rapide">
            <div style={{ display:'flex', flexDirection:'column', gap:5, width:'100%' }}>
              {[
                { label:'Home',          fn:()=>{ setPushed(null); setTab(0); } },
                { label:'Explore',       fn:()=>{ setPushed(null); setTab(1); } },
                { label:'Match en direct',fn:()=>navigate({ type:'match', match:MATCHES[0] }) },
                { label:'Prédiction (CAN)',fn:()=>navigate({ type:'match', match:MATCHES[2] }) },
                { label:'Chat · Wydad',  fn:()=>navigate({ type:'chatroom', room:{ id:2, name:'Wydad vs Raja', members:892, unread:3, isLive:true, lastUser:'DzFootball', lastMsg:'But !' } }) },
                { label:'Classement',    fn:()=>navigate({ type:'leaderboard' }) },
                { label:'Missions',      fn:()=>{ setPushed(null); setTab(2); } },
              ].map(s=>(
                <button key={s.label} onClick={s.fn} style={{
                  padding:'6px 10px', borderRadius:8, textAlign:'left',
                  background:T.s3, border:'1px solid rgba(255,255,255,0.06)',
                  color:T.fg2, fontFamily:'Inter', fontSize:12, cursor:'pointer',
                }}>{s.label}</button>
              ))}
            </div>
          </TRow>
        </div>
      )}
    </div>
  );
}

// ── Tweaks UI helpers ──────────────────────────────────────────────────────────
function TRow({ label, children }) {
  return (
    <div style={{ marginBottom:14 }}>
      <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, textTransform:'uppercase', letterSpacing:0.8, marginBottom:7 }}>{label}</div>
      {children}
    </div>
  );
}

function Toggle({ value, onChange }) {
  return (
    <div onClick={()=>onChange(!value)} style={{
      width:40, height:22, borderRadius:11,
      background: value ? T.primary : T.s3,
      border:`1px solid ${value ? T.primary : 'rgba(255,255,255,0.1)'}`,
      position:'relative', cursor:'pointer', transition:'background 0.2s',
    }}>
      <div style={{
        width:16, height:16, borderRadius:'50%', background:'#fff',
        position:'absolute', top:2, left: value ? 20 : 2,
        transition:'left 0.2s', boxShadow:'0 1px 4px rgba(0,0,0,0.3)',
      }} />
    </div>
  );
}

function Pill({ children, active, onClick }) {
  return (
    <button onClick={onClick} style={{
      padding:'4px 10px', borderRadius:8, fontSize:12, cursor:'pointer',
      background: active ? T.primary : T.s3,
      border:`1px solid ${active ? T.primary : 'rgba(255,255,255,0.08)'}`,
      color: active ? T.bg : T.muted,
      fontFamily:'Inter', fontWeight:500,
    }}>{children}</button>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App />);
