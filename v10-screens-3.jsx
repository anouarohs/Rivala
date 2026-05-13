/* ─── RIVALA v10 — SCREENS PART 3 (Leaderboard, Profile, Wallet, Notifs, Settings, Search) ── */

function LeaderboardScreen({onTipster,t}){
  const [scope,setScope]=useState('global');
  const [period,setPeriod]=useState('week');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <div style={{padding:'52px 16px 12px'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:14}}>
          <div style={{...T.h1,color:C.ink}}>♔ {t.leaderboard}</div>
          <CoinChip value={4250} size="sm"/>
        </div>
        <div style={{display:'flex',gap:6,marginBottom:10}}>
          {[{k:'global',l:t.global},{k:'country',l:t.country},{k:'friends',l:t.friends}].map(s=>(
            <button key={s.k} onClick={()=>setScope(s.k)} style={{flex:1,padding:'8px 0',borderRadius:R.pill,border:`1px solid ${scope===s.k?C.teal:C.border}`,background:scope===s.k?'rgba(20,231,184,.1)':'transparent',color:scope===s.k?C.teal:C.ink2,...T.caption,fontWeight:600,cursor:'pointer'}}>{s.l}</button>
          ))}
        </div>
        <div style={{display:'flex',gap:6}}>
          {[{k:'week',l:t.weekly},{k:'month',l:'30J'},{k:'all',l:'All-time'}].map(p=>(
            <button key={p.k} onClick={()=>setPeriod(p.k)} style={{flex:1,padding:'6px 0',borderRadius:R.sm,border:`1px solid ${period===p.k?C.cyan:C.border}`,background:period===p.k?'rgba(31,213,255,.08)':'transparent',color:period===p.k?C.cyan:C.ink3,...T.monoSm,fontSize:10,cursor:'pointer'}}>{p.l}</button>
          ))}
        </div>
      </div>

      <div style={{flex:1,overflowY:'auto',padding:'12px 16px 120px'}}>
        {/* Podium 3D */}
        <div style={{position:'relative',height:200,marginBottom:24,display:'flex',alignItems:'flex-end',justifyContent:'center',gap:8}}>
          <Spotlight color={C.gold} intensity={.3} top={-30}/>
          {[
            {pos:2,h:120,c:'#C0C0C0',tp:LEADERS[1]},
            {pos:1,h:160,c:C.gold,tp:LEADERS[0]},
            {pos:3,h:90,c:'#CD7F32',tp:LEADERS[2]},
          ].map(p=>(
            <div key={p.pos} onClick={()=>onTipster(p.tp.id)} className="press" style={{flex:1,maxWidth:100,display:'flex',flexDirection:'column',alignItems:'center',cursor:'pointer'}}>
              <div style={{position:'relative',marginBottom:8}}>
                <Avatar src={p.tp.av} size={p.pos===1?64:48} div={p.tp.div}/>
                {p.pos===1 && <div style={{position:'absolute',top:-22,left:'50%',transform:'translateX(-50%)',fontSize:24,filter:'drop-shadow(0 2px 8px rgba(245,197,24,.6))'}}>👑</div>}
              </div>
              <div style={{...T.h3,fontSize:11,color:C.ink,marginBottom:2,textAlign:'center'}}>{p.tp.h}</div>
              <div style={{...T.monoSm,fontSize:9,color:p.c,marginBottom:6}}>{p.tp.wr}% · {p.tp.roi}</div>
              <div style={{width:'100%',height:p.h,borderRadius:'10px 10px 0 0',
                background:`linear-gradient(180deg,${p.c} 0%,${p.c}55 100%)`,
                border:`1px solid ${p.c}aa`,position:'relative',
                boxShadow:`0 0 20px ${p.c}55,inset 0 1px 0 rgba(255,255,255,.4)`,
                display:'flex',alignItems:'flex-start',justifyContent:'center',paddingTop:14}}>
                <div style={{...T.bebas,fontSize:36,color:'#fff',textShadow:`0 2px 6px rgba(0,0,0,.5)`}}>{p.pos}</div>
              </div>
            </div>
          ))}
        </div>

        {/* My rank highlight */}
        <LGTile level="accent" padding={12} radius={R.md} style={{marginBottom:14}}>
          <div style={{display:'flex',alignItems:'center',gap:12}}>
            <div style={{...T.monoLg,fontSize:24,color:C.teal,minWidth:50,textAlign:'center'}}>#247</div>
            <Avatar src="https://i.pravatar.cc/80?u=me" size={40} div="captain"/>
            <div style={{flex:1}}>
              <div style={{...T.h3,fontSize:13,color:C.ink}}>{t.yourRank}</div>
              <div style={{...T.caption,color:C.ink3}}>↑ 12 cette semaine</div>
            </div>
            <DivBadge div="captain"/>
          </div>
        </LGTile>

        {/* List */}
        <div style={{display:'flex',flexDirection:'column',gap:6}}>
          {LEADERS.map((l,i)=>(
            <LGTile key={l.id} level="base" padding={10} radius={R.sm} onClick={()=>onTipster(l.id)} style={{cursor:'pointer'}}>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <div style={{...T.monoMd,color:l.pos<=3?C.gold:C.ink3,minWidth:30,textAlign:'center'}}>{l.pos}</div>
                <Avatar src={l.av} size={36} div={l.div}/>
                <div style={{flex:1,minWidth:0}}>
                  <div style={{...T.h3,fontSize:13,color:C.ink}}>{l.h}</div>
                  <div style={{...T.caption,color:C.ink3}}>{l.country} · {l.div}</div>
                </div>
                <div style={{textAlign:'right'}}>
                  <div style={{...T.monoMd,color:C.acid}}>{l.wr}%</div>
                  <div style={{...T.monoSm,fontSize:9,color:C.gold}}>{l.roi}</div>
                </div>
              </div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  );
}

function ProfileScreen({onSettings,onWallet,t,coins,streak}){
  return (
    <div style={{position:'absolute',inset:0,overflowY:'auto',paddingBottom:120}}>
      {/* Hero */}
      <div style={{position:'relative',height:340,overflow:'hidden'}}>
        <div style={{position:'absolute',inset:0,backgroundImage:`url(${IMG.st5})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.5}}/>
        <div style={{position:'absolute',inset:0,background:`linear-gradient(180deg,rgba(2,10,13,.4) 0%,rgba(2,10,13,1) 100%),radial-gradient(circle at 50% 30%,rgba(20,231,184,.4),transparent 60%)`}}/>
        <StatusBar/>
        <div style={{position:'absolute',top:50,right:14,zIndex:30}}>
          <div onClick={onSettings} className="press" style={{width:36,height:36,borderRadius:'50%',backdropFilter:'blur(20px)',background:'rgba(0,0,0,.4)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',color:C.ink,fontSize:16}}>⚙</div>
        </div>
        <div style={{position:'absolute',bottom:20,left:0,right:0,zIndex:5,padding:'0 20px',textAlign:'center'}}>
          <Avatar src="https://i.pravatar.cc/200?u=me" size={96} div="captain" ring/>
          <div style={{...T.h1,color:C.ink,marginTop:12}}>Alex Rivera</div>
          <div style={{...T.caption,color:C.ink2,marginTop:2}}>@alex_pred · 🇫🇷</div>
          <div style={{marginTop:10,display:'flex',gap:8,justifyContent:'center'}}>
            <DivBadge div="captain" size="md" label="CAPTAIN II"/>
            <div style={{display:'inline-flex',alignItems:'center',gap:4,padding:'5px 10px',borderRadius:R.pill,background:'rgba(245,197,24,.12)',border:'1px solid rgba(245,197,24,.3)'}}>
              <span style={{fontSize:10}}>🏆</span>
              <span style={{...T.monoSm,fontSize:9,color:C.gold,letterSpacing:'1.5px'}}>RANK #247</span>
            </div>
          </div>
        </div>
      </div>

      <div style={{padding:'16px',display:'flex',flexDirection:'column',gap:12}}>
        {/* Wallet card */}
        <LGTile level="accent" padding={16} radius={R.md} onClick={onWallet} style={{cursor:'pointer'}}>
          <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
            <div>
              <div style={{...T.monoSm,color:C.teal,letterSpacing:'2px',marginBottom:4}}>{t.walletBalance.toUpperCase()}</div>
              <div style={{display:'flex',alignItems:'center',gap:8}}>
                <CoinChip size="lg"/>
                <span className="rs" style={{...T.monoHero,fontSize:32,color:C.gold,animation:'goldGlow 2s infinite alternate'}}>{coins.toLocaleString()}</span>
              </div>
            </div>
            <span style={{color:C.teal,fontSize:18}} className="flip-rtl">›</span>
          </div>
        </LGTile>

        {/* Stats grid */}
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:8}}>
          {[
            {l:t.streak,v:streak,c:C.hot,e:'🔥'},
            {l:t.winRate,v:'72%',c:C.acid,e:'📈'},
            {l:t.picks,v:'342',c:C.cyan,e:'🎯'},
            {l:t.roi,v:'+184%',c:C.gold,e:'💎'},
          ].map((s,i)=>(
            <LGTile key={i} level="base" padding={14} radius={R.md}>
              <div style={{display:'flex',alignItems:'center',gap:8,marginBottom:6}}>
                <span style={{fontSize:14}}>{s.e}</span>
                <span style={{...T.monoSm,fontSize:9,color:C.ink3,letterSpacing:'1.5px'}}>{s.l.toUpperCase()}</span>
              </div>
              <div style={{...T.monoLg,fontSize:24,color:s.c}}>{s.v}</div>
            </LGTile>
          ))}
        </div>

        {/* Achievements */}
        <div>
          <div style={{...T.h2,color:C.ink,marginBottom:8}}>🏅 Trophées</div>
          <div style={{display:'flex',gap:8,overflowX:'auto'}}>
            {[
              {e:'🔥',l:'Hot streak 7'},
              {e:'💎',l:'Diamond pick'},
              {e:'🎯',l:'100 picks'},
              {e:'⚡',l:'First win'},
              {e:'👑',l:'Top 1%'},
            ].map((a,i)=>(
              <LGTile key={i} level="base" padding={10} radius={R.md} style={{textAlign:'center',minWidth:78}}>
                <div style={{fontSize:28,marginBottom:4}}>{a.e}</div>
                <div style={{...T.monoSm,fontSize:8,color:C.ink2,letterSpacing:'.5px'}}>{a.l.toUpperCase()}</div>
              </LGTile>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

function WalletScreen({onBack,t}){
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <TopBar title={t.walletBalance} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 16px 24px'}}>
        {/* Balance */}
        <LGTile level="accent" padding={20} radius={R.lg} style={{textAlign:'center',marginBottom:14,position:'relative',overflow:'hidden'}}>
          <div style={{position:'absolute',top:-40,right:-40,width:160,height:160,borderRadius:'50%',background:'radial-gradient(circle,rgba(245,197,24,.25),transparent 70%)'}}/>
          <div style={{...T.monoSm,color:C.teal,letterSpacing:'2px',marginBottom:10}}>{t.walletBalance.toUpperCase()}</div>
          <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:12,marginBottom:6}}>
            <CoinChip size="lg"/>
            <span className="rs" style={{...T.monoHero,fontSize:54,color:C.gold,animation:'goldGlow 2s infinite alternate'}}>4,250</span>
          </div>
          <div style={{...T.caption,color:C.ink3}}>+340 cette semaine</div>
        </LGTile>

        {/* Top up packs */}
        <div style={{...T.h2,color:C.ink,marginBottom:10}}>💎 {t.recharge}</div>
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:8,marginBottom:18}}>
          {[
            {coins:1000,price:'1,99 €',bonus:0},
            {coins:5500,price:'9,99 €',bonus:10},
            {coins:12000,price:'19,99 €',bonus:20,hot:true},
            {coins:32000,price:'49,99 €',bonus:30},
          ].map((p,i)=>(
            <LGTile key={i} level={p.hot?'accent':'base'} padding={14} radius={R.md} style={{textAlign:'center',position:'relative',cursor:'pointer'}}>
              {p.hot && <div style={{position:'absolute',top:-8,right:8,padding:'3px 8px',borderRadius:99,background:GRAD.hot,...T.monoSm,fontSize:8,color:'#fff',letterSpacing:'1px'}}>BEST</div>}
              {p.bonus>0 && <div style={{position:'absolute',top:8,left:8,...T.monoSm,fontSize:8,color:C.acid}}>+{p.bonus}%</div>}
              <CoinChip size="lg"/>
              <div style={{...T.monoLg,color:C.ink,marginTop:8}}>{p.coins.toLocaleString()}</div>
              <div style={{...T.caption,color:C.ink3,marginTop:2}}>{p.price}</div>
            </LGTile>
          ))}
        </div>

        {/* Transactions */}
        <div style={{...T.h2,color:C.ink,marginBottom:10}}>{t.transactions}</div>
        <div style={{display:'flex',flexDirection:'column',gap:6}}>
          {TX.map(x=>(
            <LGTile key={x.id} level="base" padding={12} radius={R.sm}>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <div style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.05)',display:'flex',alignItems:'center',justifyContent:'center',fontSize:16}}>{x.icon}</div>
                <div style={{flex:1,minWidth:0}}>
                  <div style={{...T.body,color:C.ink}}>{x.label}</div>
                  <div style={{...T.caption,color:C.ink3}}>{x.date}</div>
                </div>
                <span style={{...T.monoMd,color:x.amount>0?C.ok:C.loss}}>{x.amount>0?'+':''}{x.amount}</span>
              </div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  );
}

function NotifsScreen({onBack,t}){
  const groups={today:[],yesterday:[]};
  NOTIFS.forEach(n=>groups[n.g]?.push(n));
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <TopBar title={t.notifs} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 16px 24px'}}>
        {Object.entries(groups).map(([k,arr])=>(
          arr.length===0?null:
          <div key={k} style={{marginBottom:18}}>
            <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:8,padding:'0 4px'}}>{(k==='today'?t.today:t.yesterday).toUpperCase()}</div>
            <div style={{display:'flex',flexDirection:'column',gap:6}}>
              {arr.map(n=>(
                <LGTile key={n.id} level="base" padding={12} radius={R.sm}>
                  <div style={{display:'flex',alignItems:'center',gap:12}}>
                    <div style={{width:42,height:42,borderRadius:'50%',background:`${n.color}22`,border:`1px solid ${n.color}44`,display:'flex',alignItems:'center',justifyContent:'center',fontSize:18}}>{n.icon}</div>
                    <div style={{flex:1,minWidth:0}}>
                      <div style={{...T.h3,fontSize:13,color:C.ink}}>{n.title}</div>
                      <div style={{...T.caption,color:C.ink2,marginTop:2}}>{n.body}</div>
                    </div>
                    <span style={{...T.monoSm,fontSize:9,color:C.ink4}}>{n.time}</span>
                  </div>
                </LGTile>
              ))}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

function SettingsScreen({onBack,t,lang,onLang,reduceMotion,onRm,sound,onSound}){
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <TopBar title={t.settings} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 16px 24px'}}>
        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:8}}>{t.language.toUpperCase()}</div>
        <LGTile level="base" padding={6} radius={R.md} style={{marginBottom:18}}>
          <div style={{display:'flex',gap:4}}>
            {[{k:'fr',l:'Français',f:'🇫🇷'},{k:'en',l:'English',f:'🇬🇧'},{k:'ar',l:'العربية',f:'🇸🇦'}].map(L=>(
              <button key={L.k} onClick={()=>onLang(L.k)} style={{flex:1,padding:'12px 8px',borderRadius:R.sm,border:'none',background:lang===L.k?GRAD.primary:'transparent',color:lang===L.k?C.bg:C.ink2,...T.h3,fontSize:13,cursor:'pointer',display:'flex',flexDirection:'column',alignItems:'center',gap:4}}>
                <span style={{fontSize:18}}>{L.f}</span>
                <span>{L.l}</span>
              </button>
            ))}
          </div>
        </LGTile>

        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:8}}>PRÉFÉRENCES</div>
        <div style={{display:'flex',flexDirection:'column',gap:6,marginBottom:18}}>
          {[
            {l:'Reduce motion',v:reduceMotion,on:onRm,e:'⚡'},
            {l:t.sound,v:sound,on:onSound,e:'🔊'},
            {l:t.notifs,v:true,on:()=>{},e:'🔔'},
          ].map((s,i)=>(
            <LGTile key={i} level="base" padding={14} radius={R.sm}>
              <div style={{display:'flex',alignItems:'center',gap:12}}>
                <span style={{fontSize:18}}>{s.e}</span>
                <span style={{flex:1,...T.body,color:C.ink}}>{s.l}</span>
                <button onClick={()=>s.on(!s.v)} style={{width:46,height:26,borderRadius:99,border:'none',background:s.v?GRAD.primary:'rgba(255,255,255,.1)',position:'relative',cursor:'pointer',transition:'all 200ms'}}>
                  <div style={{position:'absolute',top:2,left:s.v?22:2,width:22,height:22,borderRadius:'50%',background:'#fff',transition:'left 200ms cubic-bezier(.34,1.56,.64,1)',boxShadow:'0 2px 4px rgba(0,0,0,.3)'}}/>
                </button>
              </div>
            </LGTile>
          ))}
        </div>

        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:8}}>COMPTE</div>
        <div style={{display:'flex',flexDirection:'column',gap:6}}>
          {['Confidentialité','Conditions','Aide','Se déconnecter'].map((l,i)=>(
            <LGTile key={i} level="base" padding={14} radius={R.sm} style={{cursor:'pointer'}}>
              <div style={{display:'flex',alignItems:'center'}}>
                <span style={{flex:1,...T.body,color:i===3?C.loss:C.ink}}>{l}</span>
                <span className="flip-rtl" style={{color:C.ink3}}>›</span>
              </div>
            </LGTile>
          ))}
        </div>
      </div>
    </div>
  );
}

function SearchScreen({onBack,onTipster,onMatch,t}){
  const [q,setQ]=useState('');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <StatusBar/>
      <div style={{padding:'52px 14px 12px',display:'flex',gap:10,alignItems:'center'}}>
        <div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',color:C.ink}}>
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="flip-rtl"><path d="M15 18l-6-6 6-6"/></svg>
        </div>
        <LGTile level="subtle" padding={0} radius={R.pill} style={{flex:1,padding:'10px 14px',display:'flex',alignItems:'center',gap:8}}>
          <span style={{color:C.teal,fontSize:14}}>⌕</span>
          <input autoFocus value={q} onChange={e=>setQ(e.target.value)} placeholder={t.searchPh} style={{flex:1,background:'none',border:'none',color:C.ink,...T.body,outline:'none'}}/>
        </LGTile>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'8px 16px 120px'}}>
        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:10}}>RÉCENT</div>
        <div style={{display:'flex',gap:6,flexWrap:'wrap',marginBottom:18}}>
          {['PSG','Real Madrid','@yasmine_k','Champions League','Top tipsters'].map(s=>(
            <div key={s} style={{padding:'6px 12px',borderRadius:R.pill,background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,...T.caption,color:C.ink2,cursor:'pointer'}}>{s}</div>
          ))}
        </div>
        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:10}}>TIPSTERS</div>
        <div style={{display:'flex',flexDirection:'column',gap:6,marginBottom:18}}>
          {TIPSTERS.slice(0,3).map(tp=>(
            <LGTile key={tp.id} level="base" padding={10} radius={R.sm} onClick={()=>onTipster(tp.id)} style={{cursor:'pointer'}}>
              <div style={{display:'flex',alignItems:'center',gap:10}}>
                <Avatar src={tp.av} size={36} div={tp.div}/>
                <div style={{flex:1}}>
                  <div style={{...T.h3,fontSize:13,color:C.ink}}>{tp.h}</div>
                  <div style={{...T.caption,color:C.ink3}}>{tp.country} · {tp.wr}% WR</div>
                </div>
                <DivBadge div={tp.div}/>
              </div>
            </LGTile>
          ))}
        </div>
        <div style={{...T.monoSm,color:C.ink3,letterSpacing:'2px',marginBottom:10}}>MATCHS</div>
        <div style={{display:'flex',flexDirection:'column',gap:8}}>
          {MATCHES.slice(0,2).map(m=><MatchBanner key={m.id} m={m} onTap={()=>onMatch(m.id)} t={t}/>)}
        </div>
      </div>
    </div>
  );
}

window.LeaderboardScreen=LeaderboardScreen;window.ProfileScreen=ProfileScreen;
window.WalletScreen=WalletScreen;window.NotifsScreen=NotifsScreen;
window.SettingsScreen=SettingsScreen;window.SearchScreen=SearchScreen;
