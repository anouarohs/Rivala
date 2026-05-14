/* ─── RIVALA v11 — PRIMITIVES (fixes v10 bugs) ────────────────────── */

/* ── Stadium / aurora background ── */
function StadiumBg({intensity=1,timeOfDay='night'}){
  return (<div className="rs" style={{position:'absolute',inset:0,zIndex:0,pointerEvents:'none',opacity:intensity,
    background:timeOfDay==='day'
      ?'radial-gradient(ellipse 90% 50% at 50% 0%,rgba(31,213,255,.10),transparent 60%),radial-gradient(ellipse 70% 60% at 30% 100%,rgba(20,231,184,.08),transparent 60%)'
      :'radial-gradient(ellipse 90% 55% at 80% 0%,rgba(20,231,184,.16),transparent 60%),radial-gradient(ellipse 70% 50% at 0% 100%,rgba(31,213,255,.10),transparent 60%),radial-gradient(ellipse 60% 40% at 50% 60%,rgba(245,197,24,.04),transparent 60%)',
    animation:'auroraDrift 24s ease-in-out infinite alternate'}}/>);
}

/* Specular overlay (glass top-light) */
function Specular({radius=12}){
  return <div style={{position:'absolute',inset:0,borderRadius:radius,pointerEvents:'none',
    background:'linear-gradient(135deg,rgba(255,255,255,.16) 0%,rgba(255,255,255,0) 32%,rgba(255,255,255,0) 100%)',
    mixBlendMode:'overlay',opacity:.7,zIndex:1}}/>;
}

/* ── LGTile — 4 levels per §2.6 ── */
function LGTile({level='tile',padding=14,radius=12,style,children,onClick,className=''}){
  const map={
    subtle:'lg-subtle', tile:'lg-tile', heavy:'lg-heavy', accent:'lg-accent', gold:'lg-gold',
  };
  const cls=map[level]||'lg-tile';
  return (
    <div onClick={onClick} className={cls+' '+className} style={{padding,borderRadius:radius,position:'relative',cursor:onClick?'pointer':'default',...style}}>
      <Specular radius={radius}/>
      <div style={{position:'relative',zIndex:2}}>{children}</div>
    </div>
  );
}

/* ── Button ── */
function Btn({variant='primary',size='md',onClick,children,disabled,style,icon,full}){
  const sizes={sm:{h:36,fs:13,px:14},md:{h:46,fs:14,px:18},lg:{h:54,fs:15,px:22}};
  const s=sizes[size];
  const variants={
    primary:{background:GRAD.primary,color:C.bg,fontWeight:700,boxShadow:'0 8px 24px rgba(20,231,184,.30),inset 0 1px 0 rgba(255,255,255,.4)'},
    secondary:{background:'rgba(255,255,255,.06)',color:C.fg,fontWeight:600,border:`1px solid ${C.borderHi}`},
    ghost:{background:'transparent',color:C.fg2,fontWeight:600,border:`1px solid ${C.border}`},
    gold:{background:GRAD.gold,color:'#1F1500',fontWeight:700,boxShadow:'0 8px 24px rgba(212,175,55,.30),inset 0 1px 0 rgba(255,255,255,.5)'},
    danger:{background:'rgba(224,69,91,.12)',color:C.loss,fontWeight:600,border:`1px solid rgba(224,69,91,.35)`},
    dark:{background:'#0A0A0A',color:'#fff',fontWeight:600,border:'1px solid rgba(255,255,255,.18)'},
    light:{background:'#fff',color:'#111',fontWeight:600},
  };
  return (
    <button disabled={disabled} onClick={onClick} className="press" style={{
      height:s.h,padding:`0 ${s.px}px`,borderRadius:R.pill,border:'none',cursor:disabled?'not-allowed':'pointer',
      fontSize:s.fs,fontFamily:"'Space Grotesk',sans-serif",letterSpacing:'.1px',
      width:full?'100%':'auto',display:'inline-flex',alignItems:'center',justifyContent:'center',gap:8,
      opacity:disabled?.5:1,transition:'transform 100ms,filter 200ms',position:'relative',overflow:'hidden',
      ...variants[variant],...style}}>
      {icon}{children}
    </button>
  );
}

/* ── Logo R — Variant A (R + ball top-right) ── */
function LogoR({size=32,color=C.primary}){
  return (
    <svg width={size} height={size} viewBox="0 0 64 64" style={{flexShrink:0,filter:`drop-shadow(0 0 12px ${color}55)`}}>
      <defs>
        <linearGradient id="rGradV11" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor={C.primaryHi}/><stop offset="1" stopColor={C.accent}/>
        </linearGradient>
        <radialGradient id="ballGradV11" cx=".35" cy=".35">
          <stop offset="0" stopColor="#fff"/><stop offset="1" stopColor="#D4DAE1"/>
        </radialGradient>
      </defs>
      {/* The R glyph — geometric */}
      <path d="M14 56 V12 H34 a12 12 0 0 1 0 24 H26 l16 20 H32 L17 36 H22 V28 H32 a4 4 0 0 0 0 -8 H22 V56 Z"
        fill="url(#rGradV11)"/>
      {/* Soccer ball top-right */}
      <g transform="translate(40,4)">
        <circle cx="10" cy="10" r="10" fill="url(#ballGradV11)" stroke="#0A0A0A" strokeWidth=".5"/>
        <polygon points="10,4 14,7 12.5,12 7.5,12 6,7" fill="#0A0A0A"/>
        <line x1="10" y1="0" x2="10" y2="4" stroke="#0A0A0A" strokeWidth=".4"/>
        <line x1="2" y1="6.5" x2="6" y2="7" stroke="#0A0A0A" strokeWidth=".4"/>
        <line x1="18" y1="6.5" x2="14" y2="7" stroke="#0A0A0A" strokeWidth=".4"/>
        <line x1="5" y1="17" x2="7.5" y2="12" stroke="#0A0A0A" strokeWidth=".4"/>
        <line x1="15" y1="17" x2="12.5" y2="12" stroke="#0A0A0A" strokeWidth=".4"/>
      </g>
    </svg>
  );
}

/* ── Logo wordmark RIVALA ── */
function Wordmark({size=28,withMark=true}){
  return (
    <div style={{display:'inline-flex',alignItems:'center',gap:10}}>
      {withMark && <LogoR size={size*1.2}/>}
      <span style={{fontFamily:"'Anton',sans-serif",fontWeight:400,fontSize:size,fontStyle:'italic',letterSpacing:'-1.2px',
        background:'linear-gradient(135deg,#FFFFFF 0%,#14E7B8 60%,#1FD5FF 100%)',
        WebkitBackgroundClip:'text',WebkitTextFillColor:'transparent',
        filter:'drop-shadow(0 0 14px rgba(20,231,184,.40))'}}>RIVALA</span>
    </div>
  );
}

/* ── Coin Icon — gold disc with R (used everywhere) ── */
function CoinIcon({size=18}){
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" style={{flexShrink:0,display:'block'}}>
      <defs>
        <radialGradient id={`coinR${size}`} cx=".35" cy=".35">
          <stop offset="0" stopColor="#FFE36A"/>
          <stop offset=".6" stopColor="#F5C518"/>
          <stop offset="1" stopColor="#A0801A"/>
        </radialGradient>
      </defs>
      <circle cx="12" cy="12" r="11" fill={`url(#coinR${size})`} stroke="#5C3F0A" strokeWidth=".5"/>
      <circle cx="12" cy="12" r="9" fill="none" stroke="rgba(0,0,0,.18)" strokeWidth=".5"/>
      <text x="12" y="16.5" textAnchor="middle" fontFamily="Anton,sans-serif" fontSize="14" fontWeight="900" fill="#5C3F0A">R</text>
    </svg>
  );
}

function CoinChip({value,size='md',color}){
  const sz=size==='lg'?22:size==='sm'?14:18;
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:6,whiteSpace:'nowrap'}}>
      <CoinIcon size={sz}/>
      {value!=null?<span className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:sz*.78,color:color||C.gold}}>{value.toLocaleString()}</span>:null}
    </span>
  );
}

/* ── Streak Flame ── */
function StreakChip({days=7,size='md'}){
  const sz=size==='lg'?32:size==='sm'?20:26;
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:6}}>
      <span style={{fontSize:sz,lineHeight:1,filter:`drop-shadow(0 0 ${sz/3}px rgba(215,151,47,.6))`,animation:'flameDance 1.6s ease-in-out infinite'}}>🔥</span>
      <span className="force-ltr" style={{...T.mono,fontWeight:700,fontSize:sz*.65,color:C.amber}}>{days}</span>
    </span>
  );
}

/* ── LiveBadge — §3.3 — dot+ring+label+minute ── */
function LiveBadge({minute,size='md',hideLabel=false,t}){
  const sz=size==='lg'?10:size==='sm'?6:8;
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:8,padding:'4px 10px',borderRadius:R.pill,
      background:'rgba(255,71,87,.10)',border:'1px solid rgba(255,71,87,.32)'}}>
      <span style={{position:'relative',width:sz,height:sz,display:'inline-block',flexShrink:0}}>
        <span style={{position:'absolute',inset:0,borderRadius:'50%',background:C.live}}/>
        <span className="rs" style={{position:'absolute',inset:-2,borderRadius:'50%',border:`2px solid ${C.live}`,animation:'liveRing 2s ease-out infinite'}}/>
      </span>
      {!hideLabel && <span className="force-ltr" style={{...T.monoSm,color:C.live,fontWeight:700}}>{(t&&t.live2)||'LIVE'}</span>}
      {minute!=null && <span className="force-ltr" style={{...T.monoSm,color:C.fg,fontWeight:700}}>{minute}'</span>}
    </span>
  );
}

/* ── Crest (simple team mark) ── */
function Crest({code,c,c2,size=44}){
  return (
    <div style={{width:size,height:size,borderRadius:'50%',
      background:`linear-gradient(135deg,${c} 0%,${c2||c} 100%)`,
      display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0,
      boxShadow:`0 4px 16px ${c}55,inset 0 1px 0 rgba(255,255,255,.3),inset 0 -2px 8px rgba(0,0,0,.4)`,
      border:'1px solid rgba(255,255,255,.18)'}}>
      <span className="force-ltr" style={{fontFamily:"'Anton',sans-serif",fontSize:size*.34,color:'#fff',letterSpacing:'.5px',textShadow:'0 1px 2px rgba(0,0,0,.4)'}}>{code}</span>
    </div>
  );
}

/* ── Division Badge ── */
function DivBadge({div='captain',size='sm'}){
  const d=DIV[div]||DIV.captain;
  const fs=size==='lg'?12:size==='md'?11:10;
  const px=size==='lg'?'5px 12px':size==='md'?'4px 10px':'3px 8px';
  const isIcon=div==='icon';
  return (
    <span style={{display:'inline-flex',alignItems:'center',gap:6,padding:px,borderRadius:R.pill,
      background:isIcon?'#0A0A0A':'rgba(0,0,0,.32)',
      border:`1px solid ${isIcon?C.gold:d.color}66`,
      boxShadow:`0 0 10px ${d.color}22`}}>
      <span style={{width:6,height:6,borderRadius:'50%',background:d.grad,boxShadow:`0 0 6px ${d.color}aa`}}/>
      <span style={{...T.caption,fontSize:fs,color:isIcon?C.gold:d.color}}>{d.label}</span>
    </span>
  );
}

/* ── Avatar with optional division ring ── */
function Avatar({src,size=40,div,verified}){
  const d=div?DIV[div]:null;
  return (
    <div style={{position:'relative',width:size,height:size,flexShrink:0}}>
      <div style={{width:size,height:size,borderRadius:'50%',overflow:'hidden',
        boxShadow:d?`0 0 0 2px ${d.color}cc,0 0 14px ${d.color}55`:`0 0 0 2px ${C.border}`,
        background:C.surface3}}>
        {src && <img src={src} alt="" style={{width:'100%',height:'100%',objectFit:'cover'}}/>}
      </div>
      {verified && <div style={{position:'absolute',right:-2,bottom:-2,width:Math.max(14,size*.32),height:Math.max(14,size*.32),borderRadius:'50%',background:C.bg,display:'flex',alignItems:'center',justifyContent:'center',border:`2px solid ${C.bg}`}}>
        <Icon name="badge-check" size={Math.max(12,size*.30)} color={C.primary}/>
      </div>}
    </div>
  );
}

/* ── TopBar — sticky on scroll ── */
function TopBar({title,onBack,right,subtitle,scrolled}){
  return (
    <div style={{position:'sticky',top:0,zIndex:20,padding:'52px 16px 12px',display:'flex',alignItems:'center',gap:10,
      background:scrolled?'rgba(8,19,26,.72)':'linear-gradient(180deg,rgba(5,14,18,.92) 0%,rgba(5,14,18,.4) 80%,transparent 100%)',
      backdropFilter:scrolled?'blur(40px) saturate(180%)':'blur(16px)',
      borderBottom:scrolled?`1px solid ${C.border}`:'1px solid transparent'}}>
      {onBack && (
        <div onClick={onBack} className="press" style={{width:40,height:40,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',color:C.fg}}>
          <Icon name="chevron-left" size={18} color={C.fg}/>
        </div>
      )}
      <div style={{flex:1,minWidth:0}}>
        <div style={{...T.title,color:C.fg,overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap'}}>{title}</div>
        {subtitle && <div style={{...T.bodySm,color:C.fgMute,marginTop:2}}>{subtitle}</div>}
      </div>
      {right}
    </div>
  );
}

/* ── TabBar — §3.1 FIX — Lucide icons, slide-bar indicator, 11px label ── */
function TabBar({tab,onTab,onPredict,t}){
  /* 4 tabs + FAB Predict in the middle */
  const tabs=[
    {k:'home',l:t.home,icon:'home'},
    {k:'live',l:t.live,icon:'radio'},
    {k:'tipsters',l:t.tipsters,icon:'users'},
    {k:'profile',l:t.profile,icon:'user'},
  ];
  return (
    <div style={{position:'absolute',bottom:0,left:0,right:0,zIndex:40,
      paddingBottom:'max(20px, env(safe-area-inset-bottom))',
      paddingLeft:12,paddingRight:12,
      pointerEvents:'none'}}>
      <div style={{position:'relative',pointerEvents:'auto'}}>
        {/* FAB — Predict button, floats above tab bar centered */}
        <div onClick={onPredict} className="press" style={{
          position:'absolute',left:'50%',top:-30,transform:'translateX(-50%)',
          width:60,height:60,borderRadius:'50%',background:GRAD.primary,
          display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',
          boxShadow:`0 12px 32px rgba(20,231,184,.45),inset 0 2px 0 rgba(255,255,255,.45),0 0 0 5px ${C.bg}`,
          zIndex:2,
        }}>
          <Icon name="target" size={28} color={C.bg} stroke={2.5}/>
        </div>
        <div className="lg-heavy" style={{display:'flex',alignItems:'flex-start',justifyContent:'space-between',padding:'10px 6px 8px',borderRadius:R.xxl,
          background:'rgba(8,19,26,.78)',backdropFilter:'blur(50px) saturate(200%)',
          border:`1px solid ${C.borderHi}`,
          boxShadow:'0 12px 36px rgba(0,0,0,.50),inset 0 1px 0 rgba(255,255,255,.14)'}}>
          {tabs.slice(0,2).map(tb=><TabBarItem key={tb.k} {...tb} active={tab===tb.k} onClick={()=>onTab(tb.k)}/>)}
          {/* spacer for FAB */}
          <div style={{width:60,flexShrink:0}}/>
          {tabs.slice(2).map(tb=><TabBarItem key={tb.k} {...tb} active={tab===tb.k} onClick={()=>onTab(tb.k)}/>)}
        </div>
      </div>
    </div>
  );
}

function TabBarItem({l,icon,active,onClick}){
  return (
    <div onClick={onClick} className="press" style={{flex:1,minWidth:48,minHeight:48,
      display:'flex',flexDirection:'column',alignItems:'center',gap:4,padding:'6px 4px',
      cursor:'pointer',position:'relative'}}>
      {/* slide-bar indicator on top */}
      <div style={{position:'absolute',top:0,left:'50%',transform:`translateX(-50%) scaleX(${active?1:0})`,
        width:24,height:3,background:GRAD.primary,borderRadius:99,
        boxShadow:active?'0 0 8px rgba(20,231,184,.55)':'none',
        transition:'transform 200ms cubic-bezier(.34,1.56,.64,1)',transformOrigin:'center'}}/>
      <Icon name={icon} size={22} color={active?C.primary:C.fgMute} stroke={2}/>
      <span style={{...T.caption,fontSize:10,color:active?C.fg:C.fgMute,letterSpacing:'.8px'}}>{l}</span>
    </div>
  );
}

/* ── StatusBar (iOS) ── */
function StatusBar(){
  return (
    <div style={{position:'absolute',top:0,left:0,right:0,height:47,zIndex:50,display:'flex',alignItems:'flex-end',justifyContent:'space-between',padding:'0 28px 8px',pointerEvents:'none'}}>
      <span className="force-ltr" style={{...T.mono,fontSize:14,color:C.fg,fontWeight:700}}>9:41</span>
      <div style={{position:'absolute',top:11,left:'50%',transform:'translateX(-50%)',width:120,height:32,borderRadius:99,background:'#000'}}/>
      <div style={{display:'flex',alignItems:'center',gap:6}}>
        <svg width="17" height="11" fill={C.fg}><rect x="0" y="7" width="3" height="4" rx="1"/><rect x="5" y="5" width="3" height="6" rx="1"/><rect x="10" y="2" width="3" height="9" rx="1"/></svg>
        <svg width="27" height="12"><rect x="0" y="0" width="22" height="12" rx="3" fill="none" stroke={C.fg} strokeOpacity=".4"/><rect x="2" y="2" width="18" height="8" rx="1.5" fill={C.fg}/><rect x="23" y="4" width="2" height="4" rx="1" fill={C.fg} fillOpacity=".4"/></svg>
      </div>
    </div>
  );
}
function HomeIndicator(){
  return <div style={{position:'absolute',bottom:8,left:'50%',transform:'translateX(-50%)',width:134,height:5,borderRadius:99,background:C.fg,opacity:.85,zIndex:60,pointerEvents:'none'}}/>;
}

/* ── Chip ── */
function Chip({active,onClick,children,icon,style}){
  return (
    <div onClick={onClick} className="press" style={{
      display:'inline-flex',alignItems:'center',gap:6,
      padding:'7px 12px',borderRadius:R.pill,
      background:active?'rgba(20,231,184,.14)':'rgba(255,255,255,.04)',
      border:`1px solid ${active?'rgba(20,231,184,.40)':C.border}`,
      color:active?C.primary:C.fg2,
      ...T.caption,fontSize:11,cursor:onClick?'pointer':'default',whiteSpace:'nowrap',
      ...style}}>
      {icon}{children}
    </div>
  );
}

/* ── SectionHeader ── */
function SectionHeader({title,action,onAction}){
  return (
    <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',marginBottom:10,padding:'0 2px'}}>
      <span style={{...T.caption,color:C.fgMute,fontSize:11,letterSpacing:'.8px'}}>{title}</span>
      {action && <span onClick={onAction} className="press" style={{...T.caption,color:C.primary,fontSize:11,cursor:'pointer'}}>{action} ›</span>}
    </div>
  );
}

/* ── Sponsored label ── */
function SponsoredTag({t}){
  return <span style={{...T.caption,fontSize:9,color:C.amber,padding:'2px 6px',borderRadius:4,background:'rgba(215,151,47,.10)',border:`1px solid rgba(215,151,47,.30)`,letterSpacing:'1.2px'}}>{t.sponsored}</span>;
}

/* ── MatchCard — banner with photo bg ── */
function MatchCard({m,onTap,t,large=false}){
  const tH=TEAMS[m.h]||{n:m.h,c:'#333'},tA=TEAMS[m.a]||{n:m.a,c:'#333'};
  return (
    <div onClick={onTap} className="press" style={{position:'relative',borderRadius:R.lg,overflow:'hidden',cursor:'pointer',
      height:large?180:148,
      boxShadow:`0 16px 36px rgba(0,0,0,.45),0 0 0 1px ${m.status==='live'?'rgba(255,71,87,.28)':m.derby?'rgba(212,175,55,.28)':'rgba(20,231,184,.18)'}`}}>
      <div style={{position:'absolute',inset:0,backgroundImage:`url(${m.img})`,backgroundSize:'cover',backgroundPosition:'center',transform:'scale(1.05)'}}/>
      <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(5,14,18,.40) 0%,rgba(5,14,18,.88) 100%)'}}/>
      <Specular radius={R.lg}/>
      <div style={{position:'relative',zIndex:2,height:'100%',padding:14,display:'flex',flexDirection:'column',justifyContent:'space-between'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
          {m.status==='live'
            ? <LiveBadge minute={m.min} size="sm" t={t}/>
            : <span style={{...T.monoSm,color:C.accent,padding:'4px 10px',borderRadius:R.pill,background:'rgba(31,213,255,.10)',border:'1px solid rgba(31,213,255,.30)'}}>⏱ {m.kickoff}</span>
          }
          <span style={{...T.caption,color:m.derby?C.gold:C.fgMute,fontSize:9}}>{m.league}</span>
        </div>
        <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:8}}>
          <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
            <Crest code={m.h} c={tH.c} c2={tH.c2} size={large?44:38}/>
            <div style={{...T.titleSm,fontSize:12,color:C.fg}}>{m.h}</div>
          </div>
          <div style={{textAlign:'center'}}>
            {m.status==='live'
              ? <div className="force-ltr rs" style={{...T.monoXl,fontSize:large?52:42,color:C.fg,animation:'scoreGlow 3s ease-in-out infinite'}}>
                  {m.score[0]}<span style={{color:C.fgDim,margin:'0 6px'}}>·</span>{m.score[1]}
                </div>
              : <div style={{fontFamily:"'Anton',sans-serif",fontSize:large?22:18,color:C.accent,letterSpacing:'2px'}}>VS</div>
            }
          </div>
          <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
            <Crest code={m.a} c={tA.c} c2={tA.c2} size={large?44:38}/>
            <div style={{...T.titleSm,fontSize:12,color:C.fg}}>{m.a}</div>
          </div>
        </div>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',gap:8}}>
          <div style={{display:'flex',alignItems:'center',gap:8}}>
            <span style={{...T.caption,color:C.fgMute,fontSize:9,display:'inline-flex',alignItems:'center',gap:4}}>
              <Icon name="eye" size={10} color={C.fgMute} stroke={2}/> <span className="force-ltr">{(m.watching/1000|0)||0}k</span>
            </span>
            <span style={{...T.caption,color:C.primary,fontSize:9,display:'inline-flex',alignItems:'center',gap:4}}>
              <Icon name="target" size={10} color={C.primary} stroke={2}/> <span className="force-ltr">{(m.locking/1000|0)||0}k</span>
            </span>
          </div>
          <Icon name="chevron-right" size={14} color={C.primary} className="flip-rtl"/>
        </div>
      </div>
    </div>
  );
}

/* ── Confetti / RingBurst (carried from v10 but cleaner) ── */
function Confetti({count=24,colors,big=false}){
  const cs=colors||[C.primary,C.accent,C.gold];
  return (
    <div style={{position:'absolute',inset:0,zIndex:90,pointerEvents:'none',overflow:'hidden'}}>
      {Array.from({length:count},(_,i)=>{
        const cx=(Math.random()-.5)*340;
        const dx=(Math.random()-.5)*120;
        const c=cs[i%cs.length];
        return <div key={i} style={{position:'absolute',top:'40%',left:'50%',width:6,height:big?14:10,background:c,borderRadius:1,
          ['--cx']:`${cx}px`,['--cdx']:`${dx}px`,
          animation:`confettiFall ${1.2+Math.random()*.9}s cubic-bezier(.2,.5,.6,1) ${Math.random()*.3}s forwards`}}/>;
      })}
    </div>
  );
}

/* ── Toast ── */
function Toast({msg,kind='info',onClose}){
  useEffect(()=>{const id=setTimeout(()=>onClose?.(),2400);return()=>clearTimeout(id);},[]);
  const color=kind==='error'?C.loss:kind==='success'?C.profit:C.primary;
  return (
    <div style={{position:'absolute',top:60,left:'50%',transform:'translateX(-50%)',zIndex:200,padding:'10px 16px',
      background:'rgba(8,19,26,.88)',backdropFilter:'blur(30px)',border:`1px solid ${color}55`,
      borderRadius:R.pill,boxShadow:`0 8px 24px rgba(0,0,0,.4),0 0 0 1px ${color}22`,
      display:'flex',alignItems:'center',gap:8,...T.bodySm,color:C.fg,animation:'popIn .3s cubic-bezier(.34,1.56,.64,1)'}}>
      <span style={{width:8,height:8,borderRadius:'50%',background:color,boxShadow:`0 0 8px ${color}`}}/>
      {msg}
    </div>
  );
}

window.StadiumBg=StadiumBg;window.Specular=Specular;
window.LGTile=LGTile;window.Btn=Btn;
window.LogoR=LogoR;window.Wordmark=Wordmark;window.CoinIcon=CoinIcon;window.CoinChip=CoinChip;
window.StreakChip=StreakChip;window.LiveBadge=LiveBadge;
window.Crest=Crest;window.DivBadge=DivBadge;window.Avatar=Avatar;
window.TopBar=TopBar;window.TabBar=TabBar;
window.StatusBar=StatusBar;window.HomeIndicator=HomeIndicator;
window.Chip=Chip;window.SectionHeader=SectionHeader;window.SponsoredTag=SponsoredTag;
window.MatchCard=MatchCard;window.Confetti=Confetti;window.Toast=Toast;
