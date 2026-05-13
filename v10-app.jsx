/* ─── RIVALA v10 — APP SHELL + TWEAKS PANEL ─────────────────────── */

function App(){
  const [screen,setScreen]=useState('splash');
  const [tab,setTab]=useState('home');
  const [matchId,setMatchId]=useState('m1');
  const [tipsterId,setTipsterId]=useState('t1');
  const [winShow,setWinShow]=useState(null);
  const [showTweaks,setShowTweaks]=useState(false);

  // Tweaks state
  const TWEAK_DEFAULTS=/*EDITMODE-BEGIN*/{
    "lang":"fr",
    "reduceMotion":false,
    "sound":true,
    "auroraIntensity":1,
    "streak":7,
    "coins":4250
  }/*EDITMODE-END*/;
  const [tw,setTw]=useState(TWEAK_DEFAULTS);
  const setKey=(k,v)=>{setTw(p=>({...p,[k]:v}));window.parent?.postMessage({type:'__edit_mode_set_keys',edits:{[k]:v}},'*');};
  const t=STR[tw.lang]||STR.fr;
  const isRTL=tw.lang==='ar';

  useEffect(()=>{
    const onMsg=e=>{
      if(e.data?.type==='__activate_edit_mode')setShowTweaks(true);
      if(e.data?.type==='__deactivate_edit_mode')setShowTweaks(false);
    };
    window.addEventListener('message',onMsg);
    window.parent?.postMessage({type:'__edit_mode_available'},'*');
    return()=>window.removeEventListener('message',onMsg);
  },[]);

  // Apply RTL on body
  useEffect(()=>{
    document.documentElement.dir=isRTL?'rtl':'ltr';
    document.documentElement.lang=tw.lang;
    document.body.style.fontFamily=isRTL?"'IBM Plex Sans Arabic','Inter',sans-serif":"'Inter',sans-serif";
  },[tw.lang,isRTL]);

  // Reduce motion: pause animations
  useEffect(()=>{
    document.documentElement.style.setProperty('--anim-state',tw.reduceMotion?'paused':'running');
  },[tw.reduceMotion]);

  const goWin=amount=>{
    if(amount>0){
      setKey('coins',tw.coins+amount);
      setWinShow(amount);
    }else{
      setScreen('home');setTab('home');
    }
  };

  // Routing
  const onTab=k=>{
    setTab(k);
    if(k==='home')setScreen('home');
    if(k==='tipsters')setScreen('tipsters');
    if(k==='games')setScreen('games-hub');
    if(k==='leaderboard')setScreen('leaderboard');
    if(k==='profile')setScreen('profile');
  };

  let Body=null;
  switch(screen){
    case 'splash':Body=<SplashScreen onDone={()=>setScreen('onboarding')} t={t}/>;break;
    case 'onboarding':Body=<OnboardingScreen onDone={()=>setScreen('auth')} t={t}/>;break;
    case 'auth':Body=<AuthScreen onDone={()=>setScreen('home')} t={t}/>;break;
    case 'home':Body=<HomeScreen 
      onMatch={id=>{setMatchId(id);setScreen('match');}} 
      onPredict={id=>{setMatchId(id);setScreen('prediction');}}
      onTipster={id=>{setTipsterId(id);setScreen('tipster');}}
      onGame={k=>setScreen(k)}
      t={t} streak={tw.streak} coins={tw.coins}/>;break;
    case 'match':Body=<MatchScreen matchId={matchId} onBack={()=>setScreen('home')} onPredict={()=>setScreen('prediction')} onChat={()=>setScreen('chat')} t={t}/>;break;
    case 'prediction':Body=<PredictionScreen matchId={matchId} onBack={()=>setScreen('match')} onWin={()=>{setScreen('home');setWinShow(925);setKey('coins',tw.coins+925);setKey('streak',tw.streak+1);}} t={t}/>;break;
    case 'tipsters':Body=<TipstersScreen onBack={()=>setScreen('home')} onTipster={id=>{setTipsterId(id);setScreen('tipster');}} t={t}/>;break;
    case 'tipster':Body=<TipsterProfileScreen tipsterId={tipsterId} onBack={()=>setScreen('tipsters')} t={t}/>;break;
    case 'chat':Body=<ChatScreen onBack={()=>setScreen('match')} t={t}/>;break;
    case 'leaderboard':Body=<LeaderboardScreen onTipster={id=>{setTipsterId(id);setScreen('tipster');}} t={t}/>;break;
    case 'profile':Body=<ProfileScreen onSettings={()=>setScreen('settings')} onWallet={()=>setScreen('wallet')} t={t} coins={tw.coins} streak={tw.streak}/>;break;
    case 'wallet':Body=<WalletScreen onBack={()=>setScreen('profile')} t={t}/>;break;
    case 'notifs':Body=<NotifsScreen onBack={()=>setScreen('home')} t={t}/>;break;
    case 'settings':Body=<SettingsScreen onBack={()=>setScreen('profile')} t={t} lang={tw.lang} onLang={v=>setKey('lang',v)} reduceMotion={tw.reduceMotion} onRm={v=>setKey('reduceMotion',v)} sound={tw.sound} onSound={v=>setKey('sound',v)}/>;break;
    case 'search':Body=<SearchScreen onBack={()=>setScreen('home')} onTipster={id=>{setTipsterId(id);setScreen('tipster');}} onMatch={id=>{setMatchId(id);setScreen('match');}} t={t}/>;break;
    case 'games-hub':Body=<GamesHubScreen onGame={k=>setScreen(k)} t={t}/>;break;
    case 'roulette':Body=<RouletteScreen onBack={()=>setScreen('games-hub')} onWin={v=>{const n=typeof v==='number'?v:0;goWin(n);setScreen('home');}} t={t}/>;break;
    case 'penalty':Body=<PenaltyScreen onBack={()=>setScreen('games-hub')} onWin={a=>{goWin(a);setScreen('home');}} t={t}/>;break;
    case 'scratch':Body=<ScratchScreen onBack={()=>setScreen('games-hub')} onWin={a=>{goWin(a);setScreen('home');}} t={t}/>;break;
    default:Body=<HomeScreen t={t} streak={tw.streak} coins={tw.coins}/>;
  }

  const showTabBar=['home','tipsters','games-hub','leaderboard','profile'].includes(screen);
  const showStatusBar=!['match','tipster','profile','splash','onboarding','auth','penalty'].includes(screen);

  return (
    <div className="phone-frame" style={{width:390,height:844,position:'relative',overflow:'hidden',borderRadius:54,background:C.bg,boxShadow:'0 0 0 12px #000,0 0 0 14px #2a2a2e,0 40px 100px rgba(0,0,0,.6)'}}>
      <AuroraBg intensity={tw.auroraIntensity}/>
      {showStatusBar && screen!=='roulette' && screen!=='scratch' && screen!=='wallet' && screen!=='notifs' && screen!=='chat' && screen!=='prediction' && screen!=='settings' && screen!=='search' && <StatusBar/>}
      <div style={{position:'absolute',inset:0,zIndex:5}}>
        {Body}
      </div>
      {showTabBar && <TabBar tab={tab} onTab={onTab} t={t}/>}
      {winShow!=null && <WinModal amount={winShow} onClose={()=>setWinShow(null)} t={t}/>}
      <HomeIndicator/>

      {showTweaks && <TweaksPanel screen={screen} setScreen={setScreen} tw={tw} setKey={setKey} setWinShow={setWinShow} onClose={()=>{setShowTweaks(false);window.parent?.postMessage({type:'__edit_mode_dismissed'},'*');}}/>}
    </div>
  );
}

function GamesHubScreen({onGame,t}){
  const games=[
    {k:'roulette',e:'🎰',title:t.rouletteTitle,sub:'Tourne et gagne jusqu\'à 1000 coins',c:C.gold,free:true,bg:'linear-gradient(135deg,#3D2A0A,#1a1500)'},
    {k:'penalty',e:'⚽',title:t.penaltyTitle,sub:'Vise et tire — 3 chances de marquer',c:C.teal,free:false,bg:'linear-gradient(135deg,#0E4520,#0A1F12)'},
    {k:'scratch',e:'🎟️',title:t.scratchTitle,sub:'Gratte la carte mystère',c:C.purple,free:false,bg:'linear-gradient(135deg,#3d1f5c,#1a0d2e)'},
  ];
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <div style={{padding:'52px 16px 12px'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
          <div style={{...T.h1,color:C.ink}}>🎮 {t.games}</div>
          <CoinChip value={4250} size="sm"/>
        </div>
        <div style={{...T.body,color:C.ink2,marginTop:6}}>Joue, gagne, dépense.</div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'12px 16px 120px',display:'flex',flexDirection:'column',gap:14}}>
        {games.map(g=>(
          <div key={g.k} onClick={()=>onGame(g.k)} className="press" style={{position:'relative',borderRadius:R.lg,overflow:'hidden',cursor:'pointer',height:140,background:g.bg,
            boxShadow:`0 12px 36px rgba(0,0,0,.4),0 0 0 1px ${g.c}33`}}>
            <Specular radius={R.lg}/>
            <div style={{position:'absolute',right:-30,top:-30,fontSize:160,opacity:.18,filter:`drop-shadow(0 0 30px ${g.c})`}}>{g.e}</div>
            <div style={{position:'relative',zIndex:2,padding:18,height:'100%',display:'flex',flexDirection:'column',justifyContent:'space-between'}}>
              {g.free && <div style={{alignSelf:'flex-start',padding:'4px 10px',borderRadius:99,background:GRAD.primary,...T.monoSm,fontSize:9,color:C.bg,letterSpacing:'1.5px'}}>FREE DAILY</div>}
              {!g.free && <div style={{alignSelf:'flex-start',padding:'4px 10px',borderRadius:99,background:'rgba(255,255,255,.06)',border:`1px solid ${g.c}55`,...T.monoSm,fontSize:9,color:g.c,letterSpacing:'1.5px',display:'inline-flex',alignItems:'center',gap:4}}>200 <span style={{fontSize:8}}>🪙</span></div>}
              <div>
                <div style={{...T.bebas,fontSize:24,color:C.ink,letterSpacing:'2px',marginBottom:4}}>{g.title}</div>
                <div style={{...T.caption,color:C.ink2}}>{g.sub}</div>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

function TweaksPanel({screen,setScreen,tw,setKey,setWinShow,onClose}){
  const screens=[
    'splash','onboarding','auth','home','match','prediction','tipsters','tipster',
    'chat','leaderboard','profile','wallet','notifs','settings','search','games-hub',
    'roulette','penalty','scratch'
  ];
  return (
    <div style={{position:'absolute',right:12,bottom:90,zIndex:300,width:300,maxHeight:560,overflowY:'auto',
      background:'rgba(8,19,26,.92)',backdropFilter:'blur(40px) saturate(180%)',
      border:`1px solid ${C.borderHi}`,borderRadius:R.lg,
      boxShadow:'0 24px 80px rgba(0,0,0,.6),inset 0 1px 0 rgba(255,255,255,.1)'}}>
      <div style={{padding:14,borderBottom:`1px solid ${C.border}`,display:'flex',alignItems:'center',gap:8}}>
        <div style={{width:8,height:8,borderRadius:'50%',background:C.teal,boxShadow:`0 0 8px ${C.teal}`}}/>
        <span style={{...T.h3,color:C.ink}}>Tweaks · v10</span>
        <button onClick={onClose} style={{marginLeft:'auto',width:24,height:24,borderRadius:'50%',background:'rgba(255,255,255,.08)',border:'none',color:C.ink2,cursor:'pointer'}}>×</button>
      </div>
      <div style={{padding:14,display:'flex',flexDirection:'column',gap:14}}>
        <div>
          <div style={{...T.monoSm,color:C.ink3,marginBottom:6,letterSpacing:'1.5px'}}>SCREEN</div>
          <select value={screen} onChange={e=>setScreen(e.target.value)} style={{width:'100%',padding:10,background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,borderRadius:8,color:C.ink,...T.body,outline:'none'}}>
            {screens.map(s=><option key={s} value={s}>{s}</option>)}
          </select>
        </div>
        <div>
          <div style={{...T.monoSm,color:C.ink3,marginBottom:6,letterSpacing:'1.5px'}}>LANG</div>
          <div style={{display:'flex',gap:4}}>
            {['fr','en','ar'].map(L=>(
              <button key={L} onClick={()=>setKey('lang',L)} style={{flex:1,padding:'8px 0',borderRadius:8,border:'none',background:tw.lang===L?GRAD.primary:'rgba(255,255,255,.06)',color:tw.lang===L?C.bg:C.ink2,...T.h3,fontSize:12,cursor:'pointer'}}>{L.toUpperCase()}</button>
            ))}
          </div>
        </div>
        <div>
          <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
            <span style={{...T.monoSm,color:C.ink3,letterSpacing:'1.5px'}}>STREAK</span>
            <span style={{...T.mono,fontSize:12,color:C.hot}}>{tw.streak}</span>
          </div>
          <input type="range" min={0} max={50} value={tw.streak} onChange={e=>setKey('streak',+e.target.value)} style={{width:'100%',accentColor:C.hot}}/>
        </div>
        <div>
          <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
            <span style={{...T.monoSm,color:C.ink3,letterSpacing:'1.5px'}}>COINS</span>
            <span style={{...T.mono,fontSize:12,color:C.gold}}>{tw.coins.toLocaleString()}</span>
          </div>
          <input type="range" min={0} max={50000} step={250} value={tw.coins} onChange={e=>setKey('coins',+e.target.value)} style={{width:'100%',accentColor:C.gold}}/>
        </div>
        <div>
          <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
            <span style={{...T.monoSm,color:C.ink3,letterSpacing:'1.5px'}}>AURORA</span>
            <span style={{...T.mono,fontSize:12,color:C.teal}}>{(tw.auroraIntensity*100|0)}%</span>
          </div>
          <input type="range" min={0} max={1.5} step={.1} value={tw.auroraIntensity} onChange={e=>setKey('auroraIntensity',+e.target.value)} style={{width:'100%',accentColor:C.teal}}/>
        </div>
        <label style={{display:'flex',alignItems:'center',gap:10,cursor:'pointer'}}>
          <input type="checkbox" checked={tw.reduceMotion} onChange={e=>setKey('reduceMotion',e.target.checked)}/>
          <span style={{...T.body,color:C.ink}}>Reduce motion</span>
        </label>
        <div style={{display:'flex',gap:6,flexWrap:'wrap'}}>
          <button onClick={()=>setWinShow(925)} style={{flex:1,padding:10,borderRadius:8,border:'none',background:GRAD.gold,color:'#1a1500',...T.h3,fontSize:11,cursor:'pointer',fontWeight:700}}>🏆 Trigger WIN</button>
          <button onClick={()=>setScreen('roulette')} style={{flex:1,padding:10,borderRadius:8,border:'none',background:GRAD.primary,color:C.bg,...T.h3,fontSize:11,cursor:'pointer',fontWeight:700}}>🎰 Roulette</button>
          <button onClick={()=>setScreen('penalty')} style={{flex:1,padding:10,borderRadius:8,border:'none',background:'rgba(20,231,184,.15)',color:C.teal,border:`1px solid ${C.teal}55`,...T.h3,fontSize:11,cursor:'pointer'}}>⚽ Penalty</button>
          <button onClick={()=>setScreen('scratch')} style={{flex:1,padding:10,borderRadius:8,border:'none',background:'rgba(164,110,240,.15)',color:C.purple,border:`1px solid ${C.purple}55`,...T.h3,fontSize:11,cursor:'pointer'}}>🎟️ Scratch</button>
        </div>
      </div>
    </div>
  );
}

window.GamesHubScreen=GamesHubScreen;
ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
