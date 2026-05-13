/* ─── v4 AURORA — PATTERNS ──────────────────────────────────── */

/* Live Hero Card — stadium bg + score + crowd-pick bar */
function LiveHeroCard({match,onTap,t}){
  const stadium='https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=900&q=70&auto=format';
  const totalLock = match.locking||1500;
  const homePct=58, awayPct=42;
  return (<div onClick={onTap} style={{position:'relative',borderRadius:R.lg,overflow:'hidden',cursor:'pointer',
    boxShadow:'0 16px 48px rgba(0,0,0,.5),0 0 0 1px rgba(20,231,184,.18),0 0 32px rgba(20,231,184,.18)'}}>
    <div style={{position:'absolute',inset:0,backgroundImage:`url(${stadium})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.42}}/>
    <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(5,14,18,.3) 0%,rgba(5,14,18,.85) 100%)'}}/>
    <Specular radius={R.lg}/>
    <div style={{position:'relative',padding:'18px 18px 16px',zIndex:2}}>
      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10}}>
        <div style={{display:'flex',alignItems:'center',gap:8}}>
          <LiveDot/>
          <span style={{...TY.monoSm,color:T.loss,textTransform:'uppercase'}}>LIVE · {match.minute}'</span>
        </div>
        <div style={{...TY.caption,color:T.fg2}}>{match.league}</div>
      </div>
      <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:12,margin:'8px 0'}}>
        <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
          <Crest name={match.home} color={match.homeColor} size={52}/>
          <div style={{...TY.caption,color:T.fg,fontWeight:600,textAlign:'center'}}>{match.home}</div>
        </div>
        <div style={{textAlign:'center'}}>
          <div className="reduce-static" style={{...TY.monoHero,color:T.fg,animation:'scoreGlow 3s ease-in-out infinite'}}>
            {match.score[0]}<span style={{color:T.muted,margin:'0 8px'}}>·</span>{match.score[1]}
          </div>
        </div>
        <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:8}}>
          <Crest name={match.away} color={match.awayColor} size={52}/>
          <div style={{...TY.caption,color:T.fg,fontWeight:600,textAlign:'center'}}>{match.away}</div>
        </div>
      </div>
      {/* Crowd pick bar */}
      <div style={{marginTop:14,padding:'10px 12px',borderRadius:12,background:'rgba(0,0,0,.3)',border:'1px solid rgba(255,255,255,.06)'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:6}}>
          <span style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>{totalLock.toLocaleString()} locking</span>
          <span style={{...TY.monoSm,color:T.primary}}>{homePct}% · {awayPct}%</span>
        </div>
        <div style={{height:6,borderRadius:99,overflow:'hidden',display:'flex',background:'rgba(255,255,255,.05)'}}>
          <div style={{width:`${homePct}%`,background:`linear-gradient(90deg,${match.homeColor},${match.homeColor}AA)`}}/>
          <div style={{width:`${awayPct}%`,background:`linear-gradient(90deg,${match.awayColor}AA,${match.awayColor})`}}/>
        </div>
      </div>
    </div>
  </div>);
}

/* Match Row Card */
function MatchRowCard({match,onPredict}){
  const live = match.status==='live';
  return (<LGTile padding={14} style={{display:'flex',alignItems:'center',gap:12}}>
    <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:2,minWidth:48}}>
      {live ? <><LiveDot/><span style={{...TY.monoSm,color:T.loss}}>{match.minute}'</span></> :
        <span style={{...TY.monoMd,color:T.fg2}}>{match.kickoff}</span>}
    </div>
    <div style={{flex:1,minWidth:0}}>
      <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:4}}>
        <Crest name={match.home} color={match.homeColor} size={20}/>
        <span style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{match.home}</span>
        {live && <span style={{...TY.monoMd,color:T.primary,marginLeft:'auto'}}>{match.score[0]}</span>}
      </div>
      <div style={{display:'flex',alignItems:'center',gap:6}}>
        <Crest name={match.away} color={match.awayColor} size={20}/>
        <span style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{match.away}</span>
        {live && <span style={{...TY.monoMd,color:T.primary,marginLeft:'auto'}}>{match.score[1]}</span>}
      </div>
      <div style={{...TY.caption,color:T.muted,marginTop:6,fontFamily:"'JetBrains Mono'"}}>{match.locking.toLocaleString()} locking</div>
    </div>
    <LGButton variant="secondary" onClick={onPredict} style={{minHeight:36,padding:'0 14px',fontSize:12}}>Predict</LGButton>
  </LGTile>);
}

/* Tipster Card */
function TipsterCard({tipster,onTap,style='grid'}){
  const c = T.div[tipster.division];
  if(style==='horizontal'){
    return (<LGTile padding={14} onClick={onTap} style={{display:'flex',alignItems:'center',gap:12,cursor:'pointer'}}>
      <RivalaAvatar src={tipster.avatar} division={tipster.division} size={48}/>
      <div style={{flex:1,minWidth:0}}>
        <div style={{display:'flex',alignItems:'center',gap:6}}>
          <span style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tipster.handle}</span>
          {tipster.verified && <svg width="14" height="14" viewBox="0 0 16 16"><circle cx="8" cy="8" r="7" fill={T.gold}/><path d="M5 8 L7 10 L11 6" stroke="#000" strokeWidth="1.5" fill="none"/></svg>}
        </div>
        <div style={{...TY.monoSm,color:c,textTransform:'uppercase',marginTop:2}}>{tipster.division} · {tipster.winRate}% WIN</div>
      </div>
      <StreakFlame days={tipster.streak} animated={false}/>
    </LGTile>);
  }
  return (<LGTile padding={14} onClick={onTap} style={{cursor:'pointer',display:'flex',flexDirection:'column',gap:10}}>
    <div style={{display:'flex',alignItems:'flex-start',gap:10}}>
      <RivalaAvatar src={tipster.avatar} division={tipster.division} size={44}/>
      <div style={{flex:1,minWidth:0}}>
        <div style={{display:'flex',alignItems:'center',gap:4}}>
          <span style={{...TY.body,color:T.fg,fontWeight:700,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tipster.handle}</span>
          {tipster.verified && <svg width="12" height="12" viewBox="0 0 16 16"><circle cx="8" cy="8" r="7" fill={T.gold}/><path d="M5 8 L7 10 L11 6" stroke="#000" strokeWidth="1.5" fill="none"/></svg>}
        </div>
        <div style={{...TY.caption,color:c,textTransform:'uppercase',fontWeight:600,letterSpacing:.5}}>{tipster.division}</div>
      </div>
    </div>
    <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:8}}>
      <div>
        <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>WIN</div>
        <div style={{...TY.monoMd,color:T.primary,fontSize:18,marginTop:2}}>{tipster.winRate}%</div>
      </div>
      <div>
        <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>STREAK</div>
        <div style={{...TY.monoMd,color:T.warn,fontSize:18,marginTop:2}}>{tipster.streak}W</div>
      </div>
    </div>
    <LGButton variant="secondary" full style={{minHeight:36,fontSize:12}}>Suivre</LGButton>
  </LGTile>);
}

/* KPI Tile (bento) */
function KpiTile({label,value,delta,deltaColor,suffix,big}){
  return (<LGTile padding={big?16:14} style={{display:'flex',flexDirection:'column',gap:6,minHeight:big?96:80}}>
    <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>{label}</div>
    <div style={{display:'flex',alignItems:'baseline',gap:4}}>
      <div style={{...TY.monoLg,fontSize:big?28:22,color:T.fg}}>{value}{suffix && <span style={{fontSize:14,color:T.muted}}>{suffix}</span>}</div>
    </div>
    {delta && <div style={{...TY.caption,color:deltaColor||T.profit,fontFamily:"'JetBrains Mono'"}}>{delta}</div>}
  </LGTile>);
}

/* AI Insight Card */
function AIInsightCard({homeName='ATLAS',awayName='DYNAMO',homePct=82,awayPct=12}){
  return (<div style={{position:'relative',borderRadius:R.lg,padding:2,
    background:`linear-gradient(135deg,${T.primary} 0%,${T.accent} 50%,${T.purple} 100%)`}}>
    <LGTile padding={16} style={{borderRadius:R.lg-2,background:'rgba(11,26,34,.85)',border:'none'}}>
      <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:10}}>
        <div style={{width:24,height:24,borderRadius:6,background:`linear-gradient(135deg,${T.primary},${T.accent})`,display:'flex',alignItems:'center',justifyContent:'center'}}>
          <svg width="14" height="14" viewBox="0 0 16 16" fill="#001813"><path d="M8 1 L10 6 L15 7 L11 11 L12 16 L8 13 L4 16 L5 11 L1 7 L6 6 Z"/></svg>
        </div>
        <span style={{...TY.h2,fontSize:14,color:T.primary,letterSpacing:.5,textTransform:'uppercase'}}>RIVALA AI Analyst</span>
      </div>
      <div style={{...TY.body,color:T.fg2,marginBottom:12}}>
        {homeName} domine la possession en troisième tiers. Forte probabilité d'un 3e but. Défense {awayName} vulnérable sur contre.
      </div>
      <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:6}}>
        <span style={{...TY.caption,color:T.fg,fontWeight:600}}>{homeName}</span>
        <div style={{flex:1,height:8,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden',display:'flex'}}>
          <div className="reduce-static" style={{width:`${homePct}%`,background:`linear-gradient(90deg,${T.primary},${T.primaryHi})`,boxShadow:`0 0 12px ${T.primary}`,animation:'barFill 800ms ease-out'}}/>
        </div>
        <span style={{...TY.monoMd,color:T.primary,minWidth:36,textAlign:'right'}}>{homePct}%</span>
      </div>
      <div style={{display:'flex',alignItems:'center',gap:8}}>
        <span style={{...TY.caption,color:T.fg,fontWeight:600}}>{awayName}</span>
        <div style={{flex:1,height:8,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden'}}>
          <div className="reduce-static" style={{width:`${awayPct}%`,background:`linear-gradient(90deg,${T.muted},${T.fg2})`,animation:'barFill 800ms ease-out'}}/>
        </div>
        <span style={{...TY.monoMd,color:T.fg2,minWidth:36,textAlign:'right'}}>{awayPct}%</span>
      </div>
    </LGTile>
  </div>);
}

/* EmptyState */
function EmptyState({icon='📭',title,subtitle,cta,onCta}){
  return (<div style={{display:'flex',flexDirection:'column',alignItems:'center',padding:'48px 24px',textAlign:'center',gap:12}}>
    <div style={{width:88,height:88,borderRadius:'50%',background:'rgba(255,255,255,.04)',display:'flex',alignItems:'center',justifyContent:'center',
      border:'1px solid rgba(255,255,255,.06)',marginBottom:8}}>
      <RivalaLogo size="md" mode="mark" glow={false}/>
    </div>
    <div style={{...TY.h1,fontSize:20,color:T.fg}}>{title}</div>
    <div style={{...TY.body,color:T.muted,maxWidth:280}}>{subtitle}</div>
    {cta && <LGButton variant="secondary" onClick={onCta} style={{marginTop:8}}>{cta}</LGButton>}
  </div>);
}

window.LiveHeroCard=LiveHeroCard;window.MatchRowCard=MatchRowCard;window.TipsterCard=TipsterCard;
window.KpiTile=KpiTile;window.AIInsightCard=AIInsightCard;window.EmptyState=EmptyState;
