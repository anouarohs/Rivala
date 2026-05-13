/* ─── v4 AURORA — SCREENS 1: Splash, Onboarding, Home, Match ───────────── */

function SplashScreen({onDone,t}){
  const [progress,setProgress]=useState(0);
  useEffect(()=>{
    const start=Date.now();
    const id=setInterval(()=>{
      const p=Math.min((Date.now()-start)/2400,1);
      setProgress(p);
      if(p>=1){clearInterval(id);setTimeout(onDone,200);}
    },50);
    return ()=>clearInterval(id);
  },[onDone]);
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:24,gap:24}}>
    <Spotlight intensity={.45} top={-40}/>
    <div style={{position:'relative',zIndex:5,display:'flex',flexDirection:'column',alignItems:'center',gap:16,marginTop:-40}}>
      <RivalaLogo size="xl" mode="lockup" glow/>
      <div style={{...TY.monoSm,color:T.primary,letterSpacing:'3px',marginTop:8}}>FOOTBALL · LIVE · RIVALS</div>
    </div>
    <div style={{position:'relative',zIndex:5,display:'flex',gap:8,marginTop:32}}>
      {[{l:'3.2M',s:'PICKS'},{l:'47',s:'LEAGUES'},{l:'LIVE',s:'NOW'}].map((s,i)=>(
        <LGTile key={i} level="subtle" padding={10} style={{borderRadius:99,display:'flex',alignItems:'center',gap:6,padding:'8px 14px'}}>
          {s.l==='LIVE'?<LiveDot size={6}/>:null}
          <span style={{...TY.monoMd,fontSize:12,color:T.fg}}>{s.l}</span>
          <span style={{...TY.monoSm,color:T.muted}}>{s.s}</span>
        </LGTile>
      ))}
    </div>
    <div style={{position:'absolute',bottom:60,left:24,right:24,zIndex:5}}>
      <div style={{height:3,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden'}}>
        <div style={{height:'100%',width:`${progress*100}%`,background:`linear-gradient(90deg,${T.primary},${T.accent})`,transition:'width 50ms linear',boxShadow:`0 0 10px ${T.primary}`}}/>
      </div>
      <div style={{...TY.monoSm,color:T.muted,textAlign:'center',marginTop:10}}>v4 AURORA</div>
    </div>
  </div>);
}

function OnboardingScreen({onDone,t}){
  const [slide,setSlide]=useState(0);
  const slides=[
    {title:t.onb1Title,sub:t.onb1Sub,icon:'live'},
    {title:t.onb2Title,sub:t.onb2Sub,icon:'climb'},
    {title:t.onb3Title,sub:t.onb3Sub,icon:'chat'},
    {title:t.onb4Title,sub:t.onb4Sub,icon:'sso'},
  ];
  useEffect(()=>{
    if(slide>=slides.length-1) return;
    const id=setTimeout(()=>setSlide(s=>s+1),5500);
    return ()=>clearTimeout(id);
  },[slide]);
  const cur=slides[slide];
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',padding:'56px 20px 24px'}}>
    <Spotlight intensity={.3}/>
    <div style={{position:'relative',zIndex:5,display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:20}}>
      <RivalaLogo size="sm" mode="lockup"/>
      <button onClick={onDone} style={{...TY.body,color:T.muted,background:'none',border:'none',cursor:'pointer'}}>{t.skip}</button>
    </div>
    <div style={{position:'relative',zIndex:5,flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:24}}>
      <div style={{position:'relative',width:200,height:200}}>
        <div className="reduce-static" style={{position:'absolute',inset:0,borderRadius:'50%',
          background:`conic-gradient(from ${slide*90}deg,${T.primary} 0deg,${T.accent} 90deg,${T.purple} 180deg,transparent 280deg,${T.primary} 360deg)`,
          animation:'spinSlow 8s linear infinite',filter:'blur(8px)',opacity:.55}}/>
        <LGTile level="heavy" padding={0} style={{position:'absolute',inset:14,borderRadius:'50%',display:'flex',alignItems:'center',justifyContent:'center'}}>
          {cur.icon==='live' && <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}><LiveDot size={14}/><span style={{...TY.monoLg,color:T.fg}}>2 · 1</span><span style={{...TY.monoSm,color:T.loss}}>LIVE 68'</span></div>}
          {cur.icon==='climb' && <DivisionBadge division="elite" size="xl"/>}
          {cur.icon==='chat' && <svg width="80" height="80" viewBox="0 0 24 24" fill="none" stroke={T.primary} strokeWidth="1.5"><path d="M3 6 a 2 2 0 0 1 2 -2 h 14 a 2 2 0 0 1 2 2 v 10 a 2 2 0 0 1 -2 2 H 8 l -4 4 V 6 Z"/></svg>}
          {cur.icon==='sso' && <RivalaLogo size="lg" mode="mark"/>}
        </LGTile>
      </div>
      <div style={{textAlign:'center',maxWidth:320}}>
        <h1 style={{...TY.display,color:T.fg,marginBottom:12}}>{cur.title}</h1>
        <p style={{...TY.bodyLg,color:T.muted}}>{cur.sub}</p>
      </div>
    </div>
    <div style={{position:'relative',zIndex:5,display:'flex',justifyContent:'center',gap:6,marginBottom:20}}>
      {slides.map((_,i)=>(
        <div key={i} onClick={()=>setSlide(i)} style={{width:i===slide?22:6,height:6,borderRadius:99,background:i===slide?T.primary:'rgba(255,255,255,.18)',transition:'all 250ms',cursor:'pointer'}}/>
      ))}
    </div>
    {slide===slides.length-1 ? (
      <div style={{position:'relative',zIndex:5,display:'flex',flexDirection:'column',gap:8}}>
        <LGButton variant="primary" full onClick={onDone}>{t.signApple}</LGButton>
        <LGButton variant="secondary" full onClick={onDone}>{t.signGoogle}</LGButton>
        <LGButton variant="ghost" full onClick={onDone}>{t.signPhone}</LGButton>
        <div style={{display:'flex',alignItems:'center',gap:8,padding:'8px 4px',color:T.muted}}>
          <div style={{width:16,height:16,borderRadius:4,border:`1.5px solid ${T.primary}`,display:'flex',alignItems:'center',justifyContent:'center',background:'rgba(20,231,184,.15)'}}>
            <svg width="10" height="10" viewBox="0 0 16 16"><path d="M3 8 L6 11 L13 4" stroke={T.primary} strokeWidth="2" fill="none"/></svg>
          </div>
          <span style={{...TY.caption}}>{t.age18}</span>
        </div>
      </div>
    ) : (
      <LGButton variant="primary" full onClick={()=>setSlide(s=>s+1)}>Next →</LGButton>
    )}
  </div>);
}

function HomeScreen({onMatch,onTipster,onPredict,t,streak,coins}){
  const [scrolled,setScrolled]=useState(false);
  const scrollRef=useRef();
  const heroMatches = MATCHES.filter(m=>m.status==='live');
  const onScroll=(e)=>setScrolled(e.target.scrollTop>40);
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div ref={scrollRef} onScroll={onScroll} style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:90,position:'relative'}}>
      <Spotlight intensity={.18}/>
      <TopBar
        leading={<RivalaLogo size="sm" mode="lockup"/>}
        trailing={<>
          <StreakFlame days={streak}/>
          <CoinChip value={coins} glow/>
          <RivalaAvatar src="https://i.pravatar.cc/100?u=me" division="captain" size={34} status="online"/>
        </>}
      />
      <div style={{padding:'8px 16px 0',position:'relative',zIndex:2}}>
        {/* Hero rail */}
        <div style={{display:'flex',gap:12,overflowX:'auto',scrollSnapType:'x mandatory',padding:'2px 2px 14px',margin:'0 -16px',paddingLeft:16,paddingRight:16}}>
          {heroMatches.map(m=>(
            <div key={m.id} style={{flex:'0 0 90%',scrollSnapAlign:'start'}}>
              <LiveHeroCard match={m} onTap={()=>onMatch(m.id)} t={t}/>
            </div>
          ))}
        </div>
        {/* Active picks */}
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginTop:18,marginBottom:10}}>
          <h2 style={{...TY.h2,color:T.fg}}>{t.activePicks}</h2>
          <span style={{...TY.caption,color:T.primary,fontWeight:600}}>3</span>
        </div>
        <div style={{display:'flex',gap:10,overflowX:'auto',padding:'2px 2px 8px',margin:'0 -16px',paddingLeft:16,paddingRight:16}}>
          {[
            {team:'Bayern',pick:'Win',odds:2.10,gain:420,status:'live'},
            {team:'Real Madrid',pick:'Over 2.5',odds:1.85,gain:185,status:'soon'},
            {team:'Liverpool',pick:'Draw',odds:3.20,gain:320,status:'soon'},
          ].map((p,i)=>(
            <LGTile key={i} padding={12} style={{flex:'0 0 180px',display:'flex',flexDirection:'column',gap:6}}>
              <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
                <span style={{...TY.body,color:T.fg,fontWeight:700}}>{p.team}</span>
                {p.status==='live' && <LiveDot size={6}/>}
              </div>
              <div style={{...TY.caption,color:T.muted}}>{p.pick}</div>
              <div style={{display:'flex',alignItems:'baseline',gap:6,marginTop:4}}>
                <span style={{...TY.monoSm,color:T.muted}}>×</span>
                <span style={{...TY.monoMd,color:T.fg}}>{p.odds.toFixed(2)}</span>
                <span style={{...TY.monoMd,color:T.profit,marginLeft:'auto'}}>+{p.gain}</span>
              </div>
            </LGTile>
          ))}
        </div>
        {/* Friends activity */}
        <div style={{...TY.h2,color:T.fg,marginTop:20,marginBottom:10}}>Friends</div>
        <div style={{display:'flex',gap:10,overflowX:'auto',margin:'0 -16px',padding:'2px 16px 8px'}}>
          {FRIENDS.map(f=>(
            <div key={f.id} style={{display:'flex',flexDirection:'column',alignItems:'center',gap:4,minWidth:60}}>
              <div style={{position:'relative'}}>
                <RivalaAvatar src={f.avatar} division="rookie" size={48} ring={false}/>
                <div className="reduce-static" style={{position:'absolute',inset:-3,borderRadius:'50%',border:`2px solid ${f.color}`,boxShadow:`0 0 10px ${f.color}`,animation:f.action==='live'?'livePulse 2s ease-in-out infinite':'none'}}/>
              </div>
              <span style={{...TY.caption,color:T.fg,fontWeight:600}}>{f.name}</span>
              <span style={{...TY.monoSm,color:f.color,fontSize:9}}>{f.action}</span>
            </div>
          ))}
        </div>
        {/* Top tipsters */}
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginTop:20,marginBottom:10}}>
          <h2 style={{...TY.h2,color:T.fg}}>{t.topTipsters}</h2>
          <span style={{...TY.caption,color:T.primary,fontWeight:600,cursor:'pointer'}}>View all →</span>
        </div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
          {TIPSTERS.slice(0,4).map(tp=>(
            <TipsterCard key={tp.id} tipster={tp} onTap={()=>onTipster(tp.id)}/>
          ))}
        </div>
        {/* Upcoming */}
        <h2 style={{...TY.h2,color:T.fg,marginTop:20,marginBottom:10}}>{t.upcoming}</h2>
        <div style={{display:'flex',flexDirection:'column',gap:10}}>
          {MATCHES.filter(m=>m.status==='upcoming').map(m=>(
            <MatchRowCard key={m.id} match={m} onPredict={()=>onPredict(m.id)}/>
          ))}
        </div>
      </div>
    </div>
    <TabBar active="home" onChange={(id)=>{}} scrolled={scrolled} t={t}/>
  </div>);
}

function MatchScreen({matchId,onBack,onLockIn,t}){
  const m = MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const [scrolled,setScrolled]=useState(false);
  const stadium='https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=900&q=70&auto=format';
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div onScroll={(e)=>setScrolled(e.target.scrollTop>40)} style={{flex:1,overflowY:'auto',paddingBottom:90,position:'relative'}}>
      {/* Hero stadium */}
      <div style={{position:'relative',height:300,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:`url(${stadium})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.6}}/>
        <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(5,14,18,.4) 0%,rgba(5,14,18,.95) 100%)'}}/>
        <Spotlight intensity={.4} top={-30}/>
        <TopBar
          leading={<button onClick={onBack} className="lg-subtle" style={{width:36,height:36,borderRadius:12,display:'flex',alignItems:'center',justifyContent:'center',border:'1px solid rgba(255,255,255,.12)',cursor:'pointer'}}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2" className="flip-rtl"><path d="M15 6 L9 12 L15 18"/></svg>
          </button>}
          title="Match Center"
          subtitle={m.league}
        />
        <div style={{position:'absolute',bottom:20,left:0,right:0,display:'flex',flexDirection:'column',alignItems:'center',gap:6,zIndex:5}}>
          <div style={{display:'flex',alignItems:'center',gap:8}}>
            <LiveDot/>
            <span style={{...TY.monoSm,color:T.loss,letterSpacing:1}}>LIVE · {m.minute}'</span>
          </div>
          <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:14,width:'100%',padding:'0 24px'}}>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
              <Crest name={m.home} color={m.homeColor} size={56}/>
              <span style={{...TY.body,color:T.fg,fontWeight:700}}>{m.home}</span>
            </div>
            <div className="reduce-static" style={{...TY.monoHero,color:T.fg,animation:'scoreGlow 3s ease-in-out infinite'}}>{m.score[0]} · {m.score[1]}</div>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
              <Crest name={m.away} color={m.awayColor} size={56}/>
              <span style={{...TY.body,color:T.fg,fontWeight:700}}>{m.away}</span>
            </div>
          </div>
        </div>
      </div>
      {/* Stats bento */}
      <div style={{padding:'18px 16px 0',display:'grid',gridTemplateColumns:'1fr 1fr',gap:10,position:'relative',zIndex:2}}>
        <KpiTile label="Possession" value={`${m.possession?m.possession[0]:58}%`} delta={`vs ${m.possession?m.possession[1]:42}%`} deltaColor={T.muted}/>
        <KpiTile label="Tirs" value="12 · 9" delta="5 cadrés"/>
        <KpiTile label="Corners" value="7 · 5"/>
        <KpiTile label="xG" value={m.xG?`${m.xG[0]} · ${m.xG[1]}`:'1.8 · 1.1'}/>
        <KpiTile label="Fautes" value="9 · 11"/>
        <KpiTile label="Cartons" value="2Y · 3Y"/>
      </div>
      <div style={{padding:'14px 16px 0'}}>
        <AIInsightCard homeName={m.home} awayName={m.away}/>
      </div>
      <div style={{padding:'16px'}}>
        <LGButton variant="primary" full onClick={onLockIn} style={{minHeight:54,fontSize:15}}>{t.lockIn} →</LGButton>
      </div>
    </div>
  </div>);
}

window.SplashScreen=SplashScreen;window.OnboardingScreen=OnboardingScreen;window.HomeScreen=HomeScreen;window.MatchScreen=MatchScreen;
