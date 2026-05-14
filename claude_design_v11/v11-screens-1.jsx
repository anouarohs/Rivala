/* ─── RIVALA v11 — SCREENS 1: Splash, Onboarding, Auth, Home ──────── */

/* ── Splash ── */
function SplashScreen({onDone,t}){
  useEffect(()=>{const id=setTimeout(()=>onDone(),1800);return()=>clearTimeout(id);},[]);
  return (
    <div onClick={onDone} style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:18,cursor:'pointer',background:GRAD.stadium}}>
      <div style={{animation:'popIn .8s cubic-bezier(.34,1.56,.64,1)'}}>
        <Wordmark size={56}/>
      </div>
      <div style={{...T.body,color:C.fg2,textAlign:'center',padding:'0 40px',animation:'fadeIn .8s .3s both'}}>{t.tagline}</div>
      <div style={{marginTop:24,width:120,height:3,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden'}}>
        <div style={{height:'100%',background:GRAD.primary,animation:'progressBar 1.4s cubic-bezier(.4,0,.2,1) forwards',transformOrigin:'left'}}/>
      </div>
      <div style={{position:'absolute',bottom:70,...T.micro,fontSize:10,color:C.fgMute,letterSpacing:'.8px'}}>{t.tapToContinue}</div>
    </div>
  );
}

/* ── Onboarding (3 steps) ── */
function OnboardingScreen({onDone,t,onLang,lang}){
  const [step,setStep]=useState(0);
  const [country,setCountry]=useState(null);
  const [club,setClub]=useState(null);
  const next=()=>{if(step<2)setStep(step+1);else onDone();};

  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:GRAD.stadium}}>
      <div style={{padding:'56px 16px 0',display:'flex',alignItems:'center',justifyContent:'space-between'}}>
        <div style={{display:'flex',gap:6}}>
          {[0,1,2].map(i=><div key={i} style={{width:24,height:3,borderRadius:99,background:i<=step?GRAD.primary:'rgba(255,255,255,.08)'}}/>)}
        </div>
        <span onClick={onDone} className="press" style={{...T.bodySm,color:C.fgMute,cursor:'pointer'}}>{t.skip}</span>
      </div>
      <div style={{flex:1,padding:'40px 20px 20px',display:'flex',flexDirection:'column',gap:24,overflow:'auto'}}>
        {step===0 && <OnbStepLang t={t} lang={lang} onPick={v=>{onLang(v);}}/>}
        {step===1 && <OnbStepCountry t={t} selected={country} onPick={setCountry}/>}
        {step===2 && <OnbStepClub t={t} selected={club} onPick={setClub}/>}
      </div>
      <div style={{padding:'12px 20px 32px'}}>
        <Btn variant="primary" size="lg" full onClick={next} icon={<Icon name="arrow-right" size={18} color={C.bg}/>}>
          {step<2?t.next:t.done}
        </Btn>
        <div style={{...T.caption,fontSize:10,color:C.fgDim,textAlign:'center',marginTop:12,letterSpacing:'.6px'}}>{t.age17}</div>
      </div>
    </div>
  );
}
function OnbStepLang({t,lang,onPick}){
  const langs=[{k:'fr',label:'Français',flag:'🇫🇷'},{k:'en',label:'English',flag:'🇬🇧'},{k:'ar',label:'العربية',flag:'🇸🇦'}];
  return (
    <div>
      <div style={{...T.display2,color:C.fg,marginBottom:8}}>{t.chooseLang}</div>
      <div style={{...T.body,color:C.fgMute,marginBottom:24}}>{t.onbStep} 1 · 3</div>
      <div style={{display:'flex',flexDirection:'column',gap:10}}>
        {langs.map(l=>{
          const active=lang===l.k;
          return (
            <LGTile key={l.k} level={active?'accent':'tile'} radius={R.lg} padding={16} onClick={()=>onPick(l.k)}>
              <div style={{display:'flex',alignItems:'center',gap:12}}>
                <span style={{fontSize:28}}>{l.flag}</span>
                <span style={{...T.title,color:C.fg,flex:1}}>{l.label}</span>
                {active && <Icon name="check" size={20} color={C.primary}/>}
              </div>
            </LGTile>
          );
        })}
      </div>
    </div>
  );
}
function OnbStepCountry({t,selected,onPick}){
  return (
    <div>
      <div style={{...T.display2,color:C.fg,marginBottom:8}}>{t.chooseCountry}</div>
      <div style={{...T.body,color:C.fgMute,marginBottom:18}}>{t.onbStep} 2 · 3</div>
      <div style={{display:'flex',alignItems:'center',gap:8,padding:'10px 14px',background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,borderRadius:R.md,marginBottom:18}}>
        <Icon name="search" size={16} color={C.fgMute}/>
        <span style={{...T.body,color:C.fgMute,flex:1}}>{t.search}…</span>
      </div>
      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
        {COUNTRIES.map(c=>{
          const active=selected===c.code;
          return (
            <LGTile key={c.code} level={active?'accent':'tile'} radius={R.md} padding={14} onClick={()=>onPick(c.code)}>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <span style={{fontSize:24}}>{c.flag}</span>
                <span style={{...T.bodyMd,color:C.fg,fontSize:13}}>{c.name}</span>
              </div>
            </LGTile>
          );
        })}
      </div>
    </div>
  );
}
function OnbStepClub({t,selected,onPick}){
  return (
    <div>
      <div style={{...T.display2,color:C.fg,marginBottom:8}}>{t.chooseClub}</div>
      <div style={{...T.body,color:C.fgMute,marginBottom:18}}>{t.onbStep} 3 · 3</div>
      <div style={{display:'flex',alignItems:'center',gap:8,padding:'10px 14px',background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,borderRadius:R.md,marginBottom:18}}>
        <Icon name="search" size={16} color={C.fgMute}/>
        <span style={{...T.body,color:C.fgMute,flex:1}}>{t.search}…</span>
      </div>
      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
        {CLUBS.map(c=>{
          const active=selected===c.code;
          return (
            <LGTile key={c.code} level={active?'accent':'tile'} radius={R.md} padding={12} onClick={()=>onPick(c.code)}>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <Crest code={c.code} c={c.c} size={32}/>
                <span style={{...T.bodyMd,color:C.fg,fontSize:13}}>{c.n}</span>
              </div>
            </LGTile>
          );
        })}
      </div>
    </div>
  );
}

/* ── Auth ── */
function AuthScreen({onDone,t}){
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:GRAD.stadium,padding:'80px 24px 32px'}}>
      <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:32}}>
        <Wordmark size={48}/>
        <div style={{textAlign:'center'}}>
          <div style={{...T.display3,color:C.fg,marginBottom:8}}>{t.tagline}</div>
        </div>
      </div>
      <div style={{display:'flex',flexDirection:'column',gap:12,marginBottom:18}}>
        <Btn variant="dark" size="lg" full onClick={onDone} icon={<Icon name="apple" size={20} color="#fff"/>}>{t.contApple}</Btn>
        <Btn variant="light" size="lg" full onClick={onDone} icon={<span style={{display:'inline-flex',width:20,height:20,borderRadius:'50%',background:'#fff',alignItems:'center',justifyContent:'center'}}><span style={{...T.title,fontSize:14,color:'#4285F4'}}>G</span></span>}>{t.contGoogle}</Btn>
        <Btn variant="ghost" size="lg" full onClick={onDone} icon={<Icon name="mail" size={18} color={C.fg2}/>}>{t.contEmail}</Btn>
      </div>
      <div style={{textAlign:'center',...T.caption,fontSize:10,color:C.fgDim}}>{t.whyNoPwd}</div>
    </div>
  );
}

/* ── Home ── */
function HomeScreen({t,coins,streak,onMatch,onTipster,onPredict,onGame,onTipsterBrowse,onSearch,onTipsterOfWeek,onMissions,onNotifs,showBanner,showSponsored,tipsterVerified,timeOfDay}){
  const [scrolled,setScrolled]=useState(false);
  const live=MATCHES.filter(m=>m.status==='live');
  const derby=MATCHES.find(m=>m.derby)||MATCHES.find(m=>m.status==='soon');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <HomeTopBar t={t} coins={coins} streak={streak} onSearch={onSearch} onNotifs={onNotifs} scrolled={scrolled}/>
      <div onScroll={e=>setScrolled(e.target.scrollTop>10)} style={{flex:1,overflowY:'auto',padding:'8px 14px 180px',display:'flex',flexDirection:'column',gap:22}}>

        {/* Country War */}
        <section>
          <SectionHeader title={t.countryWar}/>
          <div style={{display:'flex',gap:8,overflowX:'auto',scrollSnapType:'x mandatory',padding:'2px 0',margin:'0 -2px'}}>
            {COUNTRY_WAR.map((c,i)=>(
              <LGTile key={c.code} level={c.you?'accent':'tile'} radius={R.md} padding={12} style={{minWidth:124,scrollSnapAlign:'start',position:'relative'}}>
                <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:6}}>
                  <span className="force-ltr" style={{...T.monoSm,color:C.fgMute,fontSize:9}}>#{i+1}</span>
                  {c.you && <span style={{...T.caption,fontSize:8,color:C.primary,letterSpacing:'1px'}}>TOI</span>}
                </div>
                <div style={{fontSize:30,marginBottom:2}}>{c.flag}</div>
                <div style={{...T.bodyMd,fontSize:12,color:C.fg,marginBottom:4}}>{c.name}</div>
                <div style={{display:'flex',alignItems:'baseline',gap:6}}>
                  <span className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:14,color:c.you?C.primary:C.fg}}>{(c.pts/1000).toFixed(0)}k</span>
                  <span className="force-ltr" style={{...T.monoSm,fontSize:9,color:c.delta>0?C.profit:C.loss}}>
                    {c.delta>0?'▲':'▼'}{Math.abs(c.delta)}%
                  </span>
                </div>
              </LGTile>
            ))}
          </div>
        </section>

        {/* LIVE NOW */}
        {live.length>0 && (
          <section>
            <SectionHeader title={t.liveNow} action={t.seeAll}/>
            <div style={{display:'flex',gap:10,overflowX:'auto',scrollSnapType:'x mandatory',margin:'0 -2px'}}>
              {live.map(m=>(
                <div key={m.id} style={{minWidth:300,scrollSnapAlign:'start'}}>
                  <MatchCard m={m} onTap={()=>onMatch(m.id)} t={t}/>
                </div>
              ))}
            </div>
          </section>
        )}

        {/* Your Derby */}
        {derby && (
          <section>
            <SectionHeader title={t.yourDerby}/>
            <div style={{position:'relative'}}>
              <MatchCard m={derby} onTap={()=>onMatch(derby.id)} t={t} large/>
              <div style={{marginTop:10,display:'flex',alignItems:'center',gap:10}}>
                <Btn variant="primary" size="md" onClick={()=>onPredict(derby.id)} full icon={<Icon name="lock" size={16} color={C.bg}/>}>{t.lockPick}</Btn>
              </div>
            </div>
          </section>
        )}

        {/* Banner Ad / Sponsored Pick */}
        {showBanner && <SponsoredBanner t={t}/>}
        {showSponsored && <SponsoredPickCard t={t} onTap={()=>onTipster('t1')}/>}

        {/* Tipsters to follow */}
        <section>
          <SectionHeader title={t.tipstersToFollow} action={t.seeAll} onAction={onTipsterBrowse}/>
          <div style={{display:'flex',gap:10,overflowX:'auto',scrollSnapType:'x mandatory',margin:'0 -2px'}}>
            {TIPSTERS.slice(0,4).map(tp=>(
              <LGTile key={tp.id} level="tile" radius={R.md} padding={12} style={{minWidth:170,scrollSnapAlign:'start',cursor:'pointer'}} onClick={()=>onTipster(tp.id)}>
                <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:10}}>
                  <Avatar src={tp.av} size={36} div={tp.div} verified={tp.verified}/>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...T.bodyMd,fontSize:12,color:C.fg,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tp.h}</div>
                    <div style={{...T.caption,fontSize:9,color:C.fgMute}}>{tp.country} {DIV[tp.div].label}</div>
                  </div>
                </div>
                <div style={{display:'flex',gap:8,marginBottom:10}}>
                  <Stat label="WR" value={tp.wr+'%'} color={C.primary}/>
                  <Stat label="ROI" value={tp.roi} color={C.gold}/>
                </div>
                <Btn variant="secondary" size="sm" full>+ {t.follow}</Btn>
              </LGTile>
            ))}
          </div>
        </section>

        {/* Games */}
        <section>
          <SectionHeader title={t.games} action={t.seeAll}/>
          <div style={{display:'flex',gap:10,overflowX:'auto',scrollSnapType:'x mandatory',margin:'0 -2px'}}>
            <GameTile k="wheel" title={t.wheelTitle} sub={t.wheelSub} reward="+200" color={C.gold} onClick={()=>onGame('roulette')}/>
            <GameTile k="penalty" title={t.penaltyTitle} sub={t.penaltySub} reward="×20" color={C.primary} onClick={()=>onGame('penalty')}/>
            <GameTile k="scratch" title={t.scratchTitle} sub={t.scratchSub} reward="1× free" color={C.accent} onClick={()=>onGame('scratch')}/>
          </div>
        </section>

        {/* Tipster of the week */}
        <LGTile level="gold" radius={R.lg} padding={16} onClick={onTipsterOfWeek}>
          <div style={{display:'flex',alignItems:'center',gap:12}}>
            <div style={{width:48,height:48,borderRadius:'50%',background:GRAD.gold,display:'flex',alignItems:'center',justifyContent:'center',boxShadow:'0 8px 20px rgba(212,175,55,.30)'}}>
              <Icon name="trophy" size={24} color="#1F1500"/>
            </div>
            <div style={{flex:1}}>
              <div style={{...T.caption,fontSize:9,color:C.gold,letterSpacing:'1px'}}>{t.tipsterOfWeek}</div>
              <div style={{...T.title,color:C.fg,marginTop:2}}>3 candidats · {t.voteEndsIn}</div>
              <div className="force-ltr" style={{...T.monoSm,color:C.gold,fontSize:11,marginTop:2}}>2d · 14h · 22m</div>
            </div>
            <Icon name="chevron-right" size={18} color={C.gold} className="flip-rtl"/>
          </div>
        </LGTile>

        {/* Friends in action */}
        <section>
          <SectionHeader title={t.friendsActivity}/>
          <LGTile level="tile" radius={R.md} padding={0}>
            {FRIENDS_ACT.map((f,i)=>(
              <div key={f.id} style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none'}}>
                <Avatar src={f.av} size={32}/>
                <div style={{flex:1,minWidth:0}}>
                  <div style={{...T.bodySm,color:C.fg,fontSize:13}}><b style={{color:C.fg}}>{f.n}</b> <span style={{color:C.fg2}}>{f.a}</span></div>
                  <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{f.time}</div>
                </div>
              </div>
            ))}
          </LGTile>
        </section>

        {/* Missions */}
        <section>
          <SectionHeader title={t.missionsDay} action={t.viewAll} onAction={onMissions}/>
          <div style={{display:'flex',flexDirection:'column',gap:8}}>
            {MISSIONS.map(m=>{
              const label=m.k==='predict'?t.missionPredict:m.k==='follow'?t.missionFollow:t.missionChat;
              const pct=Math.min(100,(m.progress/m.total)*100);
              return (
                <LGTile key={m.id} level={m.done?'accent':'tile'} radius={R.md} padding={12}>
                  <div style={{display:'flex',alignItems:'center',gap:10,marginBottom:8}}>
                    <div style={{flex:1,minWidth:0}}>
                      <div style={{...T.bodyMd,color:C.fg,fontSize:13}}>{label}</div>
                      <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{m.progress}/{m.total}</div>
                    </div>
                    <CoinChip value={m.reward} size="sm"/>
                  </div>
                  <div style={{height:4,background:'rgba(255,255,255,.05)',borderRadius:99,overflow:'hidden'}}>
                    <div style={{height:'100%',width:`${pct}%`,background:GRAD.primary,borderRadius:99,transition:'width 600ms'}}/>
                  </div>
                </LGTile>
              );
            })}
          </div>
        </section>

      </div>
    </div>
  );
}

function HomeTopBar({t,coins,streak,onSearch,onNotifs,scrolled}){
  return (
    <div style={{position:'sticky',top:0,zIndex:30,padding:'52px 14px 10px',display:'flex',alignItems:'center',gap:10,
      background:scrolled?'rgba(8,19,26,.72)':'linear-gradient(180deg,rgba(5,14,18,.92) 0%,rgba(5,14,18,.4) 80%,transparent 100%)',
      backdropFilter:scrolled?'blur(40px) saturate(180%)':'blur(16px)',transition:'background 200ms'}}>
      <LogoR size={28}/>
      <div style={{flex:1}}/>
      <StreakChip days={streak} size="sm"/>
      <div onClick={onSearch} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer'}}>
        <Icon name="search" size={16} color={C.fg2}/>
      </div>
      <div onClick={onNotifs} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',position:'relative'}}>
        <Icon name="bell" size={16} color={C.fg2}/>
        <span style={{position:'absolute',top:6,right:7,width:7,height:7,borderRadius:'50%',background:C.live,boxShadow:`0 0 6px ${C.live}`}}/>
      </div>
      <CoinChip value={coins} size="sm"/>
    </div>
  );
}

function Stat({label,value,color}){
  return (
    <div style={{flex:1,padding:'6px 8px',background:'rgba(255,255,255,.03)',borderRadius:R.sm,border:`1px solid ${C.border}`}}>
      <div className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:13,color:color||C.fg}}>{value}</div>
      <div style={{...T.caption,fontSize:8,color:C.fgMute,letterSpacing:'.8px'}}>{label}</div>
    </div>
  );
}

function GameTile({k,title,sub,reward,color,onClick}){
  const ico=k==='wheel'?'sparkle':k==='penalty'?'target':'gamepad';
  return (
    <div onClick={onClick} className="press lg-tile" style={{minWidth:200,scrollSnapAlign:'start',padding:14,borderRadius:R.lg,cursor:'pointer',position:'relative',overflow:'hidden',
      border:`1px solid ${color}33`,boxShadow:`0 0 0 1px ${color}22,inset 0 1px 0 rgba(255,255,255,.10)`}}>
      <Specular radius={R.lg}/>
      <div style={{position:'absolute',right:-12,top:-12,width:80,height:80,borderRadius:'50%',background:`radial-gradient(circle,${color}22 0%,transparent 70%)`}}/>
      <div style={{position:'relative',zIndex:2}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10}}>
          <div style={{width:36,height:36,borderRadius:R.sm,background:`${color}18`,border:`1px solid ${color}44`,display:'flex',alignItems:'center',justifyContent:'center'}}>
            <Icon name={ico} size={20} color={color}/>
          </div>
          <span className="force-ltr" style={{...T.monoSm,fontSize:10,color,padding:'3px 8px',borderRadius:R.pill,background:`${color}14`,border:`1px solid ${color}44`}}>{reward}</span>
        </div>
        <div style={{...T.titleSm,fontSize:14,color:C.fg,marginBottom:2}}>{title}</div>
        <div style={{...T.bodySm,fontSize:11,color:C.fgMute}}>{sub}</div>
      </div>
    </div>
  );
}

window.SplashScreen=SplashScreen;
window.OnboardingScreen=OnboardingScreen;
window.AuthScreen=AuthScreen;
window.HomeScreen=HomeScreen;
window.Stat=Stat;
