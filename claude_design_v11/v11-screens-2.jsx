/* ─── RIVALA v11 — SCREENS 2: Match, Prediction, Tipsters, Verify ─── */

/* ── Match Detail ── */
function MatchScreen({matchId,onBack,onPredict,onChat,t}){
  const m=MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const [tab,setTab]=useState('live');
  const tH=TEAMS[m.h]||{c:'#333'},tA=TEAMS[m.a]||{c:'#333'};
  const tabs=[
    {k:'live',l:t.live},
    {k:'predictions',l:t.predictions},
    {k:'stats',l:t.stats},
    {k:'lineups',l:t.lineups},
    {k:'chat',l:t.chat},
  ];
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      {/* Hero sticky */}
      <div style={{position:'relative',padding:'52px 14px 18px',background:`linear-gradient(180deg,rgba(5,14,18,.30) 0%,rgba(5,14,18,.90) 90%,${C.bg} 100%),url(${m.img}) center/cover`,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backdropFilter:'blur(30px) brightness(.7)',background:'rgba(5,14,18,.40)'}}/>
        <div style={{position:'relative',zIndex:2}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:18}}>
            <div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(0,0,0,.40)',backdropFilter:'blur(20px)',display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',border:`1px solid ${C.border}`}}>
              <Icon name="chevron-left" size={18} color={C.fg}/>
            </div>
            {m.status==='live'?<LiveBadge minute={m.min} t={t}/>:<span style={{...T.monoSm,color:C.accent,padding:'4px 10px',borderRadius:R.pill,background:'rgba(31,213,255,.10)',border:'1px solid rgba(31,213,255,.30)'}}>⏱ {m.kickoff}</span>}
            <div className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(0,0,0,.40)',backdropFilter:'blur(20px)',display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',border:`1px solid ${C.border}`}}>
              <Icon name="share" size={16} color={C.fg}/>
            </div>
          </div>
          <div style={{...T.caption,fontSize:10,color:C.fgMute,textAlign:'center',marginBottom:14}}>{m.league}</div>
          <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:8}}>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
              <Crest code={m.h} c={tH.c} c2={tH.c2} size={56}/>
              <div style={{...T.title,color:C.fg,textAlign:'center'}}>{m.h}</div>
            </div>
            <div className="force-ltr" style={{...T.monoXl,fontSize:64,color:C.fg,animation:m.status==='live'?'scoreGlow 3s ease-in-out infinite':'none'}}>
              {m.score[0]}<span style={{color:C.fgDim,margin:'0 8px'}}>·</span>{m.score[1]}
            </div>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
              <Crest code={m.a} c={tA.c} c2={tA.c2} size={56}/>
              <div style={{...T.title,color:C.fg,textAlign:'center'}}>{m.a}</div>
            </div>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div style={{display:'flex',gap:6,padding:'12px 14px 8px',overflowX:'auto',borderBottom:`1px solid ${C.border}`,background:C.bg}}>
        {tabs.map(tb=>(
          <Chip key={tb.k} active={tab===tb.k} onClick={()=>setTab(tb.k)}>{tb.l}</Chip>
        ))}
      </div>

      {/* Body */}
      <div style={{flex:1,overflowY:'auto',padding:'14px 14px 110px',display:'flex',flexDirection:'column',gap:12}}>
        {tab==='live' && <MatchLive m={m} t={t}/>}
        {tab==='predictions' && <MatchPreds m={m} t={t}/>}
        {tab==='stats' && <MatchStats m={m} t={t}/>}
        {tab==='lineups' && <MatchLineups m={m} t={t}/>}
        {tab==='chat' && <MatchChat m={m} t={t}/>}
      </div>

      {/* Floating CTA */}
      <div style={{position:'absolute',bottom:32,left:14,right:14,zIndex:30}}>
        <Btn variant="primary" size="lg" full onClick={onPredict} icon={<Icon name="target" size={18} color={C.bg} stroke={2.5}/>}>
          {t.lockPick}
        </Btn>
      </div>
    </div>
  );
}

function MatchLive({m,t}){
  const events=[
    {min:68,team:'h',type:'goal',player:'Mbappé',label:t.goal},
    {min:51,team:'a',type:'yc',player:'Bellingham',label:'YC'},
    {min:34,team:'h',type:'goal',player:'Dembélé',label:t.goal},
    {min:22,team:'a',type:'goal',player:'Vinicius',label:t.goal},
  ];
  return (
    <>
      <LGTile level="tile" radius={R.md} padding={12}>
        <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:10,letterSpacing:'.8px'}}>{t.crowdPicks}</div>
        <div style={{display:'flex',gap:6,height:8,borderRadius:99,overflow:'hidden',marginBottom:8}}>
          <div style={{width:`${m.crowd[0]}%`,background:C.primary}}/>
          <div style={{width:`${m.crowd[1]}%`,background:C.fgDim}}/>
          <div style={{width:`${m.crowd[2]}%`,background:C.accent}}/>
        </div>
        <div style={{display:'flex',justifyContent:'space-between',...T.monoSm,fontSize:10}}>
          <span style={{color:C.primary}} className="force-ltr">1 · {m.crowd[0]}%</span>
          <span style={{color:C.fg2}} className="force-ltr">X · {m.crowd[1]}%</span>
          <span style={{color:C.accent}} className="force-ltr">2 · {m.crowd[2]}%</span>
        </div>
      </LGTile>
      <div style={{...T.caption,fontSize:10,color:C.fgMute,marginTop:6,letterSpacing:'.8px'}}>Événements</div>
      <LGTile level="tile" radius={R.md} padding={0}>
        {events.map((e,i)=>(
          <div key={i} style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none'}}>
            <span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:700,color:C.fg,minWidth:36}}>{e.min}'</span>
            <span style={{width:22,height:22,borderRadius:'50%',background:e.type==='goal'?'rgba(20,231,184,.16)':'rgba(245,197,24,.12)',display:'flex',alignItems:'center',justifyContent:'center',fontSize:11,color:e.type==='goal'?C.primary:C.gold}}>{e.type==='goal'?'⚽':'🟨'}</span>
            <span style={{...T.bodyMd,fontSize:13,color:C.fg,flex:1}}>{e.player}</span>
            <span style={{...T.caption,fontSize:9,color:C.fgMute}}>{e.team==='h'?m.h:m.a}</span>
          </div>
        ))}
      </LGTile>
    </>
  );
}

function MatchPreds({m,t}){
  return (
    <>
      <LGTile level="accent" radius={R.md} padding={14}>
        <div style={{...T.caption,fontSize:10,color:C.primary,marginBottom:6,letterSpacing:'.8px'}}>{t.yourPick}</div>
        <div style={{...T.title,color:C.fg}}>1 — {m.h} · 250 <CoinIcon size={14}/></div>
        <div className="force-ltr" style={{...T.monoSm,color:C.primary,fontSize:11,marginTop:4}}>{t.potentialWin}: +462</div>
      </LGTile>
      <LGTile level="tile" radius={R.md} padding={14}>
        <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:10,letterSpacing:'.8px'}}>{t.crowdPicks}</div>
        <div style={{display:'flex',gap:8}}>
          {['1','X','2'].map((k,i)=>(
            <div key={k} style={{flex:1,padding:12,borderRadius:R.sm,background:'rgba(255,255,255,.03)',border:`1px solid ${C.border}`,textAlign:'center'}}>
              <div style={{...T.titleSm,fontSize:12,color:C.fg,marginBottom:4}}>{k}</div>
              <div className="force-ltr" style={{...T.mono,fontSize:18,fontWeight:700,color:i===0?C.primary:i===2?C.accent:C.fg}}>{m.crowd[i]}%</div>
            </div>
          ))}
        </div>
      </LGTile>
    </>
  );
}

function MatchStats({m,t}){
  const stats=[
    {l:'Possession',h:54,a:46},
    {l:'Tirs',h:12,a:8,raw:true},
    {l:'Tirs cadrés',h:6,a:3,raw:true},
    {l:'Corners',h:7,a:4,raw:true},
    {l:'xG',h:m.xG[0],a:m.xG[1],raw:true,dec:1},
  ];
  return (
    <LGTile level="tile" radius={R.md} padding={14}>
      {stats.map((s,i)=>{
        const total=s.raw?s.h+s.a:100;
        const hp=s.raw?(s.h/total)*100:s.h;
        const ap=s.raw?(s.a/total)*100:s.a;
        return (
          <div key={s.l} style={{marginTop:i>0?14:0}}>
            <div style={{display:'flex',justifyContent:'space-between',...T.monoSm,fontSize:11,color:C.fg,marginBottom:6}}>
              <span className="force-ltr">{s.dec?s.h.toFixed(1):s.h}{s.raw?'':'%'}</span>
              <span style={{...T.caption,fontSize:9,color:C.fgMute}}>{s.l}</span>
              <span className="force-ltr">{s.dec?s.a.toFixed(1):s.a}{s.raw?'':'%'}</span>
            </div>
            <div style={{display:'flex',gap:4,height:4,borderRadius:99,overflow:'hidden'}}>
              <div style={{width:`${hp}%`,background:C.primary,borderRadius:99}}/>
              <div style={{width:`${ap}%`,background:C.accent,borderRadius:99,marginLeft:'auto'}}/>
            </div>
          </div>
        );
      })}
    </LGTile>
  );
}

function MatchLineups({m,t}){
  return (
    <LGTile level="tile" radius={R.md} padding={14}>
      <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:10}}>4-3-3 · {m.h}</div>
      {/* simple visual pitch */}
      <div style={{position:'relative',aspectRatio:'3/4',background:'linear-gradient(180deg,#0e2418,#0a1a12)',borderRadius:R.sm,border:`1px solid ${C.border}`,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:'repeating-linear-gradient(0deg,transparent 0,transparent 24px,rgba(255,255,255,.04) 24px,rgba(255,255,255,.04) 25px)'}}/>
        <div style={{position:'absolute',top:'50%',left:'10%',right:'10%',height:1,background:'rgba(255,255,255,.18)'}}/>
        <div style={{position:'absolute',top:'50%',left:'50%',transform:'translate(-50%,-50%)',width:60,height:60,borderRadius:'50%',border:'1px solid rgba(255,255,255,.18)'}}/>
        {[{x:50,y:90},{x:20,y:75},{x:40,y:75},{x:60,y:75},{x:80,y:75},{x:25,y:55},{x:50,y:50},{x:75,y:55},{x:25,y:25},{x:50,y:20},{x:75,y:25}].map((p,i)=>(
          <div key={i} style={{position:'absolute',left:`${p.x}%`,top:`${p.y}%`,transform:'translate(-50%,-50%)',width:22,height:22,borderRadius:'50%',background:TEAMS[m.h].c,border:'2px solid #fff',boxShadow:'0 2px 6px rgba(0,0,0,.4)',display:'flex',alignItems:'center',justifyContent:'center',...T.monoSm,fontSize:9,color:'#fff'}}>{i+1}</div>
        ))}
      </div>
    </LGTile>
  );
}

function MatchChat({m,t}){
  const msgs=[
    {u:'Mehdi',div:'captain',av:'https://i.pravatar.cc/80?u=1',msg:'Quel but ! Mbappé encore 🔥',min:"68'"},
    {u:'Real_Forever',div:'ultra',av:'https://i.pravatar.cc/80?u=2',msg:'Vinicius va répondre, calmez-vous',min:"68'"},
    {u:'TipsterPro',div:'elite',av:'https://i.pravatar.cc/80?u=3',msg:"J'avais lock-in PSG, ça paye",min:"69'"},
  ];
  return (
    <LGTile level="tile" radius={R.md} padding={0}>
      {msgs.map((mm,i)=>(
        <div key={i} style={{padding:'12px 14px',display:'flex',alignItems:'flex-start',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none'}}>
          <Avatar src={mm.av} size={28} div={mm.div}/>
          <div style={{flex:1,minWidth:0}}>
            <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:2}}>
              <span style={{...T.titleSm,fontSize:12,color:C.fg}}>{mm.u}</span>
              <DivBadge div={mm.div} size="sm"/>
              <span className="force-ltr" style={{...T.monoSm,fontSize:9,color:C.fgMute,marginLeft:'auto'}}>{mm.min}</span>
            </div>
            <div style={{...T.bodySm,color:C.fg2}}>{mm.msg}</div>
          </div>
        </div>
      ))}
    </LGTile>
  );
}

/* ── Prediction Sheet ── */
function PredictionScreen({matchId,onBack,onLock,t}){
  const m=MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const [mode,setMode]=useState('1x2');
  const [pick,setPick]=useState('1');
  const [stake,setStake]=useState(250);
  const [booster,setBooster]=useState(0);
  const tH=TEAMS[m.h]||{c:'#333'},tA=TEAMS[m.a]||{c:'#333'};
  const odds=pick==='1'?1.85:pick==='X'?3.40:4.20;
  const boostX=booster===0?1:booster===1?1.5:booster===2?2:3;
  const potential=Math.round(stake*odds*boostX);
  const boostCost=booster*60;
  return (
    <div style={{position:'absolute',inset:0,background:'rgba(0,0,0,.65)',backdropFilter:'blur(20px)',display:'flex',flexDirection:'column',justifyContent:'flex-end'}}>
      <div onClick={onBack} style={{flex:1,cursor:'pointer'}}/>
      <div className="lg-heavy" style={{borderRadius:'28px 28px 0 0',padding:'14px 16px 28px',
        background:'rgba(8,19,26,.92)',backdropFilter:'blur(50px) saturate(200%)',
        border:`1px solid ${C.borderHi}`,maxHeight:'82%',overflowY:'auto',animation:'sheetUp .35s cubic-bezier(.34,1.56,.64,1)'}}>
        <div style={{width:40,height:4,background:C.border,borderRadius:99,margin:'0 auto 14px'}}/>
        <div style={{...T.display3,color:C.fg,marginBottom:4}}>{t.pickTitle}</div>
        <div style={{...T.bodySm,color:C.fgMute,marginBottom:16}}>{m.h} vs {m.a} · {m.league}</div>

        <div style={{display:'flex',gap:6,marginBottom:18,padding:4,background:'rgba(255,255,255,.04)',borderRadius:R.pill,border:`1px solid ${C.border}`}}>
          {[['1x2',t.oneXTwo],['score',t.exactScore],['ou',t.overUnder]].map(([k,l])=>(
            <button key={k} onClick={()=>setMode(k)} style={{flex:1,padding:'8px 0',borderRadius:R.pill,border:'none',background:mode===k?GRAD.primary:'transparent',color:mode===k?C.bg:C.fg2,...T.titleSm,fontSize:12,cursor:'pointer'}}>{l}</button>
          ))}
        </div>

        {mode==='1x2' && (
          <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:18}}>
            {[
              {k:'1',label:m.h,odds:'1.85',pct:m.crowd[0],color:C.primary},
              {k:'X',label:'NUL',odds:'3.40',pct:m.crowd[1],color:C.fg2},
              {k:'2',label:m.a,odds:'4.20',pct:m.crowd[2],color:C.accent},
            ].map(o=>{
              const active=pick===o.k;
              return (
                <div key={o.k} onClick={()=>setPick(o.k)} className="press" style={{padding:'14px 8px',borderRadius:R.md,
                  background:active?`linear-gradient(135deg,${o.color}24,${o.color}10)`:'rgba(255,255,255,.03)',
                  border:`1px solid ${active?o.color+'88':C.border}`,
                  boxShadow:active?`0 0 14px ${o.color}33`:'none',
                  textAlign:'center',cursor:'pointer'}}>
                  <div style={{...T.titleSm,fontSize:11,color:o.color,marginBottom:6}}>{o.label}</div>
                  <div className="force-ltr" style={{...T.mono,fontSize:18,fontWeight:700,color:C.fg,marginBottom:4}}>{o.odds}</div>
                  <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute}}>{o.pct}% · crowd</div>
                </div>
              );
            })}
          </div>
        )}

        <div style={{marginBottom:18}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8}}>
            <span style={{...T.caption,fontSize:10,color:C.fgMute,letterSpacing:'.8px'}}>{t.stake}</span>
            <CoinChip value={stake} size="sm"/>
          </div>
          <div style={{display:'flex',gap:6}}>
            {[50,200,500,1000].map(s=>{
              const active=stake===s;
              return (
                <div key={s} onClick={()=>setStake(s)} className="press" style={{flex:1,padding:'10px 0',borderRadius:R.sm,background:active?'rgba(20,231,184,.14)':'rgba(255,255,255,.04)',border:`1px solid ${active?C.primary+'66':C.border}`,textAlign:'center',cursor:'pointer'}}>
                  <span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:600,color:active?C.primary:C.fg2}}>{s}</span>
                </div>
              );
            })}
          </div>
        </div>

        <div style={{marginBottom:18}}>
          <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:8,letterSpacing:'.8px'}}>{t.booster}</div>
          <div style={{display:'flex',gap:6}}>
            {[{l:'×1',v:0,c:'-'},{l:'×1.5',v:1,c:'+60'},{l:'×2',v:2,c:'+120'},{l:'×3',v:3,c:'+180'}].map(b=>{
              const active=booster===b.v;
              return (
                <div key={b.v} onClick={()=>setBooster(b.v)} className="press" style={{flex:1,padding:'10px 0',borderRadius:R.sm,background:active?'rgba(212,175,55,.14)':'rgba(255,255,255,.04)',border:`1px solid ${active?C.gold+'66':C.border}`,textAlign:'center',cursor:'pointer'}}>
                  <div className="force-ltr" style={{...T.mono,fontSize:12,fontWeight:700,color:active?C.gold:C.fg}}>{b.l}</div>
                  {b.v>0 && <div className="force-ltr" style={{...T.monoSm,fontSize:9,color:C.fgMute,marginTop:2}}>{b.c}</div>}
                </div>
              );
            })}
          </div>
        </div>

        <LGTile level="accent" radius={R.md} padding={12} style={{marginBottom:14}}>
          <div style={{display:'flex',justifyContent:'space-between',alignItems:'center'}}>
            <span style={{...T.caption,fontSize:10,color:C.primary,letterSpacing:'.8px'}}>{t.potentialWin}</span>
            <CoinChip value={potential} size="md"/>
          </div>
        </LGTile>

        <Btn variant="primary" size="lg" full onClick={onLock} icon={<Icon name="lock" size={16} color={C.bg}/>}>
          {t.lockIn} · {stake} <CoinIcon size={14}/>
        </Btn>
      </div>
    </div>
  );
}

/* ── Tipsters Browse ── */
function TipstersScreen({onBack,onTipster,t}){
  const [scrolled,setScrolled]=useState(false);
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar title={t.tipsters} onBack={onBack} scrolled={scrolled} right={<Icon name="filter" size={20} color={C.fg2}/>}/>
      <div style={{padding:'4px 14px 0'}}>
        <div style={{display:'flex',alignItems:'center',gap:8,padding:'10px 14px',background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,borderRadius:R.md,marginBottom:12}}>
          <Icon name="search" size={16} color={C.fgMute}/>
          <span style={{...T.body,color:C.fgMute,flex:1,fontSize:13}}>{t.search}…</span>
        </div>
        <div style={{display:'flex',gap:6,overflowX:'auto',marginBottom:12,paddingBottom:4,margin:'0 -2px'}}>
          {[t.lbWorld,t.lbCountry,t.lbLeague,t.winRate,t.roi,t.followers].map((l,i)=>(
            <Chip key={i} active={i===0}>{l}</Chip>
          ))}
        </div>
      </div>
      <div onScroll={e=>setScrolled(e.target.scrollTop>10)} style={{flex:1,overflowY:'auto',padding:'4px 14px 110px'}}>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
          {TIPSTERS.map(tp=>(
            <LGTile key={tp.id} level="tile" radius={R.md} padding={12} onClick={()=>onTipster(tp.id)}>
              <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:10}}>
                <Avatar src={tp.av} size={42} div={tp.div} verified={tp.verified}/>
                <div style={{flex:1,minWidth:0}}>
                  <div style={{...T.bodyMd,fontSize:12,color:C.fg,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tp.h}</div>
                  <div style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{tp.country} {DIV[tp.div].label}</div>
                </div>
              </div>
              <div style={{display:'flex',gap:6,marginBottom:8}}>
                <Stat label="WR" value={tp.wr+'%'} color={C.primary}/>
                <Stat label="ROI" value={tp.roi} color={C.gold}/>
              </div>
              <Btn variant="secondary" size="sm" full>+ {t.follow}</Btn>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  );
}

/* ── Tipster Profile ── */
function TipsterProfileScreen({tipsterId,onBack,onVerify,t}){
  const tp=TIPSTERS.find(x=>x.id===tipsterId)||TIPSTERS[0];
  const [tier,setTier]=useState('free');
  const [scrolled,setScrolled]=useState(false);
  const isOwn=tipsterId==='t1'||tipsterId==='me';
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar onBack={onBack} title={tp.h} scrolled={scrolled} right={<Icon name="share" size={20} color={C.fg2}/>}/>
      <div onScroll={e=>setScrolled(e.target.scrollTop>40)} style={{flex:1,overflowY:'auto',padding:'4px 14px 110px',display:'flex',flexDirection:'column',gap:14}}>
        {/* Hero card */}
        <LGTile level="heavy" radius={R.lg} padding={0} style={{overflow:'hidden'}}>
          <div style={{height:80,background:`linear-gradient(135deg,${DIV[tp.div].color}33,transparent 60%),url(${IMG.st2}) center/cover`,position:'relative'}}>
            <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(0,0,0,.2),rgba(8,19,26,.85))'}}/>
          </div>
          <div style={{padding:'0 16px 16px',marginTop:-32,position:'relative'}}>
            <div style={{display:'flex',alignItems:'flex-end',gap:12,marginBottom:14}}>
              <Avatar src={tp.av} size={66} div={tp.div} verified={tp.verified}/>
              <div style={{flex:1,minWidth:0,paddingBottom:4}}>
                <div style={{...T.title,color:C.fg}}>{tp.h}</div>
                <div style={{display:'flex',alignItems:'center',gap:6,marginTop:4}}>
                  <span style={{fontSize:14}}>{tp.country}</span>
                  <DivBadge div={tp.div} size="sm"/>
                </div>
              </div>
            </div>

            {/* Verification badges row */}
            <div style={{display:'flex',gap:6,flexWrap:'wrap',marginBottom:14}}>
              <VerifPill ok={tp.verified} icon="badge-check" label={t.vBadge1}/>
              <VerifPill ok={tp.tgVer} icon="send" label={t.vBadge2}/>
              <VerifPill ok={tp.waVer} icon="phone" label={t.vBadge3}/>
            </div>

            {/* KPIs */}
            <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:14}}>
              <KPI label={t.winRate} value={tp.wr+'%'} color={C.primary}/>
              <KPI label={t.roi} value={tp.roi} color={C.gold}/>
              <KPI label={t.trustScore} value={tp.trust} color={tp.trust>80?C.profit:tp.trust>50?C.amber:C.loss}/>
            </div>

            {/* Action buttons */}
            <div style={{display:'flex',gap:8}}>
              <Btn variant={tier==='free'?'primary':'secondary'} size="sm" onClick={()=>setTier('free')}>{t.follow} · {t.free}</Btn>
              <Btn variant={tier==='notify'?'primary':'secondary'} size="sm" onClick={()=>setTier('notify')} icon={<CoinIcon size={12}/>}>100</Btn>
              <Btn variant={tier==='priority'?'gold':'secondary'} size="sm" onClick={()=>setTier('priority')} icon={<Icon name="zap" size={12} color={tier==='priority'?'#1F1500':C.fg2}/>}>300</Btn>
            </div>
            {(tp.tgVer||tp.waVer) && (
              <div style={{display:'flex',gap:8,marginTop:8}}>
                {tp.tgVer && <Btn variant="ghost" size="sm" icon={<Icon name="send" size={14} color={C.accent}/>} style={{flex:1,borderColor:C.accent+'55',color:C.accent}}>{t.telegram}</Btn>}
                {tp.waVer && <Btn variant="ghost" size="sm" icon={<Icon name="phone" size={14} color={C.profit}/>} style={{flex:1,borderColor:C.profit+'55',color:C.profit}}>{t.whatsapp}</Btn>}
              </div>
            )}
          </div>
        </LGTile>

        {/* Verify CTA for own profile */}
        {isOwn && (
          <LGTile level="accent" radius={R.md} padding={14} onClick={onVerify}>
            <div style={{display:'flex',alignItems:'center',gap:12}}>
              <Icon name="badge-check" size={28} color={C.primary}/>
              <div style={{flex:1}}>
                <div style={{...T.titleSm,color:C.fg}}>{t.verifyChannels}</div>
                <div style={{...T.bodySm,color:C.fgMute,marginTop:2}}>{t.verifyIntro}</div>
              </div>
              <Icon name="chevron-right" size={18} color={C.primary} className="flip-rtl"/>
            </div>
          </LGTile>
        )}

        {/* Recent picks */}
        <section>
          <SectionHeader title="Picks récents" action={t.viewAll}/>
          <LGTile level="tile" radius={R.md} padding={0}>
            {[
              {m:'PSG vs Real',pick:'1',stake:250,status:'won',reward:'+462'},
              {m:'Barca vs City',pick:'X',stake:200,status:'pending',reward:'…'},
              {m:'Arsenal vs Juve',pick:'1',stake:500,status:'won',reward:'+925'},
              {m:'Liverpool vs Bayern',pick:'2',stake:300,status:'lost',reward:'-300'},
            ].map((p,i)=>{
              const c=p.status==='won'?C.profit:p.status==='lost'?C.loss:C.amber;
              return (
                <div key={i} style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none'}}>
                  <div style={{width:30,height:30,borderRadius:'50%',background:`${c}18`,display:'flex',alignItems:'center',justifyContent:'center',...T.mono,fontSize:13,fontWeight:700,color:c}}>{p.pick}</div>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...T.bodyMd,fontSize:13,color:C.fg}}>{p.m}</div>
                    <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{p.stake} mise</div>
                  </div>
                  <span className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:13,color:c}}>{p.reward}</span>
                </div>
              );
            })}
          </LGTile>
        </section>
      </div>
    </div>
  );
}

function VerifPill({ok,icon,label}){
  const c=ok?C.primary:C.fgDim;
  return (
    <div style={{display:'inline-flex',alignItems:'center',gap:5,padding:'5px 10px',borderRadius:R.pill,background:ok?'rgba(20,231,184,.10)':'rgba(255,255,255,.03)',border:`1px solid ${c}44`}}>
      <Icon name={icon} size={11} color={c}/>
      <span style={{...T.caption,fontSize:9,color:c}}>{label}</span>
      {ok?<Icon name="check" size={10} color={c}/>:null}
    </div>
  );
}

function KPI({label,value,color}){
  return (
    <div style={{padding:'10px',background:'rgba(255,255,255,.03)',border:`1px solid ${C.border}`,borderRadius:R.sm,textAlign:'center'}}>
      <div className="force-ltr" style={{...T.mono,fontSize:18,fontWeight:700,color:color||C.fg}}>{value}</div>
      <div style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2,letterSpacing:'.8px'}}>{label}</div>
    </div>
  );
}

/* ── Tipster Verify (NEW v11) ── */
function VerifyScreen({onBack,t,onVerified}){
  const [step,setStep]=useState(0);
  const [profileDone,setProfileDone]=useState(true);
  const [tgDone,setTgDone]=useState(false);
  const [waDone,setWaDone]=useState(false);
  const [tgHandle,setTgHandle]=useState('@anouar_pro');
  const [waNumber,setWaNumber]=useState('+212 6 12 34 56 78');
  const [waOtp,setWaOtp]=useState('');
  const [tgCode]=useState('4A-9K-7P');

  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar title={t.verifyChannels} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 32px',display:'flex',flexDirection:'column',gap:14}}>
        {step===0 && (
          <>
            <div style={{...T.bodySm,color:C.fgMute,padding:'4px 2px'}}>{t.verifyIntro}</div>
            <VerifyCard step={1} title={t.vStep1} ok={profileDone} active={!profileDone}/>
            <VerifyCard step={2} title={t.vStep2} ok={tgDone} active={profileDone&&!tgDone} onClick={()=>profileDone&&setStep(1)}/>
            <VerifyCard step={3} title={t.vStep3} ok={waDone} active={tgDone&&!waDone} onClick={()=>tgDone&&setStep(2)}/>
            {profileDone&&tgDone&&waDone && (
              <LGTile level="gold" radius={R.md} padding={16}>
                <div style={{display:'flex',alignItems:'center',gap:10}}>
                  <Icon name="badge-check" size={28} color={C.gold}/>
                  <div style={{flex:1}}>
                    <div style={{...T.titleSm,color:C.gold}}>Trust score · 100/100</div>
                    <div style={{...T.bodySm,color:C.fg2,marginTop:2}}>Tu es maintenant un tipster premium vérifié.</div>
                  </div>
                </div>
              </LGTile>
            )}
            <div style={{...T.caption,fontSize:9,color:C.fgDim,padding:'8px 4px',lineHeight:1.5}}>
              <Icon name="info" size={11} color={C.fgDim} style={{display:'inline-block',verticalAlign:'middle',marginRight:4}}/>
              La vérification de tes canaux Telegram et WhatsApp lie ton identité publique à un identifier durable. En cas de scam, les rivaux peuvent te signaler avec preuve.
            </div>
          </>
        )}
        {step===1 && (
          <>
            <div style={{...T.display3,color:C.fg,marginTop:4}}>Telegram</div>
            <div style={{...T.bodySm,color:C.fgMute,marginBottom:6}}>{t.vEnterTg}</div>
            <input value={tgHandle} onChange={e=>setTgHandle(e.target.value)} style={{padding:'14px 16px',borderRadius:R.md,background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,color:C.fg,...T.body,fontSize:15,outline:'none'}}/>
            <LGTile level="tile" radius={R.md} padding={14}>
              <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:8}}>{t.vSendCode}</div>
              <div style={{display:'flex',alignItems:'center',gap:10,padding:'10px 14px',background:'rgba(20,231,184,.08)',border:`1px solid ${C.primary}44`,borderRadius:R.sm}}>
                <span className="force-ltr" style={{...T.mono,fontSize:18,fontWeight:700,color:C.primary,letterSpacing:'.2em'}}>{tgCode}</span>
                <span style={{flex:1}}/>
                <Icon name="copy" size={16} color={C.primary}/>
              </div>
              <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:8}}>Valide 10:00 min</div>
            </LGTile>
            <Btn variant="primary" size="lg" full onClick={()=>{setTgDone(true);setStep(0);}} icon={<Icon name="check" size={16} color={C.bg}/>}>{t.confirm}</Btn>
            <Btn variant="ghost" size="md" full onClick={()=>setStep(0)}>{t.cancel}</Btn>
          </>
        )}
        {step===2 && (
          <>
            <div style={{...T.display3,color:C.fg,marginTop:4}}>WhatsApp</div>
            <div style={{...T.bodySm,color:C.fgMute,marginBottom:6}}>{t.vEnterWa}</div>
            <input value={waNumber} onChange={e=>setWaNumber(e.target.value)} style={{padding:'14px 16px',borderRadius:R.md,background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,color:C.fg,...T.body,fontSize:15,outline:'none'}}/>
            <div style={{...T.bodySm,color:C.fgMute,marginTop:4}}>{t.vEnterOtp}</div>
            <input value={waOtp} onChange={e=>setWaOtp(e.target.value)} placeholder="• • • • • •" style={{padding:'14px 16px',borderRadius:R.md,background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,color:C.fg,...T.mono,fontSize:22,letterSpacing:'.5em',outline:'none',textAlign:'center'}}/>
            <Btn variant="primary" size="lg" full onClick={()=>{setWaDone(true);setStep(0);if(onVerified)onVerified();}} icon={<Icon name="check" size={16} color={C.bg}/>}>{t.confirm}</Btn>
            <Btn variant="ghost" size="md" full onClick={()=>setStep(0)}>{t.cancel}</Btn>
          </>
        )}
      </div>
    </div>
  );
}

function VerifyCard({step,title,ok,active,onClick}){
  return (
    <LGTile level={ok?'accent':'tile'} radius={R.md} padding={14} onClick={active?onClick:undefined}>
      <div style={{display:'flex',alignItems:'center',gap:12}}>
        <div style={{width:36,height:36,borderRadius:'50%',background:ok?'rgba(20,231,184,.16)':'rgba(255,255,255,.04)',border:`1px solid ${ok?C.primary+'66':C.border}`,display:'flex',alignItems:'center',justifyContent:'center'}}>
          {ok?<Icon name="check" size={16} color={C.primary}/>:<span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:700,color:active?C.fg:C.fgDim}}>{step}</span>}
        </div>
        <div style={{flex:1}}>
          <div style={{...T.titleSm,color:ok?C.primary:active?C.fg:C.fgDim}}>{title}</div>
        </div>
        {active && <Icon name="chevron-right" size={18} color={C.primary} className="flip-rtl"/>}
      </div>
    </LGTile>
  );
}

window.MatchScreen=MatchScreen;
window.PredictionScreen=PredictionScreen;
window.TipstersScreen=TipstersScreen;
window.TipsterProfileScreen=TipsterProfileScreen;
window.VerifyScreen=VerifyScreen;
