/* ─── RIVALA v11 — APP SHELL (stack nav + tweaks) ─────────────────── */

function App(){
  /* Stack-based navigation — §3.2 fix */
  const [stack,setStack]=useState(['splash']);
  const push=s=>setStack(p=>[...p,s]);
  const pop=()=>setStack(p=>p.length>1?p.slice(0,-1):p);
  const reset=s=>setStack([s]);
  const cur=stack[stack.length-1];

  /* Context within current route */
  const [matchId,setMatchId]=useState('m1');
  const [tipsterId,setTipsterId]=useState('t1');
  const [winShow,setWinShow]=useState(null);
  const [rewardPopup,setRewardPopup]=useState(false);
  const [toast,setToast]=useState(null);

  /* Tweaks state */
  const [showTweaks,setShowTweaks]=useState(false);
  const TWEAK_DEFAULTS=/*EDITMODE-BEGIN*/{
    "lang":"fr",
    "reduceMotion":false,
    "sound":true,
    "auroraIntensity":1,
    "streak":7,
    "coins":4250,
    "division":"captain",
    "tipsterVerified":true,
    "showBanner":true,
    "showSponsored":true,
    "timeOfDay":"night"
  }/*EDITMODE-END*/;
  const [tw,setTw]=useState(TWEAK_DEFAULTS);
  const setKey=(k,v)=>{setTw(p=>({...p,[k]:v}));window.parent?.postMessage({type:'__edit_mode_set_keys',edits:{[k]:v}},'*');};
  const t=STR[tw.lang]||STR.fr;
  const isRTL=tw.lang==='ar';

  /* Tweaks postMessage protocol */
  useEffect(()=>{
    const onMsg=e=>{
      if(e.data?.type==='__activate_edit_mode')setShowTweaks(true);
      if(e.data?.type==='__deactivate_edit_mode')setShowTweaks(false);
    };
    window.addEventListener('message',onMsg);
    window.parent?.postMessage({type:'__edit_mode_available'},'*');
    return()=>window.removeEventListener('message',onMsg);
  },[]);

  /* RTL + reduce motion */
  useEffect(()=>{
    document.documentElement.dir=isRTL?'rtl':'ltr';
    document.documentElement.lang=tw.lang;
    document.body.style.fontFamily=isRTL?"'IBM Plex Sans Arabic','Inter',sans-serif":"'Inter',sans-serif";
  },[tw.lang,isRTL]);
  useEffect(()=>{
    document.documentElement.style.setProperty('--anim-state',tw.reduceMotion?'paused':'running');
  },[tw.reduceMotion]);

  const gainCoins=amount=>{if(amount>0){setKey('coins',tw.coins+amount);setWinShow(amount);}else{setToast({msg:t.miss,kind:'error'});}};

  /* Tab bar tab routing — resets stack to top */
  const onTab=k=>{
    if(k==='home')reset('home');
    if(k==='live')reset('live');
    if(k==='tipsters')reset('tipsters');
    if(k==='profile')reset('profile');
  };
  const currentTab=cur==='home'?'home':cur==='live'?'live':(cur==='tipsters'||cur==='tipster')?'tipsters':(cur==='profile'||cur==='settings'||cur==='wallet'||cur==='verify')?'profile':'home';

  /* Body */
  let Body=null;
  switch(cur){
    case 'splash': Body=<SplashScreen t={t} onDone={()=>reset('onboarding')}/>;break;
    case 'onboarding': Body=<OnboardingScreen t={t} lang={tw.lang} onLang={v=>setKey('lang',v)} onDone={()=>reset('auth')}/>;break;
    case 'auth': Body=<AuthScreen t={t} onDone={()=>reset('home')}/>;break;
    case 'home': Body=<HomeScreen t={t} coins={tw.coins} streak={tw.streak}
      onMatch={id=>{setMatchId(id);push('match');}}
      onPredict={id=>{setMatchId(id);push('prediction');}}
      onTipster={id=>{setTipsterId(id);push('tipster');}}
      onTipsterBrowse={()=>push('tipsters')}
      onGame={k=>push(k==='wheel'?'roulette':k)}
      onSearch={()=>push('search')}
      onNotifs={()=>push('notifs')}
      onTipsterOfWeek={()=>push('tipsters')}
      onMissions={()=>setToast({msg:'Missions à venir',kind:'info'})}
      showBanner={tw.showBanner}
      showSponsored={tw.showSponsored}
      timeOfDay={tw.timeOfDay}
    />;break;
    case 'live': Body=<LiveScreen t={t} onMatch={id=>{setMatchId(id);push('match');}}/>;break;
    case 'match': Body=<MatchScreen t={t} matchId={matchId} onBack={pop}
      onPredict={()=>push('prediction')}
      onChat={()=>push('chat')}/>;break;
    case 'prediction': Body=<PredictionScreen t={t} matchId={matchId} onBack={pop}
      onLock={()=>{pop();setToast({msg:'Pick verrouillé · +462 potential',kind:'success'});}}/>;break;
    case 'tipsters': Body=<TipstersScreen t={t} onBack={pop} onTipster={id=>{setTipsterId(id);push('tipster');}}/>;break;
    case 'tipster': Body=<TipsterProfileScreen t={t} tipsterId={tipsterId} onBack={pop} onVerify={()=>push('verify')}/>;break;
    case 'verify': Body=<VerifyScreen t={t} onBack={pop} onVerified={()=>{setKey('tipsterVerified',true);setToast({msg:'Canal vérifié',kind:'success'});}}/>;break;
    case 'wallet': Body=<WalletScreen t={t} coins={tw.coins} onBack={pop}/>;break;
    case 'leaderboard': Body=<LeaderboardScreen t={t} onTipster={id=>{setTipsterId(id);push('tipster');}}/>;break;
    case 'profile': Body=<ProfileScreen t={t} coins={tw.coins} streak={tw.streak} division={tw.division}
      onWallet={()=>push('wallet')}
      onSettings={()=>push('settings')}
      onVerify={()=>{setTipsterId('me');push('verify');}}
      onLeaderboard={()=>push('leaderboard')}/>;break;
    case 'settings': Body=<SettingsScreen t={t} onBack={pop}
      lang={tw.lang} onLang={v=>setKey('lang',v)}
      reduceMotion={tw.reduceMotion} onRm={v=>setKey('reduceMotion',v)}
      sound={tw.sound} onSound={v=>setKey('sound',v)}
      forceRtl={isRTL} onRtl={v=>setKey('lang',v?'ar':'fr')}/>;break;
    case 'search': Body=<SearchScreen t={t} onBack={pop}
      onTipster={id=>{setTipsterId(id);push('tipster');}}
      onMatch={id=>{setMatchId(id);push('match');}}/>;break;
    case 'games-hub': Body=<GamesHubScreen t={t} coins={tw.coins} onGame={k=>push(k)}/>;break;
    case 'roulette': Body=<RouletteScreen t={t} onBack={pop} onWin={v=>{pop();gainCoins(v);}}/>;break;
    case 'penalty': Body=<PenaltyScreen t={t} onBack={pop} onWin={v=>{pop();gainCoins(v);}}/>;break;
    case 'scratch': Body=<ScratchScreen t={t} onBack={pop} onWin={v=>{pop();gainCoins(v);}}/>;break;
    default: Body=<HomeScreen t={t} coins={tw.coins} streak={tw.streak}/>;
  }

  /* Show TabBar on top-level tabs only */
  const showTabBar=['home','live','tipsters','profile','leaderboard','wallet','settings','search','games-hub'].includes(cur);
  const showStatusBar=!['splash','onboarding','auth'].includes(cur);

  return (
    <div className="phone-frame" data-screen-label={`01 ${cur}`} style={{width:390,height:844,position:'relative',overflow:'hidden',borderRadius:54,background:C.bg,
      boxShadow:'0 0 0 12px #000,0 0 0 14px #2a2a2e,0 40px 100px rgba(0,0,0,.6)'}}>
      <StadiumBg intensity={tw.auroraIntensity} timeOfDay={tw.timeOfDay}/>
      {showStatusBar && <StatusBar/>}
      <div style={{position:'absolute',inset:0,zIndex:5}}>
        {Body}
      </div>
      {showTabBar && <TabBar tab={currentTab} onTab={onTab} onPredict={()=>push('games-hub')} t={t}/>}
      {winShow!=null && <WinModal amount={winShow} onClose={()=>setWinShow(null)} t={t}/>}
      {rewardPopup && <RewardPopup t={t} onWatch={()=>{setRewardPopup(false);setKey('coins',tw.coins+200);setWinShow(200);}} onSkip={()=>setRewardPopup(false)}/>}
      {toast && <Toast {...toast} onClose={()=>setToast(null)}/>}
      <HomeIndicator/>

      {showTweaks && <TweaksPanel cur={cur} push={push} reset={reset} pop={pop} tw={tw} setKey={setKey} setRewardPopup={setRewardPopup} setWinShow={setWinShow} onClose={()=>{setShowTweaks(false);window.parent?.postMessage({type:'__edit_mode_dismissed'},'*');}}/>}
    </div>
  );
}

/* ── Tweaks Panel ── */
function TweaksPanel({cur,push,reset,pop,tw,setKey,setRewardPopup,setWinShow,onClose}){
  const screens=['splash','onboarding','auth','home','live','match','prediction','tipsters','tipster','verify','wallet','leaderboard','profile','settings','search','games-hub','roulette','penalty','scratch'];
  return (
    <div style={{position:'absolute',right:8,bottom:96,zIndex:300,width:300,maxHeight:640,overflowY:'auto',
      background:'rgba(8,19,26,.94)',backdropFilter:'blur(40px) saturate(180%)',
      border:`1px solid ${C.borderHi}`,borderRadius:R.lg,
      boxShadow:'0 24px 80px rgba(0,0,0,.6),inset 0 1px 0 rgba(255,255,255,.1)'}}>
      <div style={{padding:14,borderBottom:`1px solid ${C.border}`,display:'flex',alignItems:'center',gap:8,position:'sticky',top:0,background:'rgba(8,19,26,.96)',backdropFilter:'blur(20px)',zIndex:2}}>
        <div style={{width:8,height:8,borderRadius:'50%',background:C.primary,boxShadow:`0 0 8px ${C.primary}`}}/>
        <span style={{...T.title,color:C.fg,fontSize:14}}>Tweaks · v11</span>
        <button onClick={onClose} style={{marginLeft:'auto',width:26,height:26,borderRadius:'50%',background:'rgba(255,255,255,.08)',border:'none',color:C.fg2,cursor:'pointer'}}>×</button>
      </div>
      <div style={{padding:14,display:'flex',flexDirection:'column',gap:14}}>
        <TwGroup label="LANGUE">
          <div style={{display:'flex',gap:4}}>
            {['fr','en','ar'].map(L=>(
              <button key={L} onClick={()=>setKey('lang',L)} style={{flex:1,padding:'8px 0',borderRadius:8,border:'none',background:tw.lang===L?GRAD.primary:'rgba(255,255,255,.06)',color:tw.lang===L?C.bg:C.fg2,...T.titleSm,fontSize:11,cursor:'pointer'}}>{L.toUpperCase()}</button>
            ))}
          </div>
        </TwGroup>
        <TwGroup label="DIVISION" right={DIV[tw.division].label}>
          <select value={tw.division} onChange={e=>setKey('division',e.target.value)} style={{width:'100%',padding:8,background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,borderRadius:8,color:C.fg,...T.bodySm,outline:'none'}}>
            {Object.keys(DIV).map(d=><option key={d} value={d}>{DIV[d].label}</option>)}
          </select>
        </TwGroup>
        <TwSlider label="STREAK" value={tw.streak} min={0} max={30} step={1} onChange={v=>setKey('streak',v)} color={C.amber}/>
        <TwSlider label="COINS" value={tw.coins} min={0} max={100000} step={250} onChange={v=>setKey('coins',v)} color={C.gold}/>
        <TwSlider label="AURORA" value={tw.auroraIntensity} min={0} max={2} step={.1} onChange={v=>setKey('auroraIntensity',v)} color={C.primary} fmt={v=>(v*100|0)+'%'}/>
        <TwToggle label="Reduce motion" on={tw.reduceMotion} onChange={v=>setKey('reduceMotion',v)}/>
        <TwToggle label="Son" on={tw.sound} onChange={v=>setKey('sound',v)}/>
        <TwToggle label="Tipster verified" on={tw.tipsterVerified} onChange={v=>setKey('tipsterVerified',v)}/>
        <TwToggle label="Show banner ad" on={tw.showBanner} onChange={v=>setKey('showBanner',v)}/>
        <TwToggle label="Show sponsored pick" on={tw.showSponsored} onChange={v=>setKey('showSponsored',v)}/>
        <TwGroup label="TIME OF DAY">
          <div style={{display:'flex',gap:4}}>
            {['night','day'].map(T2=>(
              <button key={T2} onClick={()=>setKey('timeOfDay',T2)} style={{flex:1,padding:'8px 0',borderRadius:8,border:'none',background:tw.timeOfDay===T2?GRAD.primary:'rgba(255,255,255,.06)',color:tw.timeOfDay===T2?C.bg:C.fg2,...T.titleSm,fontSize:11,cursor:'pointer'}}>{T2.toUpperCase()}</button>
            ))}
          </div>
        </TwGroup>
        <TwGroup label="ACCÈS RAPIDE">
          <select value={cur} onChange={e=>reset(e.target.value)} style={{width:'100%',padding:8,background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,borderRadius:8,color:C.fg,...T.bodySm,outline:'none'}}>
            {screens.map(s=><option key={s} value={s}>{s}</option>)}
          </select>
        </TwGroup>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:6}}>
          <button onClick={()=>setWinShow(925)} style={{padding:10,borderRadius:8,border:'none',background:GRAD.gold,color:'#1F1500',...T.titleSm,fontSize:11,cursor:'pointer',fontWeight:700}}>🏆 Win celebration</button>
          <button onClick={()=>setRewardPopup(true)} style={{padding:10,borderRadius:8,border:'none',background:'rgba(215,151,47,.16)',color:C.amber,border:`1px solid ${C.amber}55`,...T.titleSm,fontSize:11,cursor:'pointer'}}>📺 Reward ad</button>
          <button onClick={()=>reset('verify')} style={{padding:10,borderRadius:8,border:'none',background:'rgba(20,231,184,.16)',color:C.primary,border:`1px solid ${C.primary}55`,...T.titleSm,fontSize:11,cursor:'pointer'}}>✓ Verify flow</button>
          <button onClick={()=>reset('search')} style={{padding:10,borderRadius:8,border:'none',background:'rgba(31,213,255,.16)',color:C.accent,border:`1px solid ${C.accent}55`,...T.titleSm,fontSize:11,cursor:'pointer'}}>🔍 Search AI</button>
        </div>
      </div>
    </div>
  );
}
function TwGroup({label,right,children}){
  return (
    <div>
      <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
        <span style={{...T.monoSm,color:C.fgMute,letterSpacing:'1px',fontSize:9}}>{label}</span>
        {right && <span style={{...T.monoSm,color:C.fg2,fontSize:10}}>{right}</span>}
      </div>
      {children}
    </div>
  );
}
function TwSlider({label,value,min,max,step,onChange,color,fmt}){
  const v=fmt?fmt(value):(typeof value==='number'?value.toLocaleString():value);
  return (
    <div>
      <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
        <span style={{...T.monoSm,color:C.fgMute,letterSpacing:'1px',fontSize:9}}>{label}</span>
        <span className="force-ltr" style={{...T.mono,fontSize:11,fontWeight:600,color}}>{v}</span>
      </div>
      <input type="range" min={min} max={max} step={step} value={value} onChange={e=>onChange(+e.target.value)} style={{width:'100%',accentColor:color}}/>
    </div>
  );
}
function TwToggle({label,on,onChange}){
  return (
    <label style={{display:'flex',alignItems:'center',gap:10,cursor:'pointer'}}>
      <Toggle on={on} onChange={onChange}/>
      <span style={{...T.body,color:C.fg,fontSize:13}}>{label}</span>
    </label>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
