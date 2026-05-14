/* ─── RIVALA v10 — SCREENS ─────────────────────────────────────── */

function SplashScreen({onDone,t}){
  const [p,setP]=useState(0);
  useEffect(()=>{const s=Date.now();const id=setInterval(()=>{const x=Math.min((Date.now()-s)/2200,1);setP(x);if(x>=1){clearInterval(id);setTimeout(onDone,150);}},40);return()=>clearInterval(id);},[onDone]);
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:24,gap:18}}>
      <Spotlight intensity={.5} top={-40}/>
      <div style={{position:'relative',zIndex:5,display:'flex',flexDirection:'column',alignItems:'center',gap:14,marginTop:-30}}>
        <Logo size={64} mode="lockup"/>
        <div style={{...T.monoSm,color:C.teal,letterSpacing:'4px'}}>FOOTBALL · LIVE · RIVALS</div>
      </div>
      <div style={{position:'relative',zIndex:5,display:'flex',gap:8,marginTop:24}}>
        {[{l:'3.2M',s:'PICKS'},{l:'47',s:'LEAGUES'},{l:'LIVE',s:'NOW'}].map((s,i)=>(
          <LGTile key={i} level="subtle" radius={99} padding={0} style={{display:'flex',alignItems:'center',gap:6,padding:'6px 12px'}}>
            {s.l==='LIVE'?<LiveDot size={6}/>:null}
            <span style={{...T.mono,fontSize:11,color:C.ink,fontWeight:700}}>{s.l}</span>
            <span style={{...T.monoSm,fontSize:8,color:C.ink3}}>{s.s}</span>
          </LGTile>
        ))}
      </div>
      <div style={{position:'absolute',bottom:60,left:24,right:24,zIndex:5}}>
        <div style={{height:3,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden'}}>
          <div style={{height:'100%',width:`${p*100}%`,background:GRAD.primary,transition:'width 50ms linear',boxShadow:`0 0 10px ${C.teal}`}}/>
        </div>
        <div style={{...T.monoSm,fontSize:9,color:C.ink3,textAlign:'center',marginTop:10}}>v10 FINAL</div>
      </div>
    </div>
  );
}

function OnboardingScreen({onDone,t}){
  const [s,setS]=useState(0);
  const slides=t.onb;
  const isLast=s===slides.length-1;
  const stImgs=[IMG.st1,IMG.st4,IMG.st3,IMG.st2];
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{position:'absolute',inset:0,backgroundImage:`url(${stImgs[s]})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.42,transition:'opacity 400ms'}}/>
      <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(2,10,13,.5) 0%,rgba(2,10,13,.95) 70%)'}}/>
      <div style={{position:'relative',zIndex:2,padding:'56px 20px 20px',display:'flex',justifyContent:'space-between',alignItems:'center'}}>
        <Logo size={22} mode="lockup"/>
        {!isLast && <button onClick={onDone} style={{...T.body,color:C.ink3,background:'none',border:'none',cursor:'pointer',padding:8}}>{t.skip}</button>}
      </div>
      <div style={{flex:1,position:'relative',zIndex:2,display:'flex',flexDirection:'column',justifyContent:'flex-end',padding:'0 24px 24px'}}>
        <div style={{...T.monoSm,color:C.teal,marginBottom:10,letterSpacing:'2px'}}>{`0${s+1}`} / {`0${slides.length}`}</div>
        <div style={{...T.hero,fontSize:42,color:C.ink,marginBottom:14,lineHeight:.95}}>{slides[s].t}</div>
        <div style={{...T.bodyLg,color:C.ink2,marginBottom:32,maxWidth:280}}>{slides[s].s}</div>
        <div style={{display:'flex',gap:6,marginBottom:24}}>
          {slides.map((_,i)=><div key={i} style={{height:3,flex:i===s?2:1,borderRadius:99,background:i===s?GRAD.primary:'rgba(255,255,255,.15)',transition:'all 300ms'}}/>)}
        </div>
        <div style={{display:'flex',gap:10}}>
          <LGButton variant="primary" full size="lg" onClick={()=>isLast?onDone():setS(s+1)}>{isLast?t.enterArena:'›'}</LGButton>
        </div>
      </div>
    </div>
  );
}

function HomeScreen({onMatch,onPredict,onTipster,onGame,t,streak,coins}){
  const live=MATCHES.filter(m=>m.status==='live');
  const soon=MATCHES.filter(m=>m.status==='soon');
  return (
    <div style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:120}}>
      {/* Top bar with logo + stats */}
      <div style={{position:'sticky',top:0,zIndex:20,padding:'52px 16px 12px',background:'linear-gradient(180deg,rgba(2,10,13,.92) 0%,rgba(2,10,13,.5) 80%,transparent 100%)',backdropFilter:'blur(16px)'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:12}}>
          <Logo size={22} mode="lockup"/>
          <div style={{display:'flex',gap:10,alignItems:'center'}}>
            <StreakFlame days={streak} size="sm"/>
            <CoinChip value={coins} size="sm"/>
          </div>
        </div>
      </div>

      {/* Hero stat strip — division progress + leaderboard rank */}
      <div style={{padding:'8px 16px 16px'}}>
        <LGTile level="accent" padding={16} radius={R.lg}>
          <div style={{display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:10}}>
            <div>
              <div style={{...T.monoSm,color:C.teal,marginBottom:4}}>{t.myDivision}</div>
              <div style={{display:'flex',alignItems:'center',gap:8}}>
                <DivBadge div="captain" size="md"/>
                <span style={{...T.h2,color:C.ink}}>Captain II</span>
              </div>
            </div>
            <div style={{textAlign:'right'}}>
              <div style={{...T.monoSm,color:C.ink3,marginBottom:4}}>{t.yourRank}</div>
              <div style={{...T.monoLg,fontSize:24,color:C.gold}}>#247</div>
            </div>
          </div>
          <div style={{height:6,background:'rgba(255,255,255,.08)',borderRadius:99,overflow:'hidden',marginBottom:6}}>
            <div style={{height:'100%',width:'72%',background:GRAD.primary,boxShadow:`0 0 12px ${C.teal}aa`}}/>
          </div>
          <div style={{display:'flex',justifyContent:'space-between'}}>
            <span style={{...T.caption,color:C.ink3}}>2,180 / 3,000 XP</span>
            <span style={{...T.caption,color:C.teal}}>{t.progressTo} Ultra ›</span>
          </div>
        </LGTile>
      </div>

      {/* Live banner */}
      {live.length>0 && (
        <div style={{padding:'0 16px 16px'}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10}}>
            <div style={{...T.h2,color:C.ink,display:'flex',alignItems:'center',gap:8}}><LiveDot/> {t.live}</div>
            <span style={{...T.caption,color:C.ink3}}>{live.length} {t.matchDay}</span>
          </div>
          <MatchBanner m={live[0]} onTap={()=>onMatch(live[0].id)} t={t} large/>
        </div>
      )}

      {/* Games row — 3 cards */}
      <div style={{padding:'4px 16px 16px'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10}}>
          <div style={{...T.h2,color:C.ink}}>🎮 {t.games}</div>
          <span style={{...T.caption,color:C.teal}}>{t.freeDaily}</span>
        </div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8}}>
          {[
            {k:'roulette',l:t.rouletteTitle,e:'🎰',c:C.gold,free:true},
            {k:'penalty',l:t.penaltyTitle,e:'⚽',c:C.teal,free:false},
            {k:'scratch',l:t.scratchTitle,e:'🎟️',c:C.purple,free:false},
          ].map(g=>(
            <LGTile key={g.k} level="base" padding={12} radius={R.md} onClick={()=>onGame(g.k)} style={{textAlign:'center',cursor:'pointer',position:'relative'}}>
              {g.free && <div style={{position:'absolute',top:6,right:6,padding:'2px 6px',borderRadius:99,background:GRAD.primary,...T.monoSm,fontSize:7,color:C.bg,letterSpacing:'1px',zIndex:3}}>FREE</div>}
              <div style={{fontSize:30,marginBottom:6,filter:`drop-shadow(0 0 10px ${g.c}88)`}}>{g.e}</div>
              <div style={{...T.monoSm,fontSize:9,color:C.ink2,letterSpacing:'.8px'}}>{g.l.toUpperCase()}</div>
            </LGTile>
          ))}
        </div>
      </div>

      {/* Top tipsters horizontal scroll */}
      <div style={{padding:'4px 0 16px'}}>
        <div style={{padding:'0 16px',display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10}}>
          <div style={{...T.h2,color:C.ink}}>⭐ {t.tipsters}</div>
          <span style={{...T.caption,color:C.teal}}>›</span>
        </div>
        <div style={{display:'flex',gap:10,overflowX:'auto',padding:'0 16px',scrollSnapType:'x mandatory'}}>
          {TIPSTERS.slice(0,5).map(tp=>(
            <div key={tp.id} onClick={()=>onTipster(tp.id)} className="press" style={{flex:'0 0 140px',scrollSnapAlign:'start',cursor:'pointer'}}>
              <LGTile level="base" padding={12} radius={R.md} style={{textAlign:'center'}}>
                <Avatar src={tp.av} size={50} div={tp.div}/>
                <div style={{...T.h3,fontSize:13,color:C.ink,marginTop:8,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tp.h}</div>
                <div style={{display:'flex',justifyContent:'center',alignItems:'baseline',gap:3,marginTop:4}}>
                  <span style={{...T.monoLg,fontSize:18,color:C.acid}}>{tp.wr}</span>
                  <span style={{...T.monoSm,fontSize:9,color:C.ink3}}>%</span>
                </div>
                <div style={{...T.monoSm,fontSize:8,color:C.ink3,marginTop:2}}>{tp.roi} ROI</div>
              </LGTile>
            </div>
          ))}
        </div>
      </div>

      {/* Upcoming matches */}
      {soon.length>0 && (
        <div style={{padding:'4px 16px 16px'}}>
          <div style={{...T.h2,color:C.ink,marginBottom:10}}>⏱ {t.matchDay}</div>
          <div style={{display:'flex',flexDirection:'column',gap:10}}>
            {soon.map(m=><MatchBanner key={m.id} m={m} onTap={()=>onPredict(m.id)} t={t}/>)}
          </div>
        </div>
      )}
    </div>
  );
}

function MatchScreen({matchId,onBack,onPredict,onChat,t}){
  const m=MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const tH=TEAMS[m.h]||{},tA=TEAMS[m.a]||{};
  return (
    <div style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:120}}>
      {/* Hero with stadium photo + score */}
      <div style={{position:'relative',height:340,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:`url(${m.img})`,backgroundSize:'cover',backgroundPosition:'center',transform:'scale(1.05)'}}/>
        <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(2,10,13,.5) 0%,rgba(2,10,13,.4) 50%,rgba(2,10,13,1) 100%)'}}/>
        <Spotlight intensity={.3} top={40}/>
        <StatusBar/>
        <div style={{position:'absolute',top:56,left:14,zIndex:30}}>
          <div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',backdropFilter:'blur(20px)',background:'rgba(0,0,0,.4)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer'}}>
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke={C.ink} strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="flip-rtl"><path d="M15 18l-6-6 6-6"/></svg>
          </div>
        </div>
        <div style={{position:'absolute',bottom:20,left:0,right:0,zIndex:5,padding:'0 20px',textAlign:'center'}}>
          {m.status==='live' && (
            <div style={{display:'inline-flex',alignItems:'center',gap:6,padding:'5px 12px',borderRadius:R.pill,background:'rgba(255,71,87,.18)',border:'1px solid rgba(255,71,87,.4)',marginBottom:10}}>
              <LiveDot size={6}/><span style={{...T.monoSm,color:C.loss,fontSize:9}}>{t.live} · {m.min}'</span>
            </div>
          )}
          <div style={{...T.caption,color:C.ink2,marginBottom:14}}>{m.league}</div>
          <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:14}}>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
              <Crest code={m.h} c={tH.c} c2={tH.c2} size={64}/>
              <div style={{...T.bebas,fontSize:16,color:C.ink}}>{m.h}</div>
            </div>
            <div className="rs" style={{...T.monoHero,color:C.ink,animation:'scoreGlow 3s infinite'}}>
              {m.score[0]}<span style={{color:C.ink3,margin:'0 8px'}}>·</span>{m.score[1]}
            </div>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
              <Crest code={m.a} c={tA.c} c2={tA.c2} size={64}/>
              <div style={{...T.bebas,fontSize:16,color:C.ink}}>{m.a}</div>
            </div>
          </div>
        </div>
      </div>

      {/* Stats */}
      <div style={{padding:'16px',display:'flex',flexDirection:'column',gap:12}}>
        <LGTile level="base" padding={14} radius={R.md}>
          <div style={{...T.monoSm,color:C.teal,marginBottom:10,letterSpacing:'2px'}}>STATS LIVE</div>
          {[
            {l:'Possession',v1:58,v2:42,fmt:n=>`${n}%`},
            {l:'xG',v1:m.xG[0],v2:m.xG[1],fmt:n=>n.toFixed(1)},
            {l:'Tirs cadrés',v1:7,v2:4,fmt:n=>n},
            {l:'Corners',v1:6,v2:3,fmt:n=>n},
          ].map((s,i)=>{
            const total=s.v1+s.v2;
            return (
              <div key={i} style={{marginBottom:10}}>
                <div style={{display:'flex',justifyContent:'space-between',marginBottom:4}}>
                  <span style={{...T.mono,fontSize:13,color:C.ink,fontWeight:700}}>{s.fmt(s.v1)}</span>
                  <span style={{...T.caption,color:C.ink2}}>{s.l}</span>
                  <span style={{...T.mono,fontSize:13,color:C.ink,fontWeight:700}}>{s.fmt(s.v2)}</span>
                </div>
                <div style={{display:'flex',height:4,borderRadius:99,overflow:'hidden',background:'rgba(255,255,255,.06)'}}>
                  <div style={{width:`${(s.v1/total)*100}%`,background:GRAD.primary}}/>
                  <div style={{width:`${(s.v2/total)*100}%`,background:`linear-gradient(90deg,${C.purple},${C.gold})`}}/>
                </div>
              </div>
            );
          })}
        </LGTile>

        {/* AI Insight */}
        <LGTile level="accent" padding={14} radius={R.md}>
          <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:8}}>
            <div style={{width:24,height:24,borderRadius:'50%',background:GRAD.primary,display:'flex',alignItems:'center',justifyContent:'center'}}>
              <span style={{fontSize:14}}>✦</span>
            </div>
            <span style={{...T.monoSm,color:C.teal,letterSpacing:'1.5px'}}>{t.aiInsight}</span>
            <div style={{marginLeft:'auto',...T.monoSm,fontSize:9,color:C.acid}}>{t.confidence} 84%</div>
          </div>
          <div style={{...T.bodyLg,color:C.ink,lineHeight:1.5}}>PSG domine la possession et la xG. Real Madrid press fort mais fatigue. Probabilité d'un 3ème but : <span style={{color:C.teal,fontWeight:700}}>67%</span>.</div>
        </LGTile>

        {/* Crowd pick */}
        <LGTile level="base" padding={14} radius={R.md}>
          <div style={{...T.monoSm,color:C.ink3,marginBottom:10,letterSpacing:'2px'}}>CROWD PICK · {(m.locking/1000|0)}K</div>
          <div style={{display:'flex',height:36,borderRadius:R.sm,overflow:'hidden',marginBottom:8}}>
            <div style={{width:'62%',background:`linear-gradient(90deg,${tH.c}aa,${tH.c}55)`,display:'flex',alignItems:'center',padding:'0 10px',...T.bebas,fontSize:14,color:C.ink}}>{m.h} 62%</div>
            <div style={{width:'14%',background:'rgba(255,255,255,.08)',display:'flex',alignItems:'center',justifyContent:'center',...T.bebas,fontSize:11,color:C.ink2}}>X 14%</div>
            <div style={{width:'24%',background:`linear-gradient(90deg,${tA.c}55,${tA.c}aa)`,display:'flex',alignItems:'center',justifyContent:'flex-end',padding:'0 10px',...T.bebas,fontSize:14,color:C.ink}}>{m.a} 24%</div>
          </div>
        </LGTile>

        <div style={{display:'flex',gap:10}}>
          <LGButton variant="secondary" full onClick={onChat} icon="💬">Chat live</LGButton>
          <LGButton variant="primary" full size="lg" onClick={onPredict}>{t.lockIn}</LGButton>
        </div>
      </div>
    </div>
  );
}

window.SplashScreen=SplashScreen;window.OnboardingScreen=OnboardingScreen;
window.HomeScreen=HomeScreen;window.MatchScreen=MatchScreen;
