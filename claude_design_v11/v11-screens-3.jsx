/* ─── RIVALA v11 — SCREENS 3: Wallet, Leaderboard, Profile, Settings, Search ─── */

/* ── Wallet ── */
function WalletScreen({onBack,t,coins}){
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar title={t.wallet} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 110px',display:'flex',flexDirection:'column',gap:14}}>
        <LGTile level="heavy" radius={R.lg} padding={20} style={{position:'relative',overflow:'hidden'}}>
          <div style={{position:'absolute',right:-30,top:-30,width:160,height:160,borderRadius:'50%',background:'radial-gradient(circle,rgba(212,175,55,.20),transparent 65%)'}}/>
          <div style={{position:'relative'}}>
            <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:8,letterSpacing:'.8px'}}>{t.balance}</div>
            <div style={{display:'flex',alignItems:'center',gap:10,marginBottom:14}}>
              <CoinIcon size={36}/>
              <span className="force-ltr" style={{...T.monoLg,fontSize:34,color:C.gold}}>{coins.toLocaleString()}</span>
            </div>
            {/* Sparkline */}
            <svg width="100%" height="36" viewBox="0 0 240 36" style={{display:'block',marginBottom:10}}>
              <defs>
                <linearGradient id="spark" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0" stopColor={C.gold} stopOpacity=".4"/>
                  <stop offset="1" stopColor={C.gold} stopOpacity="0"/>
                </linearGradient>
              </defs>
              <path d="M0 28 L30 22 L60 26 L90 14 L120 18 L150 10 L180 14 L210 6 L240 8 L240 36 L0 36 Z" fill="url(#spark)"/>
              <path d="M0 28 L30 22 L60 26 L90 14 L120 18 L150 10 L180 14 L210 6 L240 8" stroke={C.gold} strokeWidth="1.5" fill="none"/>
            </svg>
          </div>
        </LGTile>

        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr',gap:8}}>
          <Btn variant="primary" size="md" full icon={<Icon name="plus" size={16} color={C.bg}/>}>{t.topUp}</Btn>
          <Btn variant="secondary" size="md" full icon={<Icon name="clock" size={16} color={C.fg2}/>}>{t.history}</Btn>
          <Btn variant="secondary" size="md" full icon={<Icon name="users" size={16} color={C.fg2}/>}>{t.invite}</Btn>
          <Btn variant="secondary" size="md" full icon={<Icon name="sparkle" size={16} color={C.fg2}/>}>{t.store}</Btn>
        </div>

        <section>
          <SectionHeader title={t.history}/>
          <LGTile level="tile" radius={R.md} padding={0}>
            {TX.map((x,i)=>{
              const pos=x.amount>0;
              const c=pos?C.profit:C.loss;
              return (
                <div key={x.id} style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none'}}>
                  <div style={{width:32,height:32,borderRadius:'50%',background:`${c}14`,display:'flex',alignItems:'center',justifyContent:'center'}}>
                    <Icon name={x.type==='prediction_win'?'trophy':x.type==='iap_purchase'?'plus':x.type==='penalty_win'?'target':x.type==='wheel_win'?'sparkle':x.type==='scratch_win'?'gamepad':x.type==='signup_bonus'?'zap':'minus'} size={14} color={c}/>
                  </div>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...T.bodyMd,fontSize:13,color:C.fg}}>{x.label}</div>
                    <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{x.date}</div>
                  </div>
                  <span className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:14,color:c}}>{pos?'+':''}{x.amount}</span>
                </div>
              );
            })}
          </LGTile>
        </section>

        <div style={{...T.caption,fontSize:9,color:C.fgDim,padding:'12px 4px',textAlign:'center',lineHeight:1.6,letterSpacing:'.6px'}}>{t.virtualOnly}</div>
      </div>
    </div>
  );
}

/* ── Leaderboard ── */
function LeaderboardScreen({onTipster,t}){
  const [tab,setTab]=useState('country');
  const [scope,setScope]=useState('week');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{padding:'52px 14px 8px',background:'linear-gradient(180deg,rgba(5,14,18,.92) 0%,rgba(5,14,18,.4) 80%,transparent 100%)',backdropFilter:'blur(16px)'}}>
        <div style={{...T.title,color:C.fg,marginBottom:10}}>{t.leaderboard}</div>
        <div style={{display:'flex',gap:6,overflowX:'auto'}}>
          {[['country',t.lbCountry],['league',t.lbLeague],['world',t.lbWorld],['tipsters',t.lbTipsters]].map(([k,l])=>(
            <Chip key={k} active={tab===k} onClick={()=>setTab(k)}>{l}</Chip>
          ))}
        </div>
        <div style={{display:'flex',gap:6,marginTop:8}}>
          {[['week',t.week],['month',t.month],['season',t.season]].map(([k,l])=>(
            <Chip key={k} active={scope===k} onClick={()=>setScope(k)}>{l}</Chip>
          ))}
        </div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'10px 14px 130px'}}>
        {/* User position */}
        <LGTile level="accent" radius={R.md} padding={14} style={{marginBottom:14}}>
          <div style={{display:'flex',alignItems:'center',gap:12}}>
            <div style={{width:48,height:48,borderRadius:R.sm,background:GRAD.primary,display:'flex',alignItems:'center',justifyContent:'center'}}>
              <span className="force-ltr" style={{...T.mono,fontSize:18,fontWeight:700,color:C.bg}}>#142</span>
            </div>
            <div style={{flex:1}}>
              <div style={{...T.caption,fontSize:9,color:C.primary,letterSpacing:'.8px',marginBottom:2}}>{t.yourRank}</div>
              <div style={{...T.title,color:C.fg}}>{t.topPct} 12% · 4 250 pts</div>
            </div>
            <span className="force-ltr" style={{...T.monoSm,fontSize:11,color:C.profit}}>▲ +24</span>
          </div>
        </LGTile>

        {/* Podium */}
        <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8,marginBottom:14,alignItems:'end'}}>
          {[LEADERS[1],LEADERS[0],LEADERS[2]].map((p,i)=>{
            const podium=i===1?{h:130,c:C.gold,medal:'🥇',rank:1}:i===0?{h:106,c:'#C0C0C0',medal:'🥈',rank:2}:{h:90,c:'#CD7F32',medal:'🥉',rank:3};
            return (
              <div key={p.id} onClick={()=>onTipster(p.id)} className="press" style={{display:'flex',flexDirection:'column',alignItems:'center',cursor:'pointer'}}>
                <Avatar src={p.av} size={i===1?52:42} div={p.div} verified={p.verified}/>
                <div style={{...T.bodyMd,fontSize:11,color:C.fg,marginTop:6,textAlign:'center',whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis',width:'100%'}}>{p.n}</div>
                <div style={{marginTop:6,width:'100%',height:podium.h,borderRadius:'8px 8px 0 0',background:`linear-gradient(180deg,${podium.c}66 0%,${podium.c}18 100%)`,border:`1px solid ${podium.c}55`,borderBottom:'none',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'flex-start',padding:'10px 6px'}}>
                  <span style={{fontSize:22}}>{podium.medal}</span>
                  <span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:700,color:podium.c,marginTop:4}}>#{podium.rank}</span>
                </div>
              </div>
            );
          })}
        </div>

        {/* List 4–6 */}
        <LGTile level="tile" radius={R.md} padding={0}>
          {LEADERS.slice(3).map((p,i)=>(
            <div key={p.id} onClick={()=>onTipster(p.id)} className="press" style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none',cursor:'pointer'}}>
              <span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:700,color:C.fgMute,minWidth:30}}>#{p.pos}</span>
              <Avatar src={p.av} size={36} div={p.div} verified={p.verified}/>
              <div style={{flex:1,minWidth:0}}>
                <div style={{...T.bodyMd,fontSize:13,color:C.fg}}>{p.h}</div>
                <div style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>{p.country} · WR <span className="force-ltr">{p.wr}%</span></div>
              </div>
              <CoinChip value={p.w*10} size="sm"/>
            </div>
          ))}
        </LGTile>
      </div>
    </div>
  );
}

/* ── Profile (own) ── */
function ProfileScreen({onWallet,onSettings,onVerify,onLeaderboard,t,coins,streak,division}){
  const d=DIV[division]||DIV.captain;
  const tiles=[
    {k:'lb',icon:'trophy',label:t.leaderboard,onClick:onLeaderboard},
    {k:'missions',icon:'target',label:t.missionsDay},
    {k:'hist',icon:'clock',label:t.history},
    {k:'wallet',icon:'wallet',label:t.wallet,onClick:onWallet},
    {k:'store',icon:'sparkle',label:t.store},
    {k:'invite',icon:'users',label:t.invite},
    {k:'verify',icon:'badge-check',label:t.verifyTipster,onClick:onVerify,accent:true},
    {k:'settings',icon:'settings',label:t.settings,onClick:onSettings},
    {k:'logout',icon:'logout',label:t.logout,danger:true},
  ];
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{padding:'52px 14px 8px'}}>
        <div style={{...T.title,color:C.fg}}>{t.profile}</div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 130px',display:'flex',flexDirection:'column',gap:14}}>
        <LGTile level="heavy" radius={R.lg} padding={18}>
          <div style={{display:'flex',alignItems:'center',gap:14,marginBottom:14}}>
            <Avatar src="https://i.pravatar.cc/200?u=me" size={64} div={division} verified={true}/>
            <div style={{flex:1,minWidth:0}}>
              <div style={{...T.title,color:C.fg}}>@anouar</div>
              <div style={{display:'flex',alignItems:'center',gap:6,marginTop:6}}>
                <span style={{fontSize:14}}>🇲🇦</span>
                <DivBadge div={division} size="sm"/>
              </div>
            </div>
          </div>
          {/* XP progress */}
          <div style={{...T.caption,fontSize:9,color:C.fgMute,marginBottom:6,letterSpacing:'.8px',display:'flex',justifyContent:'space-between'}}>
            <span>XP {d.label}</span>
            <span className="force-ltr">8,420 / 12,000</span>
          </div>
          <div style={{height:6,background:'rgba(255,255,255,.05)',borderRadius:99,overflow:'hidden',marginBottom:12}}>
            <div style={{height:'100%',width:'70%',background:d.grad,borderRadius:99,boxShadow:`0 0 8px ${d.color}66`}}/>
          </div>
          <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:8}}>
            <KPI label={t.coins} value={coins.toLocaleString()} color={C.gold}/>
            <KPI label={t.xp} value="8.4k" color={C.primary}/>
            <KPI label={t.yourRank} value="#142" color={C.accent}/>
          </div>
        </LGTile>

        {/* Recent form */}
        <LGTile level="tile" radius={R.md} padding={14}>
          <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:10,letterSpacing:'.8px'}}>{t.recentForm}</div>
          <div style={{display:'flex',gap:6}}>
            {['W','W','L','W','D'].map((r,i)=>{
              const c=r==='W'?C.profit:r==='L'?C.loss:C.amber;
              return <div key={i} className="force-ltr" style={{width:28,height:28,borderRadius:R.sm,background:`${c}18`,border:`1px solid ${c}55`,display:'flex',alignItems:'center',justifyContent:'center',...T.mono,fontWeight:700,fontSize:12,color:c}}>{r}</div>;
            })}
          </div>
        </LGTile>

        <LGTile level="tile" radius={R.md} padding={0}>
          {tiles.map((tile,i)=>{
            const c=tile.danger?C.loss:tile.accent?C.primary:C.fg2;
            return (
              <div key={tile.k} onClick={tile.onClick} className="press" style={{padding:'14px 14px',display:'flex',alignItems:'center',gap:12,borderTop:i>0?`1px solid ${C.border}`:'none',cursor:tile.onClick?'pointer':'default'}}>
                <div style={{width:32,height:32,borderRadius:R.sm,background:`${c}14`,border:`1px solid ${c}33`,display:'flex',alignItems:'center',justifyContent:'center'}}>
                  <Icon name={tile.icon} size={16} color={c}/>
                </div>
                <span style={{...T.bodyMd,color:tile.danger?C.loss:C.fg,flex:1,fontSize:14}}>{tile.label}</span>
                <Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>
              </div>
            );
          })}
        </LGTile>
      </div>
    </div>
  );
}

/* ── Settings ── */
function SettingsScreen({onBack,t,lang,onLang,reduceMotion,onRm,sound,onSound,forceRtl,onRtl}){
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar title={t.settings} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 32px',display:'flex',flexDirection:'column',gap:14}}>
        <SettingsSection title={t.preferences}>
          <SettingsRow label={t.language} right={
            <div style={{display:'flex',gap:4}}>
              {['fr','en','ar'].map(L=>(
                <button key={L} onClick={()=>onLang(L)} className="press" style={{padding:'6px 12px',borderRadius:R.pill,border:'none',background:lang===L?GRAD.primary:'rgba(255,255,255,.06)',color:lang===L?C.bg:C.fg2,...T.titleSm,fontSize:11,cursor:'pointer'}}>{L.toUpperCase()}</button>
              ))}
            </div>
          }/>
          <SettingsRow label={t.reduceMotion} right={<Toggle on={reduceMotion} onChange={onRm}/>}/>
          <SettingsRow label={t.sound} right={<Toggle on={sound} onChange={onSound}/>}/>
          <SettingsRow label={t.forceRtl} right={<Toggle on={forceRtl} onChange={onRtl}/>}/>
        </SettingsSection>
        <SettingsSection title={t.account}>
          <SettingsRow label="Email" sub="anouar@rivala.app" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
          <SettingsRow label="Pseudo" sub="@anouar" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
        </SettingsSection>
        <SettingsSection title={t.privacy}>
          <SettingsRow label="Liste bloquée" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
          <SettingsRow label="Export RGPD" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
          <SettingsRow label="Supprimer mon compte" danger right={<Icon name="chevron-right" size={16} color={C.loss} className="flip-rtl"/>}/>
        </SettingsSection>
        <SettingsSection title={t.about}>
          <SettingsRow label="Version" right={<span className="force-ltr" style={{...T.monoSm,color:C.fgMute}}>11.0.0</span>}/>
          <SettingsRow label="Conditions" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
          <SettingsRow label="Confidentialité" right={<Icon name="chevron-right" size={16} color={C.fgMute} className="flip-rtl"/>}/>
        </SettingsSection>
        <div style={{...T.caption,fontSize:9,color:C.fgDim,textAlign:'center',padding:'14px 4px',letterSpacing:'.6px',lineHeight:1.5}}>{t.virtualOnly}</div>
      </div>
    </div>
  );
}
function SettingsSection({title,children}){
  return (
    <div>
      <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:8,padding:'0 4px',letterSpacing:'.8px'}}>{title}</div>
      <LGTile level="tile" radius={R.md} padding={0}>{children}</LGTile>
    </div>
  );
}
function SettingsRow({label,sub,right,danger}){
  return (
    <div style={{padding:'14px 14px',display:'flex',alignItems:'center',gap:10,borderBottom:`1px solid ${C.border}`,minHeight:48}}>
      <div style={{flex:1,minWidth:0}}>
        <div style={{...T.bodyMd,color:danger?C.loss:C.fg,fontSize:14}}>{label}</div>
        {sub && <div style={{...T.bodySm,color:C.fgMute,marginTop:2}}>{sub}</div>}
      </div>
      {right}
    </div>
  );
}
function Toggle({on,onChange}){
  return (
    <div onClick={()=>onChange(!on)} className="press" style={{width:42,height:24,borderRadius:99,background:on?C.primary:'rgba(255,255,255,.10)',position:'relative',cursor:'pointer',transition:'background 200ms',boxShadow:on?`0 0 12px ${C.primary}55`:'none'}}>
      <div style={{position:'absolute',top:2,left:on?20:2,width:20,height:20,borderRadius:'50%',background:'#fff',transition:'left 200ms cubic-bezier(.34,1.56,.64,1)',boxShadow:'0 2px 6px rgba(0,0,0,.3)'}}/>
    </div>
  );
}

/* ── Search (StatMuse-style) ── */
function SearchScreen({onBack,t,onTipster,onMatch}){
  const [q,setQ]=useState('');
  const [placeholder,setPlaceholder]=useState(SEARCH_SUGGEST[0]);
  useEffect(()=>{
    let i=0;
    const id=setInterval(()=>{i=(i+1)%SEARCH_SUGGEST.length;setPlaceholder(SEARCH_SUGGEST[i]);},2600);
    return()=>clearInterval(id);
  },[]);
  const [results,setResults]=useState(null);
  const submit=()=>{if(!q.trim())return;setResults({q,type:'stat'});};
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar onBack={onBack} title={t.search}/>
      <div style={{padding:'4px 14px 0'}}>
        <div style={{display:'flex',alignItems:'center',gap:8,padding:'12px 14px',background:'rgba(255,255,255,.04)',border:`1px solid ${C.borderHi}`,borderRadius:R.md}}>
          <Icon name="search" size={18} color={C.primary}/>
          <input
            value={q}
            onChange={e=>setQ(e.target.value)}
            onKeyDown={e=>e.key==='Enter'&&submit()}
            placeholder={placeholder}
            style={{flex:1,background:'transparent',border:'none',outline:'none',color:C.fg,...T.body,fontSize:14,minWidth:0}}
          />
          {q && <span onClick={()=>{setQ('');setResults(null);}} className="press" style={{color:C.fgMute,cursor:'pointer'}}><Icon name="x" size={16} color={C.fgMute}/></span>}
        </div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'18px 14px 32px',display:'flex',flexDirection:'column',gap:18}}>
        {!results && (
          <>
            <section>
              <SectionHeader title={t.suggested}/>
              <div style={{display:'flex',flexDirection:'column',gap:8}}>
                {SEARCH_SUGGEST.map((s,i)=>(
                  <LGTile key={i} level="tile" radius={R.md} padding={12} onClick={()=>{setQ(s);setResults({q:s,type:'stat'});}}>
                    <div style={{display:'flex',alignItems:'center',gap:10}}>
                      <Icon name="sparkle" size={16} color={C.primary}/>
                      <span style={{...T.bodyMd,fontSize:13,color:C.fg,flex:1}}>{s}</span>
                      <Icon name="arrow-right" size={14} color={C.fgMute}/>
                    </div>
                  </LGTile>
                ))}
              </div>
            </section>
            <section>
              <SectionHeader title={t.recent}/>
              <div style={{display:'flex',gap:8,flexWrap:'wrap'}}>
                {['Wydad','PSG','@yasmine_k','Top Maroc'].map((c,i)=><Chip key={i} icon={<Icon name="clock" size={11} color={C.fgMute}/>}>{c}</Chip>)}
              </div>
            </section>
          </>
        )}
        {results && (
          <>
            <div style={{...T.bodySm,color:C.fgMute,padding:'0 4px'}}>« {results.q} »</div>
            {/* Stat answer card */}
            <LGTile level="accent" radius={R.lg} padding={18}>
              <div style={{...T.caption,fontSize:9,color:C.primary,marginBottom:8,letterSpacing:'1px'}}>{t.searchAi}</div>
              <div style={{...T.display3,color:C.fg,marginBottom:10,fontSize:22,lineHeight:1.2}}>Wydad a battu Raja <span className="force-ltr" style={{color:C.primary}}>3 fois</span> sur 7 confrontations cette saison.</div>
              {/* mini bar chart */}
              <div style={{display:'flex',alignItems:'flex-end',gap:10,marginTop:14,height:80}}>
                {[{l:'Wydad',v:3,c:C.primary},{l:'Nuls',v:2,c:C.fgDim},{l:'Raja',v:2,c:C.accent}].map(b=>(
                  <div key={b.l} style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
                    <div style={{width:'100%',height:`${(b.v/3)*64}px`,background:`linear-gradient(180deg,${b.c} 0%,${b.c}44 100%)`,borderRadius:'4px 4px 0 0',boxShadow:`0 0 12px ${b.c}33`,display:'flex',alignItems:'flex-start',justifyContent:'center',paddingTop:6}}>
                      <span className="force-ltr" style={{...T.mono,fontSize:13,fontWeight:700,color:b.c}}>{b.v}</span>
                    </div>
                    <span style={{...T.caption,fontSize:9,color:C.fgMute}}>{b.l}</span>
                  </div>
                ))}
              </div>
            </LGTile>
            <LGTile level="tile" radius={R.md} padding={0}>
              <div style={{padding:'12px 14px',...T.caption,fontSize:10,color:C.fgMute,borderBottom:`1px solid ${C.border}`}}>Tipsters lié à ta recherche</div>
              {TIPSTERS.slice(0,3).map((tp,i)=>(
                <div key={tp.id} onClick={()=>onTipster(tp.id)} className="press" style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:10,borderTop:i>0?`1px solid ${C.border}`:'none',cursor:'pointer'}}>
                  <Avatar src={tp.av} size={32} div={tp.div} verified={tp.verified}/>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...T.bodyMd,fontSize:13,color:C.fg}}>{tp.h}</div>
                    <div className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:2}}>WR {tp.wr}% · ROI {tp.roi}</div>
                  </div>
                  <Icon name="chevron-right" size={14} color={C.fgMute} className="flip-rtl"/>
                </div>
              ))}
            </LGTile>
          </>
        )}
      </div>
    </div>
  );
}

/* ── Live tab (all live matches) ── */
function LiveScreen({onMatch,t}){
  const [scrolled,setScrolled]=useState(false);
  const live=MATCHES.filter(m=>m.status==='live');
  const soon=MATCHES.filter(m=>m.status==='soon');
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{padding:'52px 14px 8px',background:'linear-gradient(180deg,rgba(5,14,18,.92) 0%,rgba(5,14,18,.4) 80%,transparent 100%)',backdropFilter:'blur(16px)'}}>
        <div style={{display:'flex',alignItems:'center',gap:10}}>
          <div style={{...T.title,color:C.fg,flex:1}}>{t.liveNow}</div>
          <span className="force-ltr" style={{...T.monoSm,color:C.live,fontSize:11,padding:'4px 10px',borderRadius:R.pill,background:'rgba(255,71,87,.10)',border:'1px solid rgba(255,71,87,.30)'}}>{live.length} {t.live}</span>
        </div>
      </div>
      <div onScroll={e=>setScrolled(e.target.scrollTop>10)} style={{flex:1,overflowY:'auto',padding:'10px 14px 130px',display:'flex',flexDirection:'column',gap:10}}>
        {live.map(m=>(<MatchCard key={m.id} m={m} onTap={()=>onMatch(m.id)} t={t}/>))}
        <div style={{...T.caption,fontSize:10,color:C.fgMute,marginTop:14,padding:'0 2px',letterSpacing:'.8px'}}>{t.kickoffIn}…</div>
        {soon.map(m=>(<MatchCard key={m.id} m={m} onTap={()=>onMatch(m.id)} t={t}/>))}
      </div>
    </div>
  );
}

window.WalletScreen=WalletScreen;
window.LeaderboardScreen=LeaderboardScreen;
window.ProfileScreen=ProfileScreen;
window.SettingsScreen=SettingsScreen;
window.SearchScreen=SearchScreen;
window.LiveScreen=LiveScreen;
