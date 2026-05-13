/* ─── RIVALA v10 — SCREENS PART 2 (Prediction, Tipsters, Profile, Chat) ── */

function PredictionScreen({matchId,onBack,onWin,t}){
  const m=MATCHES.find(x=>x.id===matchId)||MATCHES[0];
  const tH=TEAMS[m.h]||{},tA=TEAMS[m.a]||{};
  const [pick,setPick]=useState('home');
  const [stake,setStake]=useState(500);
  const [booster,setBooster]=useState(1);
  const odds={home:1.85,draw:3.2,away:2.4};
  const cur=odds[pick];
  const pot=Math.round(stake*cur*booster);
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:GRAD.bgHero}}>
      <StatusBar/>
      <TopBar title={t.predict} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 16px 24px'}}>
        {/* Match teaser */}
        <LGTile level="base" padding={14} radius={R.md} style={{marginBottom:14}}>
          <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:14}}>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
              <Crest code={m.h} c={tH.c} c2={tH.c2} size={42}/><div style={{...T.bebas,fontSize:13,color:C.ink}}>{m.h}</div>
            </div>
            <div className="rs" style={{...T.monoLg,fontSize:28,color:C.ink}}>{m.score[0]}<span style={{color:C.ink3,margin:'0 6px'}}>·</span>{m.score[1]}</div>
            <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
              <Crest code={m.a} c={tA.c} c2={tA.c2} size={42}/><div style={{...T.bebas,fontSize:13,color:C.ink}}>{m.a}</div>
            </div>
          </div>
          <div style={{textAlign:'center',marginTop:8,...T.monoSm,fontSize:9,color:m.status==='live'?C.loss:C.cyan}}>
            {m.status==='live'?<><span>● </span>{t.live} · {m.min}'</>:<>⏱ {m.kickoff}</>}
          </div>
        </LGTile>

        {/* Outcome chooser */}
        <div style={{...T.monoSm,color:C.ink3,marginBottom:8,letterSpacing:'2px'}}>SÉLECTIONNE TON PICK</div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:18}}>
          {[{k:'home',l:m.h,o:odds.home},{k:'draw',l:'X',o:odds.draw},{k:'away',l:m.a,o:odds.away}].map(o=>{
            const sel=pick===o.k;
            return (
              <div key={o.k} onClick={()=>setPick(o.k)} className="press" style={{cursor:'pointer'}}>
                <LGTile level={sel?'accent':'base'} padding={14} radius={R.md} style={{textAlign:'center',outline:sel?`2px solid ${C.teal}`:'none'}}>
                  <div style={{...T.bebas,fontSize:14,color:sel?C.teal:C.ink,marginBottom:6}}>{o.l}</div>
                  <div style={{...T.mono,fontSize:22,color:sel?C.teal:C.ink,fontWeight:700}}>{o.o.toFixed(2)}</div>
                  <div style={{...T.monoSm,fontSize:8,color:C.ink3,marginTop:4}}>COTE</div>
                </LGTile>
              </div>
            );
          })}
        </div>

        {/* Stake slider */}
        <LGTile level="base" padding={16} radius={R.md} style={{marginBottom:14}}>
          <div style={{display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:12}}>
            <span style={{...T.monoSm,color:C.ink3,letterSpacing:'2px'}}>{t.stake.toUpperCase()}</span>
            <CoinChip value={stake} size="sm"/>
          </div>
          <input type="range" min={100} max={5000} step={100} value={stake} onChange={e=>setStake(+e.target.value)} style={{width:'100%',accentColor:C.teal}}/>
          <div style={{display:'flex',justifyContent:'space-between',gap:6,marginTop:10}}>
            {[100,500,1000,2500,5000].map(v=>(
              <button key={v} onClick={()=>setStake(v)} style={{flex:1,padding:'6px 0',borderRadius:R.sm,border:`1px solid ${stake===v?C.teal:C.border}`,background:stake===v?'rgba(20,231,184,.1)':'transparent',color:stake===v?C.teal:C.ink2,...T.monoSm,fontSize:10,cursor:'pointer'}}>{v}</button>
            ))}
          </div>
        </LGTile>

        {/* Boosters */}
        <LGTile level="base" padding={16} radius={R.md} style={{marginBottom:14}}>
          <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:10}}>🚀 {t.boosters.toUpperCase()}</div>
          <div style={{display:'flex',gap:8}}>
            {[{m:1,l:'×1',c:C.ink3},{m:2,l:'×2',c:C.cyan},{m:3,l:'×3',c:C.teal},{m:5,l:'×5',c:C.gold}].map(b=>(
              <button key={b.m} onClick={()=>setBooster(b.m)} style={{flex:1,padding:'10px 0',borderRadius:R.sm,border:`1px solid ${booster===b.m?b.c:C.border}`,background:booster===b.m?`${b.c}22`:'transparent',color:booster===b.m?b.c:C.ink2,...T.bebas,fontSize:18,cursor:'pointer'}}>{b.l}</button>
            ))}
          </div>
        </LGTile>

        {/* Potential */}
        <LGTile level="accent" padding={16} radius={R.md} style={{marginBottom:18,textAlign:'center'}}>
          <div style={{...T.monoSm,color:C.teal,letterSpacing:'2px',marginBottom:6}}>{t.potential.toUpperCase()}</div>
          <div className="rs" style={{...T.monoHero,fontSize:48,background:GRAD.gold,WebkitBackgroundClip:'text',WebkitTextFillColor:'transparent',animation:'goldGlow 2s ease-in-out infinite alternate'}}>{pot.toLocaleString()}</div>
          <div style={{...T.caption,color:C.ink3,marginTop:4}}>{stake} × {(cur*booster).toFixed(2)}</div>
        </LGTile>

        <LGButton variant="primary" full size="lg" onClick={onWin}>{t.confirmPick}</LGButton>
        <div style={{...T.caption,color:C.ink4,textAlign:'center',marginTop:10}}>Coins virtuels uniquement · sans valeur réelle</div>
      </div>
    </div>
  );
}

function TipstersScreen({onTipster,onBack,t}){
  const [filter,setF]=useState('all');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <div style={{padding:'52px 16px 12px'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14}}>
          <div style={{...T.h1,color:C.ink}}>⭐ {t.tipsters}</div>
          <CoinChip value={4250} size="sm"/>
        </div>
        <LGTile level="subtle" padding={0} radius={R.pill} style={{padding:'10px 14px',display:'flex',alignItems:'center',gap:8,marginBottom:12}}>
          <span style={{color:C.ink3,fontSize:14}}>⌕</span>
          <input placeholder={t.searchPh} style={{flex:1,background:'none',border:'none',color:C.ink,...T.body,outline:'none'}}/>
        </LGTile>
        <div style={{display:'flex',gap:8,overflowX:'auto'}}>
          {[{k:'all',l:'Tous'},{k:'verified',l:'✓ Vérifiés'},{k:'legend',l:'Legend+'},{k:'today',l:'Hot 🔥'}].map(f=>(
            <button key={f.k} onClick={()=>setF(f.k)} style={{padding:'8px 14px',borderRadius:R.pill,border:`1px solid ${filter===f.k?C.teal:C.border}`,background:filter===f.k?'rgba(20,231,184,.12)':'transparent',color:filter===f.k?C.teal:C.ink2,...T.caption,whiteSpace:'nowrap',cursor:'pointer'}}>{f.l}</button>
          ))}
        </div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'4px 16px 120px',display:'flex',flexDirection:'column',gap:10}}>
        {TIPSTERS.map(tp=>(
          <LGTile key={tp.id} level="base" padding={14} radius={R.md} onClick={()=>onTipster(tp.id)} style={{cursor:'pointer'}}>
            <div style={{display:'flex',gap:12,alignItems:'center'}}>
              <Avatar src={tp.av} size={52} div={tp.div}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:2}}>
                  <span style={{...T.h3,color:C.ink,fontSize:14}}>{tp.h}</span>
                  {tp.verified && <span style={{color:C.cyan,fontSize:11}}>✓</span>}
                  <span style={{fontSize:13}}>{tp.country}</span>
                </div>
                <div style={{display:'flex',alignItems:'center',gap:8}}>
                  <DivBadge div={tp.div}/>
                  <span style={{...T.caption,color:C.ink3}}>{tp.p} {t.picks.toLowerCase()}</span>
                </div>
              </div>
              <div style={{textAlign:'right'}}>
                <div style={{display:'flex',alignItems:'baseline',gap:2,justifyContent:'flex-end'}}>
                  <span style={{...T.monoLg,fontSize:22,color:C.acid}}>{tp.wr}</span>
                  <span style={{...T.monoSm,fontSize:9,color:C.ink3}}>%</span>
                </div>
                <div style={{...T.monoSm,fontSize:9,color:C.gold}}>{tp.roi}</div>
              </div>
            </div>
          </LGTile>
        ))}
      </div>
    </div>
  );
}

function TipsterProfileScreen({tipsterId,onBack,t}){
  const tp=TIPSTERS.find(x=>x.id===tipsterId)||TIPSTERS[0];
  const [follow,setFollow]=useState(false);
  return (
    <div style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:120}}>
      {/* Hero */}
      <div style={{position:'relative',height:280,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:`url(${IMG.st4})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.6}}/>
        <div style={{position:'absolute',inset:0,background:`linear-gradient(180deg,rgba(2,10,13,.4) 0%,rgba(2,10,13,1) 100%),radial-gradient(circle at 50% 30%,${DIV[tp.div].color}66,transparent 60%)`}}/>
        <StatusBar/>
        <div style={{position:'absolute',top:56,left:14,zIndex:30}}>
          <div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',backdropFilter:'blur(20px)',background:'rgba(0,0,0,.4)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer'}}>
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke={C.ink} strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="flip-rtl"><path d="M15 18l-6-6 6-6"/></svg>
          </div>
        </div>
        <div style={{position:'absolute',bottom:20,left:0,right:0,zIndex:5,padding:'0 20px',textAlign:'center'}}>
          <Avatar src={tp.av} size={84} div={tp.div}/>
          <div style={{display:'flex',alignItems:'center',gap:6,justifyContent:'center',marginTop:10}}>
            <span style={{...T.h1,color:C.ink}}>{tp.n}</span>
            {tp.verified && <span style={{color:C.cyan,fontSize:14}}>✓</span>}
            <span style={{fontSize:16}}>{tp.country}</span>
          </div>
          <div style={{...T.caption,color:C.ink2,marginTop:2}}>{tp.h}</div>
          <div style={{marginTop:10}}><DivBadge div={tp.div} size="md"/></div>
        </div>
      </div>

      {/* Stats grid */}
      <div style={{padding:'16px',display:'flex',flexDirection:'column',gap:12}}>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8}}>
          {[
            {l:t.winRate,v:tp.wr,suf:'%',c:C.acid},
            {l:t.roi,v:tp.roi,c:C.gold},
            {l:t.streak,v:tp.streak,c:C.hot,suf:'🔥'},
          ].map((s,i)=>(
            <LGTile key={i} level="base" padding={12} radius={R.md} style={{textAlign:'center'}}>
              <div className="rs" style={{...T.monoLg,fontSize:22,color:s.c,animation:i===2?'flameDance 1.4s infinite':'none'}}>{s.v}{s.suf||''}</div>
              <div style={{...T.monoSm,fontSize:9,color:C.ink3,marginTop:4}}>{s.l.toUpperCase()}</div>
            </LGTile>
          ))}
        </div>

        {/* ROI chart */}
        <LGTile level="base" padding={14} radius={R.md}>
          <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:12}}>ROI · 30 JOURS</div>
          <svg viewBox="0 0 280 80" style={{width:'100%',height:80}}>
            <defs>
              <linearGradient id="roiGrad" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor={C.teal} stopOpacity=".4"/><stop offset="1" stopColor={C.teal} stopOpacity="0"/></linearGradient>
            </defs>
            <path d="M0,60 L20,55 L40,58 L60,48 L80,42 L100,46 L120,38 L140,30 L160,34 L180,22 L200,18 L220,24 L240,14 L260,10 L280,6" fill="none" stroke={C.teal} strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
            <path d="M0,60 L20,55 L40,58 L60,48 L80,42 L100,46 L120,38 L140,30 L160,34 L180,22 L200,18 L220,24 L240,14 L260,10 L280,6 L280,80 L0,80 Z" fill="url(#roiGrad)"/>
            <circle cx="280" cy="6" r="4" fill={C.teal}/>
            <circle cx="280" cy="6" r="8" fill="none" stroke={C.teal} strokeWidth="1" opacity=".4"/>
          </svg>
        </LGTile>

        {/* Recent picks */}
        <div style={{...T.h2,color:C.ink,marginTop:6}}>Picks récents</div>
        {[
          {m:'PSG vs Real',p:'PSG win',o:1.85,r:'won',amt:925},
          {m:'Barca vs City',p:'Over 2.5',o:2.10,r:'won',amt:630},
          {m:'Liverpool vs Bayern',p:'Bayern win',o:2.40,r:'pending'},
          {m:'Arsenal vs Juve',p:'BTTS',o:1.65,r:'lost',amt:-300},
        ].map((pk,i)=>(
          <LGTile key={i} level="base" padding={12} radius={R.md}>
            <div style={{display:'flex',alignItems:'center',gap:12}}>
              <div style={{width:6,height:36,borderRadius:99,background:pk.r==='won'?C.ok:pk.r==='lost'?C.loss:C.warn}}/>
              <div style={{flex:1}}>
                <div style={{...T.h3,fontSize:13,color:C.ink}}>{pk.m}</div>
                <div style={{...T.caption,color:C.ink3,marginTop:2}}>{pk.p} · @{pk.o.toFixed(2)}</div>
              </div>
              <div style={{textAlign:'right'}}>
                <span style={{...T.monoMd,color:pk.r==='won'?C.ok:pk.r==='lost'?C.loss:C.warn}}>{pk.r==='pending'?'…':(pk.amt>0?'+':'')+pk.amt}</span>
              </div>
            </div>
          </LGTile>
        ))}

        <LGButton variant={follow?'secondary':'primary'} full size="lg" onClick={()=>setFollow(!follow)}>{follow?t.following:t.followBtn}</LGButton>
      </div>
    </div>
  );
}

function ChatScreen({onBack,t}){
  const [msgs,setMsgs]=useState(CHAT_MSGS);
  const [input,setInput]=useState('');
  const send=()=>{if(!input.trim()) return; setMsgs([...msgs,{id:Date.now(),u:'You',div:'captain',av:'https://i.pravatar.cc/80?u=me',msg:input,min:'70\''}]);setInput('');};
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      {/* Background : stadium photo opacité basse */}
      <div style={{position:'absolute',inset:0,backgroundImage:`url(${IMG.st1})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.18}}/>
      <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(2,10,13,.5),rgba(2,10,13,.96))'}}/>
      <StatusBar/>
      <TopBar title="Chat live · PSG · Real" onBack={onBack} right={<LiveDot/>}/>

      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 100px',display:'flex',flexDirection:'column',gap:10,position:'relative',zIndex:2}}>
        {msgs.map(m=>{
          const me=m.u==='You';
          return (
            <div key={m.id} style={{display:'flex',gap:8,flexDirection:me?'row-reverse':'row',alignItems:'flex-end'}}>
              <Avatar src={m.av} size={28} div={m.div}/>
              <div style={{maxWidth:'72%'}}>
                <div style={{display:'flex',gap:6,alignItems:'center',marginBottom:3,flexDirection:me?'row-reverse':'row'}}>
                  <span style={{...T.caption,fontWeight:600,color:DIV[m.div]?.color||C.ink2,fontSize:11}}>{m.u}</span>
                  <span style={{...T.monoSm,fontSize:8,color:C.ink4}}>{m.min}</span>
                </div>
                <LGTile level={me?'accent':'base'} padding={10} radius={R.md} style={{borderRadius:me?'14px 14px 4px 14px':'14px 14px 14px 4px'}}>
                  <div style={{...T.body,color:C.ink}}>{m.msg}</div>
                </LGTile>
              </div>
            </div>
          );
        })}
      </div>

      <div style={{position:'absolute',bottom:24,left:14,right:14,zIndex:30}}>
        <LGTile level="heavy" padding={6} radius={R.pill} style={{display:'flex',alignItems:'center',gap:6}}>
          <div style={{display:'flex',gap:2}}>
            {['🔥','⚽','🏆','💀'].map(e=><button key={e} onClick={()=>setInput(input+e)} style={{width:32,height:32,borderRadius:'50%',border:'none',background:'rgba(255,255,255,.05)',fontSize:14,cursor:'pointer'}}>{e}</button>)}
          </div>
          <input value={input} onChange={e=>setInput(e.target.value)} onKeyDown={e=>e.key==='Enter'&&send()} placeholder={t.sendPh} style={{flex:1,background:'none',border:'none',color:C.ink,...T.body,outline:'none',padding:'0 6px'}}/>
          <button onClick={send} style={{width:36,height:36,borderRadius:'50%',background:GRAD.primary,border:'none',color:C.bg,cursor:'pointer',fontSize:16,fontWeight:900}}>›</button>
        </LGTile>
      </div>
    </div>
  );
}

window.PredictionScreen=PredictionScreen;window.TipstersScreen=TipstersScreen;
window.TipsterProfileScreen=TipsterProfileScreen;window.ChatScreen=ChatScreen;
