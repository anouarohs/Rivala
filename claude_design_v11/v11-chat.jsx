/* ─── RIVALA v11 — CHAT (Salons) + NOTIFS + Dynamic Island ─────────── */

/* ── ChatRoomsScreen — list grouped by kind (the v1/v2 "Salons" idea) ── */
function ChatRoomsScreen({onRoom,t}){
  const [filter,setFilter]=useState('all');
  const [q,setQ]=useState('');
  const rooms=CHAT_ROOMS.filter(r=>{
    if(filter==='live'&&!r.live)return false;
    if(filter==='national'&&r.kind!=='national')return false;
    if(filter==='leagues'&&r.kind!=='league'&&r.kind!=='country')return false;
    if(q&&!r.name.toLowerCase().includes(q.toLowerCase()))return false;
    return true;
  });

  const groups={
    live:rooms.filter(r=>r.live),
    national:rooms.filter(r=>r.kind==='national'),
    league:rooms.filter(r=>r.kind==='league'||r.kind==='country'),
    match:rooms.filter(r=>r.kind==='match'&&!r.live),
  };

  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{padding:'52px 14px 8px'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:8}}>
          <div>
            <div style={{...T.title,color:C.fg}}>{t.chatTitle}</div>
            <div style={{...T.bodySm,color:C.fgMute,marginTop:2}}>{t.chatSub}</div>
          </div>
          <span className="force-ltr" style={{...T.monoSm,color:C.live,fontSize:11,padding:'4px 10px',borderRadius:R.pill,background:'rgba(255,71,87,.10)',border:'1px solid rgba(255,71,87,.30)',display:'inline-flex',alignItems:'center',gap:6}}>
            <span style={{width:6,height:6,borderRadius:'50%',background:C.live,boxShadow:`0 0 6px ${C.live}`}}/>
            {groups.live.length} live
          </span>
        </div>
        {/* Search */}
        <div style={{display:'flex',alignItems:'center',gap:8,padding:'10px 14px',background:'rgba(255,255,255,.04)',border:`1px solid ${C.border}`,borderRadius:R.md,marginTop:10}}>
          <Icon name="search" size={16} color={C.fgMute}/>
          <input value={q} onChange={e=>setQ(e.target.value)} placeholder={`${t.search} ${t.chat.toLowerCase()}…`} style={{flex:1,background:'transparent',border:'none',outline:'none',color:C.fg,...T.body,fontSize:13,minWidth:0}}/>
        </div>
        {/* Filter chips */}
        <div style={{display:'flex',gap:6,overflowX:'auto',marginTop:10,paddingBottom:4}}>
          {[['all','Tous'],['live',t.chatLive],['national',t.chatNational],['leagues',t.chatLeagues]].map(([k,l])=>(
            <Chip key={k} active={filter===k} onClick={()=>setFilter(k)}>{l}</Chip>
          ))}
        </div>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'8px 14px 130px',display:'flex',flexDirection:'column',gap:18}}>
        {groups.live.length>0 && filter==='all' && (
          <ChatGroup title={t.chatLive} live>
            {groups.live.map(r=><ChatRoomCard key={r.id} room={r} onClick={()=>onRoom(r.id)} t={t}/>)}
          </ChatGroup>
        )}
        {groups.national.length>0 && (filter==='all'||filter==='national') && (
          <ChatGroup title={t.chatNational}>
            {groups.national.map(r=><ChatRoomCard key={r.id} room={r} onClick={()=>onRoom(r.id)} t={t}/>)}
          </ChatGroup>
        )}
        {groups.league.length>0 && (filter==='all'||filter==='leagues') && (
          <ChatGroup title={t.chatLeagues+' · '+t.chatCountries}>
            {groups.league.map(r=><ChatRoomCard key={r.id} room={r} onClick={()=>onRoom(r.id)} t={t}/>)}
          </ChatGroup>
        )}
        {groups.match.length>0 && filter==='all' && (
          <ChatGroup title="Matchs à venir">
            {groups.match.map(r=><ChatRoomCard key={r.id} room={r} onClick={()=>onRoom(r.id)} t={t}/>)}
          </ChatGroup>
        )}
      </div>
    </div>
  );
}

function ChatGroup({title,live,children}){
  return (
    <section>
      <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:10,padding:'0 2px'}}>
        {live && <span style={{width:6,height:6,borderRadius:'50%',background:C.live,boxShadow:`0 0 6px ${C.live}`,animation:'liveDotBlink 1.4s ease-in-out infinite'}}/>}
        <span style={{...T.caption,color:live?C.live:C.fgMute,fontSize:11,letterSpacing:'.8px'}}>{title}</span>
      </div>
      <div style={{display:'flex',flexDirection:'column',gap:8}}>{children}</div>
    </section>
  );
}

function ChatRoomCard({room,onClick,t}){
  const accent=room.live?C.live:room.kind==='national'?C.gold:room.kind==='league'?C.accent:C.primary;
  return (
    <LGTile level={room.live?'tile':'subtle'} radius={R.md} padding={12} onClick={onClick}
      style={{boxShadow:room.live?`0 0 0 1px rgba(255,71,87,.18),0 8px 20px rgba(255,71,87,.08)`:`0 4px 12px rgba(0,0,0,.20)`}}>
      <div style={{display:'flex',alignItems:'center',gap:12}}>
        {/* Icon block */}
        <div style={{width:46,height:46,borderRadius:R.sm,flexShrink:0,background:`${accent}10`,border:`1px solid ${accent}33`,display:'flex',alignItems:'center',justifyContent:'center',position:'relative',fontSize:18}}>
          {room.flag && room.flag2 ? (
            <div style={{display:'flex',flexDirection:'column',lineHeight:.9}}>
              <span style={{fontSize:16}}>{room.flag}</span>
              <span style={{fontSize:16,marginTop:-4}}>{room.flag2}</span>
            </div>
          ) : room.flag ? (
            <span style={{fontSize:24}}>{room.flag}</span>
          ) : room.badge ? (
            <span className="force-ltr" style={{...T.monoSm,fontSize:11,color:accent,fontWeight:700,letterSpacing:'1px'}}>{room.badge}</span>
          ) : (
            <Icon name="message" size={22} color={accent}/>
          )}
          {room.hot && <span style={{position:'absolute',top:-4,right:-4,fontSize:12,filter:'drop-shadow(0 0 6px rgba(215,151,47,.7))'}}>🔥</span>}
        </div>
        <div style={{flex:1,minWidth:0}}>
          <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:3}}>
            <span style={{...T.titleSm,fontSize:13,color:C.fg,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{room.name}</span>
            {room.live && <LiveBadge minute={room.score} size="sm" t={t} hideLabel/>}
          </div>
          <div style={{...T.bodySm,fontSize:11,color:C.fgMute,marginBottom:4,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{room.sub}</div>
          <div style={{display:'flex',alignItems:'center',gap:4,minWidth:0}}>
            <DivDot div={room.lastDiv}/>
            <span style={{...T.monoSm,fontSize:10,fontWeight:700,color:DIV[room.lastDiv].color,flexShrink:0}}>{room.lastUser}</span>
            <span style={{...T.bodySm,fontSize:11,color:C.fg2,fontStyle:'italic',whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>: {room.lastMsg}</span>
          </div>
        </div>
        <div style={{display:'flex',flexDirection:'column',alignItems:'flex-end',gap:5,flexShrink:0}}>
          {room.unread>0 && (
            <div className="force-ltr" style={{padding:'2px 8px',minWidth:20,height:20,borderRadius:R.pill,background:room.live?C.live:C.primary,
              display:'flex',alignItems:'center',justifyContent:'center',color:C.bg,...T.monoSm,fontSize:10,fontWeight:700,
              boxShadow:`0 0 8px ${room.live?C.live:C.primary}66`}}>{room.unread>99?'99+':room.unread}</div>
          )}
          <span className="force-ltr" style={{...T.monoSm,fontSize:9,color:C.fgMute}}>{(room.members/1000).toFixed(1)}K</span>
        </div>
      </div>
    </LGTile>
  );
}

function DivDot({div}){
  const d=DIV[div]||DIV.captain;
  return <span style={{width:5,height:5,borderRadius:'50%',background:d.grad,flexShrink:0,boxShadow:`0 0 4px ${d.color}aa`}}/>;
}

/* ── ChatRoomScreen — the actual chat with pick-share embedded ── */
function ChatRoomScreen({roomId,onBack,t}){
  const room=CHAT_ROOMS.find(r=>r.id===roomId)||CHAT_ROOMS[0];
  const [msgs,setMsgs]=useState(CHAT_MSGS);
  const [input,setInput]=useState('');
  const scrollRef=useRef(null);
  const send=()=>{
    if(!input.trim())return;
    setMsgs(p=>[...p,{id:p.length+1,u:'@anouar',div:'captain',av:'https://i.pravatar.cc/80?u=me',msg:input,self:true,time:'maintenant'}]);
    setInput('');
    setTimeout(()=>{if(scrollRef.current)scrollRef.current.scrollTop=scrollRef.current.scrollHeight;},50);
  };
  useEffect(()=>{if(scrollRef.current)scrollRef.current.scrollTop=scrollRef.current.scrollHeight;},[]);

  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      {/* Header — sticky glass */}
      <div style={{paddingTop:52,paddingBottom:10,padding:'52px 14px 10px',display:'flex',alignItems:'center',gap:10,flexShrink:0,
        background:'rgba(5,14,18,.85)',backdropFilter:'blur(40px) saturate(180%)',borderBottom:`1px solid ${C.border}`}}>
        <div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer'}}>
          <Icon name="chevron-left" size={18} color={C.fg}/>
        </div>
        <div style={{width:36,height:36,borderRadius:R.sm,background:room.live?'rgba(255,71,87,.10)':'rgba(20,231,184,.10)',border:`1px solid ${room.live?'rgba(255,71,87,.30)':'rgba(20,231,184,.30)'}`,display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0}}>
          {room.flag?<span style={{fontSize:18}}>{room.flag}</span>:<Icon name="message" size={16} color={room.live?C.live:C.primary}/>}
        </div>
        <div style={{flex:1,minWidth:0}}>
          <div style={{...T.titleSm,color:C.fg,fontSize:14,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{room.name}</div>
          <div style={{display:'flex',alignItems:'center',gap:6,marginTop:2}}>
            <span className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute}}>{(room.members/1000).toFixed(1)}K {t.chatMembers}</span>
            <span style={{width:3,height:3,borderRadius:'50%',background:C.fgMute}}/>
            <span style={{...T.caption,fontSize:9,color:C.primary}}>{t.chatTyping}</span>
          </div>
        </div>
        {room.live && <LiveBadge minute={room.score} size="sm" t={t}/>}
      </div>

      {/* Messages */}
      <div ref={scrollRef} style={{flex:1,overflowY:'auto',padding:'16px 14px 8px',display:'flex',flexDirection:'column',gap:12}}>
        {msgs.map(m=>(
          <div key={m.id} style={{display:'flex',gap:8,flexDirection:m.self?'row-reverse':'row',animation:'fadeSlideUp .25s ease-out both'}}>
            {!m.self && <Avatar src={m.av} size={28} div={m.div}/>}
            <div style={{maxWidth:'78%',display:'flex',flexDirection:'column',alignItems:m.self?'flex-end':'flex-start'}}>
              {!m.self && (
                <div style={{display:'flex',alignItems:'center',gap:5,marginBottom:4}}>
                  <span style={{...T.monoSm,fontSize:10,fontWeight:700,color:DIV[m.div].color}}>{m.u}</span>
                  <DivBadge div={m.div} size="sm"/>
                  <span className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute}}>{m.time}</span>
                </div>
              )}
              {m.isPick ? (
                <div style={{padding:'12px 14px',borderRadius:m.self?'18px 6px 18px 18px':'6px 18px 18px 18px',
                  background:'linear-gradient(135deg,rgba(20,231,184,.10),rgba(31,213,255,.06))',
                  border:`1px solid ${C.primary}44`,
                  borderInlineStart:`3px solid ${C.primary}`,
                  boxShadow:`0 4px 16px rgba(20,231,184,.10)`}}>
                  <div style={{display:'flex',alignItems:'center',gap:5,marginBottom:6}}>
                    <Icon name="zap" size={12} color={C.primary}/>
                    <span style={{...T.caption,fontSize:9,color:C.primary,letterSpacing:'1px'}}>{t.chatPinnedPick}</span>
                  </div>
                  <div style={{...T.titleSm,fontSize:13,color:C.fg,marginBottom:6}}>{m.pick.match}</div>
                  <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',gap:8}}>
                    <span style={{...T.body,fontSize:12,color:C.fg2}}>{m.pick.team} · <span className="force-ltr" style={{color:C.gold,fontWeight:600}}>{m.pick.odds}</span></span>
                    <span style={{...T.monoSm,fontSize:9,color:C.amber,padding:'2px 7px',borderRadius:R.xs,background:'rgba(215,151,47,.10)',border:'1px solid rgba(215,151,47,.30)'}}>{t.chatPickPending}</span>
                  </div>
                  <div style={{display:'flex',alignItems:'center',gap:5,marginTop:8}}>
                    <CoinChip value={m.pick.stake} size="sm"/>
                    <span style={{...T.caption,fontSize:9,color:C.fgMute}}>· stake</span>
                  </div>
                </div>
              ) : (
                <div style={{padding:'9px 13px',borderRadius:m.self?'18px 6px 18px 18px':'6px 18px 18px 18px',
                  background:m.self?'rgba(20,231,184,.10)':'rgba(255,255,255,.04)',
                  border:`1px solid ${m.self?'rgba(20,231,184,.22)':C.border}`,
                  borderInlineStart:!m.self?`2.5px solid ${DIV[m.div].color}`:undefined}}>
                  <span style={{...T.body,fontSize:13,color:C.fg}}>{m.msg}</span>
                </div>
              )}
              {m.self && <span className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,marginTop:3}}>{m.time}</span>}
            </div>
          </div>
        ))}
      </div>

      {/* Input */}
      <div style={{padding:'10px 14px max(20px, env(safe-area-inset-bottom))',display:'flex',gap:8,flexShrink:0,
        background:'rgba(5,14,18,.85)',backdropFilter:'blur(40px) saturate(180%)',borderTop:`1px solid ${C.border}`}}>
        <div onClick={()=>setMsgs(p=>[...p,{id:p.length+1,u:'@anouar',div:'captain',av:'https://i.pravatar.cc/80?u=me',self:true,time:'maintenant',isPick:true,pick:{match:'PSG vs Real',team:'PSG · 1',odds:'×1.85',stake:250,status:'pending'}}])} className="press" style={{width:42,height:42,borderRadius:'50%',background:'rgba(20,231,184,.10)',border:`1px solid ${C.primary}55`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',flexShrink:0}}>
          <Icon name="zap" size={18} color={C.primary}/>
        </div>
        <div style={{flex:1,display:'flex',alignItems:'center',background:'rgba(255,255,255,.04)',borderRadius:R.pill,padding:'8px 14px',border:`1px solid ${C.borderHi}`}}>
          <input value={input} onChange={e=>setInput(e.target.value)} onKeyDown={e=>e.key==='Enter'&&send()}
            placeholder={t.chatSendPh}
            style={{flex:1,background:'transparent',border:'none',outline:'none',color:C.fg,...T.body,fontSize:14,minWidth:0}}/>
        </div>
        <button onClick={send} className="press" style={{width:42,height:42,borderRadius:'50%',flexShrink:0,
          background:input.trim()?GRAD.primary:'rgba(255,255,255,.06)',border:'none',cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',
          boxShadow:input.trim()?`0 4px 16px rgba(20,231,184,.40)`:'none',transition:'background 200ms'}}>
          <Icon name="send" size={16} color={input.trim()?C.bg:C.fgMute}/>
        </button>
      </div>
    </div>
  );
}

/* ── NotifsScreen ── */
function NotifsScreen({onBack,t}){
  const groups={};
  NOTIFS.forEach(n=>{(groups[n.g]=groups[n.g]||[]).push(n);});
  const labels={today:t.notifToday,yesterday:t.notifYesterday,earlier:t.notifEarlier};
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <TopBar title={t.notifsTitle} onBack={onBack}/>
      <div style={{flex:1,overflowY:'auto',padding:'4px 14px 32px',display:'flex',flexDirection:'column',gap:14}}>
        {Object.keys(groups).map(g=>(
          <section key={g}>
            <div style={{...T.caption,fontSize:10,color:C.fgMute,marginBottom:8,padding:'0 4px',letterSpacing:'.8px'}}>{labels[g]||g}</div>
            <LGTile level="tile" radius={R.md} padding={0}>
              {groups[g].map((n,i)=>(
                <div key={n.id} className="press" style={{padding:'12px 14px',display:'flex',alignItems:'center',gap:12,borderTop:i>0?`1px solid ${C.border}`:'none',cursor:'pointer'}}>
                  <div style={{width:36,height:36,borderRadius:R.sm,background:`${n.color}14`,border:`1px solid ${n.color}33`,display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0}}>
                    <Icon name={n.icon} size={16} color={n.color}/>
                  </div>
                  <div style={{flex:1,minWidth:0}}>
                    <div style={{...T.bodyMd,fontSize:13,color:C.fg}}>{n.title}</div>
                    <div style={{...T.bodySm,fontSize:12,color:C.fgMute,marginTop:2}}>{n.body}</div>
                  </div>
                  <span className="force-ltr" style={{...T.caption,fontSize:9,color:C.fgMute,flexShrink:0}}>{n.time}</span>
                </div>
              ))}
            </LGTile>
          </section>
        ))}
      </div>
    </div>
  );
}

/* ── Dynamic Island (iOS 26 morphing notch) — §3 + brief subtle touch ── */
/* States: 'idle' | 'live' | 'streak' | 'coin' */
function DynamicIsland({state='idle',data,t}){
  /* Static base shape — 120×32 collapsing. When state ≠ idle, expands. */
  const expand=state!=='idle';
  return (
    <div className="rs" style={{
      position:'absolute',top:11,left:'50%',transform:'translateX(-50%)',zIndex:55,
      minWidth:expand?180:120,
      height:state==='live-large'?56:32,
      borderRadius:state==='live-large'?22:99,
      background:'#000',
      display:'flex',alignItems:'center',justifyContent:'center',
      padding:expand?'0 12px':0,
      gap:8,
      transition:'min-width 380ms cubic-bezier(.34,1.56,.64,1),height 380ms cubic-bezier(.34,1.56,.64,1),border-radius 380ms cubic-bezier(.34,1.56,.64,1),padding 380ms cubic-bezier(.34,1.56,.64,1)',
      pointerEvents:'none',
      boxShadow:expand?'0 8px 20px rgba(0,0,0,.6),inset 0 0 0 1px rgba(255,255,255,.06)':'none',
    }}>
      {state==='live' && data && (
        <div style={{display:'flex',alignItems:'center',gap:8,animation:'diMorph .5s cubic-bezier(.34,1.56,.64,1)'}}>
          <span style={{position:'relative',width:6,height:6,display:'inline-block'}}>
            <span style={{position:'absolute',inset:0,borderRadius:'50%',background:C.live}}/>
            <span style={{position:'absolute',inset:-2,borderRadius:'50%',border:`1.5px solid ${C.live}`,animation:'liveRing 2s ease-out infinite'}}/>
          </span>
          <span className="force-ltr" style={{...T.monoSm,fontSize:10,color:C.live,fontWeight:700,letterSpacing:'.8px'}}>{t?.diMatchLive||'LIVE'}</span>
          <span className="force-ltr" style={{...T.mono,fontSize:11,color:C.fg,fontWeight:700}}>{data.h} {data.score[0]}-{data.score[1]} {data.a}</span>
          <span className="force-ltr" style={{...T.monoSm,fontSize:10,color:C.fgMute}}>{data.min}'</span>
        </div>
      )}
      {state==='streak' && data && (
        <div style={{display:'flex',alignItems:'center',gap:6,animation:'diMorph .5s cubic-bezier(.34,1.56,.64,1)'}}>
          <span style={{fontSize:16,filter:'drop-shadow(0 0 6px rgba(215,151,47,.7))'}}>🔥</span>
          <span className="force-ltr" style={{...T.mono,fontSize:12,color:C.amber,fontWeight:700}}>+1 {t?.diStreak||'STREAK'}</span>
          <span className="force-ltr" style={{...T.mono,fontSize:12,color:C.fg,fontWeight:700}}>· {data.days}</span>
        </div>
      )}
      {state==='coin' && data && (
        <div style={{display:'flex',alignItems:'center',gap:6,animation:'diMorph .5s cubic-bezier(.34,1.56,.64,1)'}}>
          <CoinIcon size={16}/>
          <span className="force-ltr" style={{...T.mono,fontSize:12,color:C.gold,fontWeight:700}}>+{data.amount}</span>
        </div>
      )}
    </div>
  );
}

window.ChatRoomsScreen=ChatRoomsScreen;
window.ChatRoomScreen=ChatRoomScreen;
window.NotifsScreen=NotifsScreen;
window.DynamicIsland=DynamicIsland;
