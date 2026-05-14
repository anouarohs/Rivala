/* ─── v4 AURORA — SCREENS 3: Leaderboard, Profile, Wallet, Notifs ───────── */

function LeaderboardScreen({onProfile,t}){
  const [tab,setTab]=useState('global');
  const [scrolled,setScrolled]=useState(false);
  const top3=TIPSTERS.slice(0,3);
  const rest=TIPSTERS.slice(3).concat([
    {id:'r4',handle:'@julien_k',name:'Julien K.',division:'captain',winRate:81,picks:875,wins:710,streak:5,topPct:5,verified:false,avatar:'https://i.pravatar.cc/150?u=julien'},
    {id:'r5',handle:'@emma_l',name:'Emma L.',division:'captain',winRate:79,picks:840,wins:664,streak:3,topPct:6,verified:false,avatar:'https://i.pravatar.cc/150?u=emma'},
    {id:'r6',handle:'@thomas_r',name:'Thomas R.',division:'starter',winRate:77,picks:810,wins:625,streak:2,topPct:8,verified:false,avatar:'https://i.pravatar.cc/150?u=tom'},
    {id:'r7',handle:'@claire_p',name:'Claire P.',division:'starter',winRate:75,picks:785,wins:589,streak:6,topPct:9,verified:false,avatar:'https://i.pravatar.cc/150?u=claire'},
  ]);
  const podiumOrder=[top3[1],top3[0],top3[2]];
  const heights=[110,140,90];
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div onScroll={(e)=>setScrolled(e.target.scrollTop>40)} style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:120,position:'relative'}}>
      <Spotlight intensity={.32} top={20}/>
      <TopBar leading={<RivalaLogo size="sm" mode="mark"/>} title="Leaderboard"/>
      <div style={{padding:'0 16px',position:'relative',zIndex:2}}>
        {/* Tabs */}
        <div style={{display:'flex',gap:6,marginBottom:24}}>
          {[['global',t.global],['friends',t.friends],['country',t.country]].map(([k,l])=>(<button key={k} onClick={()=>setTab(k)} className={tab===k?'lg-accent':'lg-subtle'} style={{flex:1,padding:'10px 8px',borderRadius:99,border:'none',cursor:'pointer',...TY.body,fontWeight:600,color:tab===k?T.primary:T.fg2,textTransform:'uppercase',letterSpacing:.5,fontSize:11}}>{l}</button>))}
        </div>
        {/* Podium */}
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,alignItems:'flex-end',marginBottom:24,position:'relative'}}>
          {podiumOrder.map((tp,i)=>{
            const rank=i===0?2:i===1?1:3;
            const c=rank===1?T.gold:rank===2?'#C0C0C0':'#CD7F32';
            return (<div key={tp.id} onClick={()=>onProfile(tp.id)} style={{display:'flex',flexDirection:'column',alignItems:'center',gap:10,cursor:'pointer'}}>
              <div style={{position:'relative'}}>
                <RivalaAvatar src={tp.avatar} division={tp.division} size={rank===1?72:56}/>
                {rank===1 && <div className="reduce-static" style={{position:'absolute',inset:-8,borderRadius:'50%',border:`2px solid ${T.gold}`,animation:'podiumGlow 2.5s ease-in-out infinite'}}/>}
              </div>
              <div style={{...TY.caption,color:T.fg,fontWeight:700,textAlign:'center'}}>{tp.handle}</div>
              <LGTile padding={0} style={{width:'100%',height:heights[i],borderRadius:'12px 12px 0 0',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'flex-start',padding:'10px 6px',
                boxShadow:rank===1?`0 0 24px ${T.gold}55,inset 0 1px 0 ${T.gold}55`:undefined,
                border:rank===1?`1px solid ${T.gold}88`:undefined}}>
                <div style={{...TY.monoLg,fontSize:rank===1?28:22,color:c}}>{rank}</div>
                <CoinChip value={tp.picks*200} size="sm"/>
                <div style={{...TY.monoSm,color:T.primary,marginTop:6,fontSize:10}}>{tp.winRate}% WIN</div>
              </LGTile>
            </div>);
          })}
        </div>
        {/* Rest */}
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {rest.map((tp,i)=>(
            <LGTile key={tp.id} padding={10} onClick={()=>onProfile(tp.id)} style={{display:'flex',alignItems:'center',gap:10,cursor:'pointer'}}>
              <span style={{...TY.monoMd,color:T.muted,minWidth:22,textAlign:'center'}}>{i+4}</span>
              <RivalaAvatar src={tp.avatar} division={tp.division} size={38} ring={false}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{tp.handle}</div>
                <div style={{...TY.monoSm,color:T.div[tp.division],textTransform:'uppercase'}}>{tp.division}</div>
              </div>
              <CoinChip value={tp.picks*100} size="sm"/>
              <div style={{...TY.monoMd,color:T.primary,minWidth:42,textAlign:'right',fontSize:13}}>{tp.winRate}%</div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
    {/* Sticky your rank */}
    <div className="lg-accent" style={{position:'absolute',bottom:84,left:14,right:14,zIndex:25,padding:12,borderRadius:16,display:'flex',alignItems:'center',gap:10}}>
      <span style={{...TY.monoLg,color:T.primary,fontSize:18,minWidth:42}}>#42</span>
      <RivalaAvatar src="https://i.pravatar.cc/100?u=me" division="captain" size={36}/>
      <div style={{flex:1}}>
        <div style={{...TY.body,color:T.fg,fontWeight:700}}>Maxime G. <span style={{...TY.caption,color:T.primary,marginLeft:4}}>{t.yourRank}</span></div>
        <div style={{...TY.monoSm,color:T.muted}}>72% WIN · 520,000 R</div>
      </div>
      <DivisionBadge division="captain" size="sm"/>
    </div>
    <TabBar active="profile" onChange={()=>{}} scrolled={scrolled} t={t}/>
  </div>);
}

function ProfileScreen({onWallet,onNotifs,t,streak}){
  const [tilt,setTilt]=useState({x:0,y:0});
  const onMove=(e)=>{
    const r=e.currentTarget.getBoundingClientRect();
    const x=(e.clientX-r.left)/r.width-.5;
    const y=(e.clientY-r.top)/r.height-.5;
    setTilt({x:y*-12,y:x*12});
  };
  const reset=()=>setTilt({x:0,y:0});
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:90,position:'relative'}}>
      <Spotlight intensity={.18}/>
      <TopBar title={t.profile}
        trailing={<button onClick={onNotifs} className="lg-subtle" style={{width:36,height:36,borderRadius:12,border:'1px solid rgba(255,255,255,.1)',background:'transparent',cursor:'pointer',position:'relative',display:'flex',alignItems:'center',justifyContent:'center'}}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2"><path d="M6 8 a 6 6 0 0 1 12 0 v 4 l 2 4 H 4 l 2 -4 Z"/><path d="M10 20 a 2 2 0 0 0 4 0"/></svg>
          <div style={{position:'absolute',top:6,right:6,width:7,height:7,borderRadius:'50%',background:T.loss,boxShadow:`0 0 6px ${T.loss}`}}/>
        </button>}/>
      <div style={{padding:'0 16px',position:'relative',zIndex:2}}>
        {/* Member card 3D */}
        <div onMouseMove={onMove} onMouseLeave={reset} style={{perspective:1000,marginBottom:18}}>
          <div style={{position:'relative',borderRadius:R.xl,overflow:'hidden',
            transform:`rotateX(${tilt.x}deg) rotateY(${tilt.y}deg)`,transition:'transform 200ms ease-out',
            background:`linear-gradient(135deg,${T.div.captain}33 0%,${T.bg} 60%,${T.purple}22 100%)`,
            border:`1px solid ${T.div.captain}55`,boxShadow:`0 0 32px ${T.div.captain}33,0 16px 48px rgba(0,0,0,.5)`,
            padding:'18px 18px 16px'}}>
            <Specular radius={R.xl}/>
            <div style={{display:'flex',alignItems:'center',gap:12,marginBottom:14,position:'relative',zIndex:2}}>
              <RivalaAvatar src="https://i.pravatar.cc/150?u=me" division="captain" size={64} status="online"/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...TY.h1,fontSize:20,color:T.fg}}>Maxime G.</div>
                <div style={{...TY.caption,color:T.muted}}>@max_picks · 🇫🇷</div>
              </div>
              <DivisionBadge division="captain" size="lg"/>
            </div>
            <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr 1fr',gap:8,position:'relative',zIndex:2}}>
              {[['PICKS','847'],['WINS','612'],['STREAK','7W'],['COINS','12.3K']].map(([l,v],i)=>(
                <div key={i} style={{textAlign:'center'}}>
                  <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',fontSize:9}}>{l}</div>
                  <div style={{...TY.monoMd,fontSize:15,color:T.fg,marginTop:4}}>{v}</div>
                </div>
              ))}
            </div>
            {/* XP bar */}
            <div style={{marginTop:14,position:'relative',zIndex:2}}>
              <div style={{display:'flex',justifyContent:'space-between',marginBottom:6}}>
                <span style={{...TY.monoSm,color:T.muted}}>CAPTAIN → ULTRA</span>
                <span style={{...TY.monoSm,color:T.primary}}>1,840 / 2,500 XP</span>
              </div>
              <div style={{height:6,borderRadius:99,background:'rgba(255,255,255,.06)',overflow:'hidden'}}>
                <div className="reduce-static" style={{height:'100%',width:'73%',background:`linear-gradient(90deg,${T.div.captain},${T.div.ultra})`,boxShadow:`0 0 12px ${T.div.captain}`,animation:'barFill 1s ease-out'}}/>
              </div>
            </div>
          </div>
        </div>
        {/* Recent form */}
        <div style={{...TY.h2,color:T.fg,marginBottom:10}}>Forme récente</div>
        <div style={{display:'flex',gap:8,marginBottom:18}}>
          {['W','W','L','W','D','W','W'].map((r,i)=>{
            const c=r==='W'?T.profit:r==='L'?T.loss:T.warn;
            return (<div key={i} className="lg-subtle" style={{flex:1,minHeight:40,display:'flex',alignItems:'center',justifyContent:'center',borderRadius:8,
              border:`1px solid ${c}55`,background:`${c}15`,...TY.monoMd,color:c}}>{r}</div>);
          })}
        </div>
        {/* Action tiles */}
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {[
            {l:'Wallet',i:'💰',sub:'12,340 R',action:onWallet},
            {l:'Boutique',i:'🛍️',sub:'5 packs disponibles'},
            {l:'Paramètres',i:'⚙️',sub:'Compte, langue, notifs'},
            {l:'Partager',i:'↗️',sub:'Invite tes amis · +500 R'},
            {l:'Aide',i:'?',sub:'FAQ, contact, signaler'},
          ].map((it,i)=>(
            <LGTile key={i} padding={14} onClick={it.action} style={{display:'flex',alignItems:'center',gap:12,cursor:it.action?'pointer':'default'}}>
              <div style={{width:40,height:40,borderRadius:10,background:'rgba(20,231,184,.1)',display:'flex',alignItems:'center',justifyContent:'center',fontSize:18,border:`1px solid ${T.primary}33`}}>{it.i}</div>
              <div style={{flex:1}}>
                <div style={{...TY.body,color:T.fg,fontWeight:600}}>{it.l}</div>
                <div style={{...TY.caption,color:T.muted}}>{it.sub}</div>
              </div>
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={T.muted} strokeWidth="2" className="flip-rtl"><path d="M9 6 L15 12 L9 18"/></svg>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
    <TabBar active="profile" onChange={()=>{}} scrolled={false} t={t}/>
  </div>);
}

function WalletScreen({onBack,t}){
  const [filter,setFilter]=useState('all');
  const [pop,setPop]=useState(false);
  const tx=TRANSACTIONS.filter(x=>filter==='all'||x.type===filter);
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:24,position:'relative'}}>
      <Spotlight intensity={.25}/>
      <TopBar leading={<button onClick={onBack} className="lg-subtle" style={{width:36,height:36,borderRadius:12,border:'1px solid rgba(255,255,255,.12)',background:'transparent',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2" className="flip-rtl"><path d="M15 6 L9 12 L15 18"/></svg></button>} title="Wallet"/>
      <div style={{padding:'0 16px',position:'relative',zIndex:2}}>
        <div style={{textAlign:'center',padding:'24px 0 28px',position:'relative'}}>
          <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:8}}>{t.coins} BALANCE</div>
          <div onClick={()=>setPop(p=>!p)} style={{...TY.monoHero,fontSize:54,color:T.gold,letterSpacing:'-2px',
            textShadow:`0 0 24px ${T.gold}88,0 0 60px ${T.gold}44`,
            animation:pop?'coinPop 600ms ease-out':'none',cursor:'pointer'}}>12,340</div>
          <div style={{...TY.body,color:T.profit,marginTop:6,fontFamily:"'JetBrains Mono'"}}>+850 today</div>
        </div>
        <LGButton variant="primary" full onClick={()=>setPop(p=>!p)} style={{marginBottom:18,minHeight:52}}>+ {t.addCoins}</LGButton>
        {/* Filter pills */}
        <div style={{display:'flex',gap:6,marginBottom:14,overflowX:'auto'}}>
          {['all','earned','spent','won','lost'].map(f=>(<button key={f} onClick={()=>setFilter(f)} className={filter===f?'lg-accent':'lg-subtle'} style={{padding:'8px 14px',borderRadius:99,border:'none',cursor:'pointer',...TY.caption,fontWeight:600,color:filter===f?T.primary:T.fg2,whiteSpace:'nowrap',textTransform:'uppercase'}}>{f}</button>))}
        </div>
        <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:8}}>HISTORIQUE</div>
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {tx.map(x=>(
            <LGTile key={x.id} level="subtle" padding={12} style={{display:'flex',alignItems:'center',gap:10}}>
              <div style={{width:36,height:36,borderRadius:10,background:`${x.color}22`,border:`1px solid ${x.color}44`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:14,color:x.color}}>{x.amount>0?'+':'−'}</div>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...TY.body,color:T.fg,fontWeight:600,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{x.label}</div>
                <div style={{...TY.caption,color:T.muted}}>{x.date}</div>
              </div>
              <div style={{textAlign:'right'}}>
                <div style={{...TY.monoMd,color:x.color,fontSize:14}}>{x.amount>0?'+':''}{x.amount} R</div>
                <div style={{...TY.monoSm,color:T.muted,fontSize:9}}>{x.balance.toLocaleString()} R</div>
              </div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  </div>);
}

function NotifsScreen({onBack,t,empty=false}){
  const groups={today:[],yesterday:[],week:[]};
  NOTIFS.forEach(n=>groups[n.group].push(n));
  return (<div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
    <div style={{flex:1,overflowY:'auto',paddingTop:50,paddingBottom:24,position:'relative'}}>
      <Spotlight intensity={.16}/>
      <TopBar leading={<button onClick={onBack} className="lg-subtle" style={{width:36,height:36,borderRadius:12,border:'1px solid rgba(255,255,255,.12)',background:'transparent',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke={T.fg} strokeWidth="2" className="flip-rtl"><path d="M15 6 L9 12 L15 18"/></svg></button>} title="Notifications"/>
      <div style={{padding:'0 16px',position:'relative',zIndex:2}}>
        {empty ? (
          <EmptyState title={t.allCaught} subtitle="Aucune nouvelle notification. Reviens après le prochain coup d'envoi." cta={t.browseMatches}/>
        ) : (
          ['today','yesterday','week'].map(g=>groups[g].length?(<div key={g} style={{marginBottom:18}}>
            <div style={{...TY.monoSm,color:T.muted,textTransform:'uppercase',marginBottom:10,letterSpacing:1.2}}>
              {g==='today'?t.today:g==='yesterday'?t.yesterday:'Cette semaine'}
            </div>
            <div style={{display:'flex',flexDirection:'column',gap:8}}>
              {groups[g].map(n=>(
                <LGTile key={n.id} padding={12} style={{display:'flex',alignItems:'flex-start',gap:12}}>
                  <div style={{width:38,height:38,borderRadius:10,background:`${n.color}22`,border:`1px solid ${n.color}55`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:16,boxShadow:`0 0 14px ${n.color}33`}}>{n.icon}</div>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...TY.body,color:T.fg,fontWeight:700}}>{n.title}</div>
                    <div style={{...TY.caption,color:T.muted,marginTop:2}}>{n.body}</div>
                  </div>
                  <span style={{...TY.monoSm,color:T.dim,fontSize:9,whiteSpace:'nowrap'}}>{n.time}</span>
                </LGTile>
              ))}
            </div>
          </div>):null)
        )}
      </div>
    </div>
  </div>);
}

window.LeaderboardScreen=LeaderboardScreen;window.ProfileScreen=ProfileScreen;window.WalletScreen=WalletScreen;window.NotifsScreen=NotifsScreen;
