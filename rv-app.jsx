
const { useState, useEffect } = React;

function App() {
  const [showOnboarding, setShowOnboarding] = useState(false);
  const [tab,     setTab]     = useState(0);
  const [pushed,  setPushed]  = useState(null);
  const [tweaks,  setTweaks]  = useState(/*EDITMODE-BEGIN*/{
    "language": "FR",
    "division": "captain",
    "liveMatches": true,
    "streakDays": 5,
    "showStreak": true,
    "showOnboarding": false
  }/*EDITMODE-END*/);
  const [showTweaks, setShowTweaks] = useState(false);
  const [scale, setScale]     = useState(1);

  // Scale logic
  useEffect(()=>{
    const compute=()=>setScale(Math.min((window.innerHeight-32)/844,(window.innerWidth-40)/390,1));
    compute();
    window.addEventListener('resize',compute);
    return()=>window.removeEventListener('resize',compute);
  },[]);

  // Tweaks protocol
  useEffect(()=>{
    const handler=e=>{
      if(e.data?.type==='__activate_edit_mode')   setShowTweaks(true);
      if(e.data?.type==='__deactivate_edit_mode') setShowTweaks(false);
    };
    window.addEventListener('message',handler);
    window.parent.postMessage({type:'__edit_mode_available'},'*');
    return()=>window.removeEventListener('message',handler);
  },[]);

  const applyTweak=(key,val)=>{
    setTweaks(prev=>{
      const next={...prev,[key]:val};
      window.parent.postMessage({type:'__edit_mode_set_keys',edits:next},'*');
      return next;
    });
  };

  const navigate=payload=>setPushed(payload);
  const goBack=()=>setPushed(null);

  const renderScreen=()=>{
    if(showOnboarding||tweaks.showOnboarding)
      return <OnboardingScreen onDone={()=>{ setShowOnboarding(false); applyTweak('showOnboarding',false); }}/>;
    if(pushed?.type==='match')      return <MatchDetailScreen match={pushed.match} onBack={goBack}/>;
    if(pushed?.type==='chatroom')   return <ChatRoomScreen    room={pushed.room}   onBack={goBack}/>;
    if(pushed?.type==='leaderboard')return <LeaderboardScreen onBack={goBack}/>;
    if(pushed?.type==='tipster')    return <TipsterProfileScreen tipster={pushed.tipster} onBack={goBack}/>;
    switch(tab){
      case 0: return <HomeScreen  onMatchTap={m=>navigate({type:'match',match:m})} onNavigate={setTab} streakDays={tweaks.streakDays} showStreak={tweaks.showStreak}/>;
      case 1: return <ExploreScreen onTipsterTap={t=>navigate({type:'tipster',tipster:t})}/>;
      case 2: return <MissionsScreen/>;
      case 3: return <ChatRoomsScreen onRoomTap={r=>navigate({type:'chatroom',room:r})}/>;
      case 4: return <ProfileScreen/>;
      default:return null;
    }
  };

  const hasPushed = pushed!==null || showOnboarding || tweaks.showOnboarding;

  return (
    <div style={{ width:'100vw',height:'100vh',display:'flex',alignItems:'center',justifyContent:'center',background:'#020A0D',fontFamily:'Inter,sans-serif' }}>
      {/* Phone frame */}
      <div style={{ width:390,height:844,transform:`scale(${scale})`,transformOrigin:'center center',borderRadius:44,overflow:'hidden',
        boxShadow:'0 0 0 1px rgba(255,255,255,0.09),0 0 90px rgba(20,231,184,0.07),0 60px 120px rgba(0,0,0,0.8)',
        position:'relative',background:T.bg,flexShrink:0 }}>
        <FieldPattern/>
        <div style={{ position:'absolute',inset:0,display:'flex',flexDirection:'column',zIndex:1 }}>
          {renderScreen()}
        </div>
        {!hasPushed&&(
          <BottomNav currentTab={tab} onTabChange={setTab} hasUnread={true} hasLive={tweaks.liveMatches}/>
        )}
      </div>

      {/* Tweaks Panel */}
      {showTweaks&&(
        <div style={{ position:'fixed',bottom:24,right:24,zIndex:9999,background:'rgba(10,20,28,0.98)',backdropFilter:'blur(24px)',WebkitBackdropFilter:'blur(24px)',borderRadius:22,border:'1px solid rgba(255,255,255,0.1)',padding:20,width:268,boxShadow:'0 12px 50px rgba(0,0,0,0.7)',fontFamily:'Inter' }}>
          {/* Header */}
          <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:18 }}>
            <span style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:15 }}>Tweaks</span>
            <button onClick={()=>{ setShowTweaks(false); window.parent.postMessage({type:'__edit_mode_dismissed'},'*'); }} style={{ background:'none',border:'none',cursor:'pointer',color:T.muted,fontSize:20,lineHeight:1 }}>×</button>
          </div>

          <TRow label="Langue">
            <div style={{ display:'flex',gap:5 }}>
              {['FR','AR','EN'].map(l=><TPill key={l} active={tweaks.language===l} onClick={()=>applyTweak('language',l)}>{l}</TPill>)}
            </div>
          </TRow>

          <TRow label="Matchs Live">
            <TToggle value={tweaks.liveMatches} onChange={v=>applyTweak('liveMatches',v)}/>
          </TRow>

          <TRow label="Streak visible">
            <TToggle value={tweaks.showStreak} onChange={v=>applyTweak('showStreak',v)}/>
          </TRow>

          <TRow label={`Streak: ${tweaks.streakDays} jours`}>
            <input type="range" min={0} max={30} step={1} value={tweaks.streakDays}
              onChange={e=>applyTweak('streakDays',Number(e.target.value))}
              className="rv-slider" style={{ background:`linear-gradient(90deg,${T.warn} ${(tweaks.streakDays/30)*100}%,#1A2A37 ${(tweaks.streakDays/30)*100}%)` }}/>
          </TRow>

          <TRow label="Division">
            <select value={tweaks.division} onChange={e=>applyTweak('division',e.target.value)} style={{ background:T.s3,border:'1px solid rgba(255,255,255,0.12)',borderRadius:10,color:T.fg,fontFamily:'Inter',fontSize:12,padding:'5px 10px',cursor:'pointer',outline:'none',width:'100%' }}>
              {['rookie','starter','captain','ultra','elite','legend'].map(d=>(
                <option key={d} value={d}>{d.charAt(0).toUpperCase()+d.slice(1)}</option>
              ))}
            </select>
          </TRow>

          <TRow label="Onboarding">
            <button onClick={()=>setShowOnboarding(true)} style={{ width:'100%',padding:'8px',borderRadius:10,background:T.s3,border:'1px solid rgba(255,255,255,0.08)',color:T.fg2,fontFamily:'Inter',fontSize:12,cursor:'pointer' }}>▶ Voir l'onboarding</button>
          </TRow>

          <TRow label="Accès rapide">
            <div style={{ display:'flex',flexDirection:'column',gap:5,width:'100%' }}>
              {[
                { l:'🏠 Home',             f:()=>{ setPushed(null);setTab(0); } },
                { l:'🔍 Explore',          f:()=>{ setPushed(null);setTab(1); } },
                { l:'⚡ Arena',            f:()=>{ setPushed(null);setTab(2); } },
                { l:'💬 Chat rooms',       f:()=>{ setPushed(null);setTab(3); } },
                { l:'👤 Profil',           f:()=>{ setPushed(null);setTab(4); } },
                { l:'⚽ Match Live',       f:()=>navigate({type:'match',match:MATCHES[0]}) },
                { l:'🔮 Prédiction (CAN)', f:()=>navigate({type:'match',match:MATCHES[2]}) },
                { l:'💬 Chat · Wydad',     f:()=>navigate({type:'chatroom',room:CHAT_ROOMS[1]}) },
                { l:'🏆 Classement',       f:()=>navigate({type:'leaderboard'}) },
                { l:'👤 Tipster #1',       f:()=>navigate({type:'tipster',tipster:TIPSTERS[0]}) },
              ].map(s=>(
                <button key={s.l} onClick={s.f} style={{ padding:'7px 10px',borderRadius:9,textAlign:'left',background:T.s3,border:'1px solid rgba(255,255,255,0.07)',color:T.fg2,fontFamily:'Inter',fontSize:12,cursor:'pointer',transition:'background 0.1s' }}>{s.l}</button>
              ))}
            </div>
          </TRow>
        </div>
      )}
    </div>
  );
}

// ── Tweaks UI ─────────────────────────────────────────────────────────────────
function TRow({ label, children }) {
  return (
    <div style={{ marginBottom:14 }}>
      <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,textTransform:'uppercase',letterSpacing:1,marginBottom:7 }}>{label}</div>
      {children}
    </div>
  );
}
function TPill({ children, active, onClick }) {
  return (
    <button onClick={onClick} style={{ padding:'5px 12px',borderRadius:99,fontSize:12,cursor:'pointer',background:active?T.primary:T.s3,border:`1px solid ${active?T.primary:'rgba(255,255,255,0.09)'}`,color:active?T.bg:T.muted,fontFamily:'Inter',fontWeight:600,transition:'all 0.15s' }}>{children}</button>
  );
}
function TToggle({ value, onChange }) {
  return (
    <div onClick={()=>onChange(!value)} style={{ width:42,height:24,borderRadius:12,background:value?T.primary:T.s3,border:`1px solid ${value?T.primary:'rgba(255,255,255,0.1)'}`,position:'relative',cursor:'pointer',transition:'background 0.2s' }}>
      <div style={{ width:18,height:18,borderRadius:'50%',background:'#fff',position:'absolute',top:2,left:value?20:2,transition:'left 0.2s',boxShadow:'0 1px 5px rgba(0,0,0,0.3)' }}/>
    </div>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
