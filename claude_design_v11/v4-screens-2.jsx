/* ─── v4 AURORA — SCREENS 2: Predict, Tipsters, Tipster Profile, Chat ───── */

function PredictionSheet({open,matchId,onClose,onConfirm,t}){
  const m = MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const [tab,setTab]=useState('1X2');
  const [outcome,setOutcome]=useState('home');
  const [stake,setStake]=useState(100);
  const [boosters,setBoosters]=useState({fire:false,shield:false,flash:false});
  const odds={home:2.10,draw:3.40,away:2.80};
  const mult = (boosters.fire?2:1)*(boosters.shield?1.2:1)*(boosters.flash?1.5:1);
  const potential = Math.round(stake*odds[outcome]*mult);
  const tabs=['1X2','Score','Handicap','Corners'];
  const stakes=[10,50,100,200,500];
  return (<LGSheet open={open} onClose={onClose}>
    <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:16}}>
      <h2 style={{...TY.h1,fontSize:20,color:T.fg}}>Mon Pick · {m.home} vs {m.away}</h2>
      <button onClick={onClose} aria-label="Close" style={{width:32,height:32,borderRadius:99,border:'none',background:'rgba(255,255,255,.06)',color:T.fg,cursor:'pointer',fontSize:18}}>✕</button>
    </div>
    {/* Segmented */}
    <div style={{display:'flex',gap:6,marginBottom:18,overflowX:'auto'}}>
      {tabs.map(x=>(<button key={x} onClick={()=>setTab(x)} className={tab===x?'lg-accent':'lg-subtle'} style={{padding:'8px 14px',borderRadius:99,border:'none',cursor:'pointer',...TY.body,fontWeight:600,color:tab===x?T.primary:T.fg2,whiteSpace:'nowrap'}}>{x}</button>))}
    </div>
    {/* Outcomes */}
    <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:18}}>
      {[{k:'home',l:m.home,o:odds.home,c:m.homeColor},{k:'draw',l:'Match nul',o:odds.draw,c:T.muted},{k:'away',l:m.away,o:odds.away,c:m.awayColor}].map(o=>{
        const sel=outcome===o.k;
        return (<button key={o.k} onClick={()=>{setOutcome(o.k);if(navigator.vibrate)navigator.vibrate(8);}}
          className={sel?'lg-accent':'lg-tile'}
          style={{borderRadius:R.md,padding:'14px 8px',border:'none',cursor:'pointer',display:'flex',flexDirection:'column',alignItems:'center',gap:8,
            transform:sel?'scale(1.02)':'scale(1)',transition:`all 200ms ${M.ease}`}}>
          {o.k==='draw'?<div style={{width:32,height:32,borderRadius:8,background:'rgba(255,255,255,.06)',display:'flex',alignItems:'center',justifyContent:'center',color:T.fg,fontWeight:700}}>X</div>:<Crest name={o.l} color={o.c} size={32}/>}
          <span style={{...TY.caption,color:T.fg,fontWeight:600,textAlign:'center'}}>{o.l}</span>
          <span style={{...TY.monoMd,fontSize:16,color:sel?T.primary:T.fg}}>×{o.o.toFixed(2)}</span>
        </button>);
      })}
    </div>
    {/* Stake */}
    <div style={{marginBottom:16}}>
      <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8}}>
        <span style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>{t.stake}</span>
        <span style={{...TY.monoLg,color:T.fg,fontSize:20}}>{stake} <span style={{color:T.gold,fontSize:14}}>R</span></span>
      </div>
      <input type="range" min="10" max="1000" step="10" value={stake} onChange={e=>setStake(+e.target.value)} style={{width:'100%'}}/>
      <div style={{display:'flex',gap:6,marginTop:8}}>
        {stakes.map(s=>(<button key={s} onClick={()=>setStake(s)} className="lg-subtle" style={{flex:1,minHeight:32,borderRadius:8,border:'none',cursor:'pointer',color:stake===s?T.primary:T.fg2,...TY.monoMd,fontSize:11,background:stake===s?'rgba(20,231,184,.15)':undefined}}>{s}</button>))}
        <button onClick={()=>setStake(1000)} className="lg-subtle" style={{flex:1,minHeight:32,borderRadius:8,border:'none',cursor:'pointer',color:T.warn,...TY.monoMd,fontSize:11}}>MAX</button>
      </div>
    </div>
    {/* Boosters */}
    <div style={{marginBottom:16}}>
      <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:8}}>{t.boosters}</div>
      <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8}}>
        {[{k:'fire',i:'🔥',l:'×2 Boost',c:T.loss},{k:'shield',i:'🛡️',l:'Defense',c:T.accent},{k:'flash',i:'⚡',l:'Flash ×1.5',c:T.purple}].map(b=>{
          const on=boosters[b.k];
          return (<button key={b.k} onClick={()=>setBoosters(p=>({...p,[b.k]:!p[b.k]}))} 
            className={on?'lg-accent':'lg-subtle'} style={{padding:10,borderRadius:12,border:'none',cursor:'pointer',display:'flex',flexDirection:'column',gap:4,
              boxShadow:on?`0 0 24px ${b.c}55,inset 0 1px 0 ${b.c}55`:undefined}}>
            <span style={{fontSize:20}}>{b.i}</span>
            <span style={{...TY.caption,color:on?b.c:T.fg2,fontWeight:600,fontSize:10}}>{b.l}</span>
          </button>);
        })}
      </div>
    </div>
    {/* Potential */}
    <LGTile padding={14} style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14,marginTop:'auto'}}>
      <span style={{...TY.body,color:T.muted}}>{t.potential}</span>
      <span style={{...TY.monoLg,color:T.profit,fontSize:22}}>+{potential} R</span>
    </LGTile>
    <LGButton variant="primary" full onClick={onConfirm} style={{minHeight:54,fontSize:15}}>{t.confirmPick} →</LGButton>
  </LGSheet>);
}

function TipstersScreen({onTipster,t}){
  const [scrolled,setScrolled]=useState(false);
  const [filter,setFilter]=useState('all');
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div onScroll={(e)=>setScrolled(e.target.scrollTop>40)} style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:90,position:'relative'}}>
      <Spotlight intensity={.16}/>
      <TopBar title={t.tipsters} subtitle={`${TIPSTERS.length*120} actifs`}
        trailing={<button className="lg-subtle" style={{width:36,height:36,borderRadius:12,border:'1px solid rgba(255,255,255,.1)',background:'transparent',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2"><circle cx="11" cy="11" r="7"/><path d="M21 21 L16 16"/></svg></button>}/>
      <div style={{padding:'0 16px',position:'relative',zIndex:2}}>
        {/* Filter chips */}
        <div style={{display:'flex',gap:6,overflowX:'auto',padding:'4px 0 12px',margin:'0 -16px 0',paddingLeft:16,paddingRight:16}}>
          {['all','elite','captain','ultra','legend'].map(f=>(<button key={f} onClick={()=>setFilter(f)} className={filter===f?'lg-accent':'lg-subtle'} style={{padding:'8px 14px',borderRadius:99,border:'none',cursor:'pointer',...TY.caption,fontWeight:600,color:filter===f?T.primary:T.fg2,whiteSpace:'nowrap',textTransform:'uppercase'}}>{f}</button>))}
        </div>
        {/* Hot this week — horizontal */}
        <div style={{...TY.h2,color:T.fg,marginTop:6,marginBottom:10,display:'flex',alignItems:'center',gap:6}}>🔥 Hot this week</div>
        <div style={{display:'flex',gap:10,overflowX:'auto',margin:'0 -16px',paddingLeft:16,paddingRight:16,paddingBottom:10}}>
          {TIPSTERS.slice(0,5).map(tp=>(<div key={tp.id} style={{flex:'0 0 220px'}}><TipsterCard tipster={tp} onTap={()=>onTipster(tp.id)} style="grid"/></div>))}
        </div>
        {/* All */}
        <div style={{...TY.h2,color:T.fg,marginTop:14,marginBottom:10}}>Tous les tipsters</div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:10}}>
          {TIPSTERS.map(tp=>(<TipsterCard key={tp.id} tipster={tp} onTap={()=>onTipster(tp.id)}/>))}
        </div>
      </div>
    </div>
    <TabBar active="tipsters" onChange={()=>{}} scrolled={scrolled} t={t}/>
  </div>);
}

function TipsterProfileScreen({tipsterId,onBack,t}){
  const tp = TIPSTERS.find(x=>x.id===tipsterId)||TIPSTERS[0];
  const [tab,setTab]=useState('picks');
  const [following,setFollowing]=useState(false);
  const c = T.div[tp.division];
  const stadium='https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=900&q=70&auto=format';
  const recent=[
    {match:'Man City vs Arsenal',pick:'Man City Win',odds:1.95,delta:150,won:true},
    {match:'Barcelona vs Real Madrid',pick:'Draw',odds:3.20,delta:-100,won:false},
    {match:'PSG vs Marseille',pick:'PSG Over 2.5',odds:1.75,delta:120,won:true},
    {match:'Liverpool vs Chelsea',pick:'BTTS',odds:1.65,delta:80,won:true},
  ];
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div style={{flex:1,overflowY:'auto',paddingBottom:90,position:'relative'}}>
      <div style={{position:'relative',height:240,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:`url(${stadium})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.5}}/>
        <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(5,14,18,.3),rgba(5,14,18,.95))'}}/>
        <Spotlight intensity={.3}/>
        <TopBar leading={<button onClick={onBack} className="lg-subtle" style={{width:36,height:36,borderRadius:12,border:'1px solid rgba(255,255,255,.12)',background:'transparent',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2" className="flip-rtl"><path d="M15 6 L9 12 L15 18"/></svg></button>}/>
        <div style={{position:'absolute',bottom:16,left:0,right:0,display:'flex',flexDirection:'column',alignItems:'center',gap:8,zIndex:5}}>
          <RivalaAvatar src={tp.avatar} division={tp.division} size={92} status="online"/>
          <div style={{display:'flex',alignItems:'center',gap:6}}>
            <span style={{...TY.h1,color:T.fg}}>{tp.handle}</span>
            {tp.verified && <svg width="18" height="18" viewBox="0 0 16 16"><circle cx="8" cy="8" r="7" fill={T.gold}/><path d="M5 8 L7 10 L11 6" stroke="#000" strokeWidth="1.5" fill="none"/></svg>}
          </div>
          <div style={{...TY.monoSm,color:c,textTransform:'uppercase',letterSpacing:1.5}}>{tp.division} · TOP {tp.topPct}%</div>
        </div>
      </div>
      <div style={{padding:'12px 16px 0',position:'relative',zIndex:2}}>
        <LGButton variant={following?'secondary':'primary'} full onClick={()=>{setFollowing(f=>!f);if(navigator.vibrate)navigator.vibrate(12);}} style={{marginBottom:14}}>{following?t.following:t.followBtn} {!following && '+'}</LGButton>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr 1fr',gap:8,marginBottom:18}}>
          <KpiTile label="PICKS" value={tp.picks.toLocaleString()}/>
          <KpiTile label="WINS" value={tp.wins.toLocaleString()}/>
          <KpiTile label="STREAK" value={`${tp.streak}W`}/>
          <KpiTile label="RANK" value={`#${tp.topPct}`} suffix="%"/>
        </div>
        {/* Tabs */}
        <div style={{display:'flex',gap:6,marginBottom:14,borderBottom:`1px solid ${T.border}`}}>
          {['picks','stats','about'].map(x=>(<button key={x} onClick={()=>setTab(x)} style={{padding:'10px 14px',background:'none',border:'none',borderBottom:tab===x?`2px solid ${T.primary}`:'2px solid transparent',cursor:'pointer',...TY.body,fontWeight:600,color:tab===x?T.primary:T.muted,textTransform:'capitalize'}}>{x}</button>))}
        </div>
        {/* Badges showcase */}
        <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:8}}>BADGES</div>
        <div style={{display:'flex',gap:8,overflowX:'auto',margin:'0 -16px 16px',paddingLeft:16,paddingRight:16}}>
          {[{i:'🏆',l:'Div 1 Champ',c:T.gold},{i:'🎯',l:'Sharpshooter',c:T.warn},{i:'🚀',l:'Early',c:T.accent},{i:'⚡',l:'1000 Wins',c:T.purple},{i:'🔥',l:'Hot Streak',c:T.loss}].map((b,i)=>(
            <LGTile key={i} padding={10} style={{flex:'0 0 90px',display:'flex',flexDirection:'column',alignItems:'center',gap:6,borderRadius:12,boxShadow:`0 0 16px ${b.c}33`}}>
              <div style={{fontSize:24}}>{b.i}</div>
              <span style={{...TY.caption,color:b.c,textAlign:'center',fontWeight:600,fontSize:10}}>{b.l}</span>
            </LGTile>
          ))}
        </div>
        {/* Recent picks */}
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8}}>
          <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase'}}>RECENT PICKS</div>
          <div style={{display:'flex',gap:6}}>
            <span style={{...TY.caption,color:T.profit}}>● Win</span>
            <span style={{...TY.caption,color:T.loss}}>● Loss</span>
          </div>
        </div>
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {recent.map((r,i)=>(
            <LGTile key={i} padding={12} style={{display:'flex',alignItems:'center',gap:10}}>
              <div style={{width:8,height:36,borderRadius:99,background:r.won?T.profit:T.loss,boxShadow:`0 0 8px ${r.won?T.profit:T.loss}`}}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{r.match}</div>
                <div style={{...TY.caption,color:T.muted}}>{r.pick}</div>
              </div>
              <div style={{textAlign:'right'}}>
                <div style={{...TY.monoMd,color:T.fg2}}>{r.odds.toFixed(2)}</div>
                <div style={{...TY.monoMd,color:r.won?T.profit:T.loss}}>{r.delta>0?'+':''}{r.delta} R</div>
              </div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  </div>);
}

function ChatScreen({onBack,t}){
  const [msg,setMsg]=useState('');
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    {/* Sticky compact match header */}
    <div className="lg-heavy" style={{padding:'48px 16px 12px',borderRadius:0,position:'relative',zIndex:5}}>
      <div style={{display:'flex',alignItems:'center',gap:10}}>
        <button onClick={onBack} style={{background:'none',border:'none',cursor:'pointer',padding:4}}><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2" className="flip-rtl"><path d="M15 6 L9 12 L15 18"/></svg></button>
        <Crest name="ATLAS" color={T.crimson} size={28}/>
        <span style={{...TY.monoLg,color:T.fg,fontSize:20}}>2</span>
        <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',gap:2}}>
          <div style={{display:'flex',alignItems:'center',gap:6}}><LiveDot size={6}/><span style={{...TY.monoSm,color:T.loss}}>LIVE</span></div>
          <span style={{...TY.monoMd,color:T.fg2,fontSize:12}}>67:45</span>
        </div>
        <span style={{...TY.monoLg,color:T.fg,fontSize:20}}>1</span>
        <Crest name="DYNAMO" color={T.accent} size={28}/>
      </div>
    </div>
    {/* Messages */}
    <div style={{flex:1,overflowY:'auto',padding:'16px 14px',display:'flex',flexDirection:'column',gap:12,position:'relative'}}>
      {CHAT_MESSAGES.map(m=>{
        const c=T.div[m.role];
        const me=m.user==='Me';
        return (<div key={m.id} style={{display:'flex',gap:8,alignItems:'flex-start',flexDirection:me?'row-reverse':'row'}}>
          <RivalaAvatar src={m.avatar} division={m.role} size={32} ring={false}/>
          <div style={{maxWidth:'75%',display:'flex',flexDirection:'column',gap:4,alignItems:me?'flex-end':'flex-start'}}>
            <div style={{display:'flex',alignItems:'center',gap:6}}>
              <span style={{...TY.caption,color:c,fontWeight:700}}>{m.user}</span>
              <span style={{...TY.monoSm,color:T.muted,fontSize:9}}>{m.role.toUpperCase()}</span>
            </div>
            {m.text && <LGTile level="subtle" padding={10} style={{borderRadius:14,background:me?'rgba(20,231,184,.15)':undefined}}>
              <span style={{...TY.body,color:T.fg}}>{m.text}</span>
            </LGTile>}
            {m.embed && <LGTile padding={12} style={{borderRadius:14,minWidth:220,border:`1px solid ${T.primary}55`,boxShadow:`0 0 16px ${T.primary}22`}}>
              <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:6}}>PREDICTION</div>
              <div style={{...TY.body,color:T.primary,fontWeight:700,fontFamily:"'JetBrains Mono'",marginBottom:8}}>{m.embed.pick}</div>
              <div style={{display:'flex',justifyContent:'space-between',gap:10}}>
                <div><div style={{...TY.monoSm,color:T.muted}}>STAKE</div><div style={{...TY.monoMd,color:T.fg}}>{m.embed.stake} R</div></div>
                <div><div style={{...TY.monoSm,color:T.muted}}>POTENTIAL</div><div style={{...TY.monoMd,color:T.profit}}>{m.embed.potential} R</div></div>
              </div>
            </LGTile>}
            <span style={{...TY.monoSm,color:T.dim,fontSize:9}}>{m.time}</span>
          </div>
        </div>);
      })}
      <div style={{...TY.caption,color:T.muted,textAlign:'center',padding:8}}>Lina · typing…</div>
    </div>
    {/* Input */}
    <div style={{padding:'12px 14px 18px',position:'relative'}}>
      <LGTile padding={6} style={{display:'flex',alignItems:'center',gap:6,borderRadius:99}}>
        <button style={{background:'none',border:'none',cursor:'pointer',color:T.muted,fontSize:18,padding:'0 8px'}}>😊</button>
        <input value={msg} onChange={e=>setMsg(e.target.value)} placeholder="Message…" style={{flex:1,background:'none',border:'none',outline:'none',color:T.fg,...TY.body}}/>
        <button style={{background:'none',border:'none',cursor:'pointer',color:T.gold,fontSize:18,padding:'0 8px'}} aria-label="Pick">🏆</button>
        <button style={{width:36,height:36,borderRadius:'50%',background:`linear-gradient(135deg,${T.primaryHi},${T.primary})`,border:'none',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',boxShadow:`0 0 16px ${T.primary}88`}} aria-label="Send">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="#001813" className="flip-rtl"><path d="M2 12 L22 2 L18 12 L22 22 Z"/></svg>
        </button>
      </LGTile>
    </div>
  </div>);
}

window.PredictionSheet=PredictionSheet;window.TipstersScreen=TipstersScreen;window.TipsterProfileScreen=TipsterProfileScreen;window.ChatScreen=ChatScreen;
