/* ─── v4 AURORA — PRIMITIVES ──────────────────────────────────── */

/* Aurora background — multi-layer radial gradients drifting */
function AuroraBackground(){
  return (<>
    <div className="reduce-static" style={{position:'absolute',inset:0,pointerEvents:'none',zIndex:0,
      background:'radial-gradient(ellipse 80% 60% at 80% 0%,rgba(20,231,184,.10),transparent 60%),radial-gradient(ellipse 70% 50% at 0% 100%,rgba(31,213,255,.08),transparent 60%),radial-gradient(ellipse 60% 40% at 50% 50%,rgba(164,110,240,.05),transparent 60%)',
      animation:'auroraDrift 24s ease-in-out infinite alternate'}}/>
    <svg style={{position:'absolute',inset:0,width:'100%',height:'100%',pointerEvents:'none',opacity:.025,zIndex:0}}>
      <defs><pattern id="hex" width="56" height="48" patternUnits="userSpaceOnUse">
        <polygon points="28,4 52,18 52,42 28,56 4,42 4,18" fill="none" stroke="#14E7B8" strokeWidth=".8"/>
      </pattern></defs>
      <rect width="100%" height="100%" fill="url(#hex)"/>
    </svg>
  </>);
}

function Spotlight({intensity=.35,top=0}){
  return (<div className="reduce-static" style={{position:'absolute',top,left:'50%',transform:'translateX(-50%)',
    width:'85%',height:'58%',pointerEvents:'none',zIndex:1,
    background:`radial-gradient(ellipse 50% 100% at 50% 0%,rgba(20,231,184,${intensity}) 0%,rgba(20,231,184,${intensity*.35}) 25%,rgba(20,231,184,0) 65%)`,
    filter:'blur(20px)',animation:'spotlightPulse 6s ease-in-out infinite alternate'}}/>);
}

/* Logo — SVG inline, scalable, glow controllable */
function RivalaLogo({size='md',mode='lockup',glow=true}){
  const sz={xs:14,sm:18,md:28,lg:42,xl:64}[size]??28;
  const ball=Math.round(sz*.88);
  const Mark = (
    <svg width={ball} height={ball} viewBox="0 0 32 32" style={{flexShrink:0,filter:glow?'drop-shadow(0 0 12px rgba(20,231,184,.55))':'none'}} aria-hidden="true">
      <polygon points="16,2 28,9 28,23 16,30 4,23 4,9" fill="rgba(20,231,184,.16)" stroke="#14E7B8" strokeWidth="1.6"/>
      <polygon points="16,8 22,11.5 22,18.5 16,22 10,18.5 10,11.5" fill="#14E7B8" opacity=".25"/>
      <circle cx="16" cy="15" r="3.4" fill="#14E7B8"/>
      <line x1="16" y1="2" x2="16" y2="8" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
      <line x1="28" y1="9" x2="22" y2="11.5" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
      <line x1="28" y1="23" x2="22" y2="18.5" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
      <line x1="16" y1="30" x2="16" y2="22" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
      <line x1="4" y1="23" x2="10" y2="18.5" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
      <line x1="4" y1="9" x2="10" y2="11.5" stroke="#14E7B8" strokeWidth="1" opacity=".5"/>
    </svg>
  );
  if(mode==='mark') return Mark;
  const Word = (
    <span style={{fontFamily:"'Space Grotesk',sans-serif",fontWeight:800,fontSize:sz,fontStyle:'italic',letterSpacing:'-1.2px',lineHeight:.95,
      background:'linear-gradient(135deg,#FFFFFF 0%,#14E7B8 60%,#1FD5FF 100%)',
      WebkitBackgroundClip:'text',WebkitTextFillColor:'transparent',backgroundClip:'text',
      filter:glow?'drop-shadow(0 0 14px rgba(20,231,184,.45))':'none'}}>RIVALA</span>
  );
  if(mode==='wordmark') return Word;
  return (
    <div style={{display:'flex',alignItems:'center',gap:Math.round(sz*.28)}}>
      {Mark}{Word}
    </div>
  );
}

/* Liquid Glass Tile */
function LGTile({level='standard',glow,padding=16,style={},children,onClick,...rest}){
  const cls = level==='heavy'?'lg-heavy':level==='subtle'?'lg-subtle':level==='accent'?'lg-accent':'lg-tile';
  return (<div className={cls} style={{padding,position:'relative',transition:`transform 150ms ${M.ease}`,...style}} onClick={onClick} {...rest}>
    {children}
    {glow && <div style={{position:'absolute',inset:0,borderRadius:'inherit',pointerEvents:'none',boxShadow:`0 0 32px ${glow}`,opacity:.5}}/>}
  </div>);
}

/* Liquid Glass Button */
function LGButton({variant='primary',children,onClick,icon,disabled,style={},loading,full}){
  const v = {
    primary:{background:'linear-gradient(135deg,#22F5C7 0%,#14E7B8 100%)',color:'#001813',
      boxShadow:'0 0 32px rgba(20,231,184,.45),inset 0 1px 0 rgba(255,255,255,.4),inset 0 -1px 0 rgba(0,0,0,.2)',
      border:'1px solid rgba(20,231,184,.6)'},
    secondary:{background:'rgba(255,255,255,.08)',color:T.fg,backdropFilter:'blur(40px) saturate(180%)',WebkitBackdropFilter:'blur(40px) saturate(180%)',border:'1px solid rgba(255,255,255,.14)',boxShadow:'inset 0 1px 0 rgba(255,255,255,.12)'},
    ghost:{background:'transparent',color:T.fg2,border:'1px solid transparent'},
    destructive:{background:'rgba(217,54,54,.15)',color:'#FF8888',border:'1px solid rgba(217,54,54,.4)',backdropFilter:'blur(20px)',WebkitBackdropFilter:'blur(20px)'},
  }[variant];
  const [press,setPress] = useState(false);
  return (<button onClick={onClick} disabled={disabled||loading}
    onMouseDown={()=>setPress(true)} onMouseUp={()=>setPress(false)} onMouseLeave={()=>setPress(false)}
    onTouchStart={()=>{setPress(true);if(navigator.vibrate)navigator.vibrate(8);}} onTouchEnd={()=>setPress(false)}
    style={{minHeight:48,padding:'0 22px',borderRadius:R.md,fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:14,letterSpacing:.3,
      display:'inline-flex',alignItems:'center',justifyContent:'center',gap:8,cursor:'pointer',
      transition:`all 150ms ${M.ease}`,transform:press?'scale(.97)':'scale(1)',
      opacity:disabled?.45:1,width:full?'100%':'auto',whiteSpace:'nowrap',...v,...style}}>
    {loading ? <div style={{width:16,height:16,border:'2px solid currentColor',borderTopColor:'transparent',borderRadius:'50%',animation:'spinSlow .8s linear infinite'}}/> : icon}
    {children}
  </button>);
}

/* Bottom Sheet */
function LGSheet({open,onClose,children,height='86%'}){
  if(!open) return null;
  return (<div style={{position:'absolute',inset:0,zIndex:50,display:'flex',alignItems:'flex-end'}}>
    <div onClick={onClose} style={{position:'absolute',inset:0,background:'rgba(0,0,0,.55)',backdropFilter:'blur(8px)',WebkitBackdropFilter:'blur(8px)',animation:'fadeUp 250ms ease'}}/>
    <div className="lg-heavy" style={{position:'relative',width:'100%',height,borderRadius:'24px 24px 0 0',
      animation:`sheetUp 350ms ${M.ease}`,padding:'12px 20px 28px',display:'flex',flexDirection:'column',overflow:'hidden'}}>
      <div style={{width:40,height:5,borderRadius:99,background:'rgba(255,255,255,.18)',margin:'4px auto 12px'}}/>
      {children}
    </div>
  </div>);
}

/* Division Badge — hex */
function DivisionBadge({division='captain',size='md',label}){
  const sz={xs:18,sm:24,md:32,lg:48,xl:72}[size]??32;
  const c = T.div[division]||T.primary;
  return (<div style={{display:'inline-flex',flexDirection:'column',alignItems:'center',gap:4}}>
    <div style={{width:sz,height:sz,position:'relative',display:'flex',alignItems:'center',justifyContent:'center'}}>
      <svg width={sz} height={sz} viewBox="0 0 32 32" style={{position:'absolute',inset:0,filter:`drop-shadow(0 0 8px ${c}88)`}} aria-hidden="true">
        <polygon points="16,2 28,9 28,23 16,30 4,23 4,9" fill={`${c}28`} stroke={c} strokeWidth="2"/>
        <polygon points="16,7 23,11 23,21 16,25 9,21 9,11" fill={c} opacity=".25"/>
      </svg>
      <span style={{position:'relative',fontFamily:"'Space Grotesk',sans-serif",fontWeight:800,fontSize:sz*.36,color:c,fontStyle:'italic'}}>
        {division.charAt(0).toUpperCase()}
      </span>
    </div>
    {label && <span style={{...TY.monoSm,color:c,textTransform:'uppercase'}}>{division}</span>}
  </div>);
}

/* Avatar with division ring */
function RivalaAvatar({src,seed,division='rookie',size=44,status,ring=true}){
  const c = T.div[division]||T.primary;
  const url = src || `https://i.pravatar.cc/150?u=${seed||'rv'}`;
  return (<div style={{position:'relative',width:size,height:size,flexShrink:0}}>
    {ring && <div style={{position:'absolute',inset:-2,borderRadius:'50%',padding:2,background:`linear-gradient(135deg,${c} 0%,${c}33 100%)`,boxShadow:`0 0 12px ${c}55`}}>
      <div style={{width:'100%',height:'100%',borderRadius:'50%',background:T.bg}}/>
    </div>}
    <img src={url} alt="" style={{position:'absolute',inset:ring?2:0,width:ring?size-4:size,height:ring?size-4:size,borderRadius:'50%',objectFit:'cover'}}/>
    {status && <div style={{position:'absolute',bottom:0,right:0,width:size*.28,height:size*.28,borderRadius:'50%',
      background:status==='online'?T.profit:T.muted,border:`2px solid ${T.bg}`,
      boxShadow:status==='online'?`0 0 8px ${T.profit}`:'none'}}/>}
  </div>);
}

/* Coin Chip */
function CoinChip({value,glow=false,size='md'}){
  const sz=size==='sm'?{p:'4px 8px',f:11,i:12}:size==='lg'?{p:'8px 14px',f:16,i:18}:{p:'6px 10px',f:13,i:14};
  return (<div className="lg-subtle" style={{display:'inline-flex',alignItems:'center',gap:6,padding:sz.p,borderRadius:99,
    boxShadow:glow?`0 0 18px rgba(212,175,55,.35),inset 0 1px 0 rgba(212,175,55,.3)`:undefined,
    border:`1px solid ${glow?'rgba(212,175,55,.4)':'rgba(255,255,255,.08)'}`}}>
    <svg width={sz.i} height={sz.i} viewBox="0 0 16 16" aria-hidden="true">
      <circle cx="8" cy="8" r="7" fill="url(#coinG)"/>
      <defs><radialGradient id="coinG"><stop offset="0%" stopColor="#FFE066"/><stop offset="60%" stopColor="#D4AF37"/><stop offset="100%" stopColor="#8B6914"/></radialGradient></defs>
      <text x="8" y="11" textAnchor="middle" fontSize="8" fontWeight="800" fill="#3A2700" fontFamily="'JetBrains Mono'">R</text>
    </svg>
    <span style={{...TY.monoMd,fontSize:sz.f,color:glow?T.gold:T.fg}}>{typeof value==='number'?value.toLocaleString():value}</span>
  </div>);
}

/* Streak Flame */
function StreakFlame({days=7,animated=true}){
  const intensity = days>=30?'lg':days>=7?'md':'sm';
  const sz={sm:18,md:22,lg:28}[intensity];
  return (<div style={{display:'inline-flex',alignItems:'center',gap:6,padding:'6px 10px',borderRadius:99,
    background:'linear-gradient(135deg,rgba(245,165,36,.18),rgba(217,54,54,.12))',
    border:'1px solid rgba(245,165,36,.35)',
    boxShadow:'0 0 14px rgba(245,165,36,.25),inset 0 1px 0 rgba(255,255,255,.1)'}}>
    <svg width={sz} height={sz} viewBox="0 0 24 24" style={{animation:animated?'flame 1.5s ease-in-out infinite':'none'}} aria-hidden="true">
      <path d="M12 2 C 10 6, 6 8, 6 13 C 6 18, 9 22, 12 22 C 15 22, 18 18, 18 13 C 18 10, 16 9, 14 11 C 14 7, 13 4, 12 2 Z" fill="#F5A524"/>
      <path d="M12 8 C 11 10, 9 11, 9 14 C 9 17, 10.5 19, 12 19 C 13.5 19, 15 17, 15 14 C 15 12.5, 14 12, 13 13 C 13 11, 12.5 9.5, 12 8 Z" fill="#FFE066"/>
    </svg>
    <span style={{...TY.monoMd,fontSize:13,color:T.warn}}>{days}</span>
  </div>);
}

/* Live dot */
function LiveDot({size=8}){
  return (<div style={{display:'inline-flex',alignItems:'center',gap:6}}>
    <div className="reduce-static" style={{width:size,height:size,borderRadius:'50%',background:T.loss,boxShadow:`0 0 10px ${T.loss}`,animation:'livePulse 2s ease-in-out infinite'}}/>
  </div>);
}

/* Crest — generic shield */
function Crest({name,color=T.primary,size=44}){
  return (<div style={{width:size,height:size,position:'relative',flexShrink:0}}>
    <svg width={size} height={size} viewBox="0 0 44 44" aria-hidden="true">
      <defs>
        <linearGradient id={`cg-${name}-${color}`} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor={color} stopOpacity=".35"/>
          <stop offset="100%" stopColor={color} stopOpacity=".05"/>
        </linearGradient>
      </defs>
      <path d="M22 2 L40 8 L40 24 Q 40 36 22 42 Q 4 36 4 24 L 4 8 Z" fill={`url(#cg-${name}-${color})`} stroke={color} strokeWidth="1.6"/>
      <path d="M22 8 L34 12 L34 24 Q 34 32 22 36 Q 10 32 10 24 L 10 12 Z" fill="rgba(0,0,0,.25)" stroke={color} strokeWidth=".8" strokeOpacity=".4"/>
    </svg>
    <div style={{position:'absolute',inset:0,display:'flex',alignItems:'center',justifyContent:'center',
      fontFamily:"'Space Grotesk',sans-serif",fontWeight:800,fontStyle:'italic',fontSize:size*.26,color,letterSpacing:'-.5px'}}>
      {name.split(' ')[0].slice(0,3)}
    </div>
  </div>);
}

/* Top Bar */
function TopBar({title,leading,trailing,subtitle}){
  return (<div style={{display:'flex',alignItems:'center',justifyContent:'space-between',padding:'8px 16px 12px',gap:12,position:'relative',zIndex:10}}>
    <div style={{display:'flex',alignItems:'center',gap:10,minWidth:0,flex:1}}>{leading}
      {title && <div style={{minWidth:0}}>
        <div style={{...TY.h2,color:T.fg,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>{title}</div>
        {subtitle && <div style={{...TY.caption,color:T.muted}}>{subtitle}</div>}
      </div>}
    </div>
    <div style={{display:'flex',alignItems:'center',gap:8}}>{trailing}</div>
  </div>);
}

/* Tab Bar with shrink-on-scroll */
function TabBar({active='home',onChange,scrolled,t}){
  const items = [
    {id:'home',label:t.home,icon:(c)=>(<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2"><path d="M3 12 L12 4 L21 12 V20 a1 1 0 0 1 -1 1 H4 a1 1 0 0 1 -1 -1 Z"/></svg>)},
    {id:'tipsters',label:t.tipsters,icon:(c)=>(<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2"><circle cx="12" cy="8" r="4"/><path d="M4 21 c 0-4 4-7 8-7 s 8 3 8 7"/></svg>)},
    {id:'live',label:t.live,icon:(c)=>(<svg width="26" height="26" viewBox="0 0 24 24" fill={c}><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="9" fill="none" stroke={c} strokeWidth="1.5" opacity=".4"/></svg>),center:true},
    {id:'chat',label:t.chat,icon:(c)=>(<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2"><path d="M3 6 a 2 2 0 0 1 2 -2 h 14 a 2 2 0 0 1 2 2 v 10 a 2 2 0 0 1 -2 2 H 8 l -4 4 V 6 Z"/></svg>)},
    {id:'profile',label:t.profile,icon:(c)=>(<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke={c} strokeWidth="2"><circle cx="12" cy="8" r="4"/><path d="M4 21 c 0-4 4-7 8-7 s 8 3 8 7"/></svg>)},
  ];
  return (<div style={{position:'absolute',bottom:14,left:14,right:14,zIndex:30,
    transform:scrolled?'scale(.94)':'scale(1)',opacity:scrolled?.92:1,
    transition:`all 250ms ${M.ease}`,transformOrigin:'center bottom'}}>
    <div className="lg-heavy" style={{borderRadius:99,padding:'8px 6px',display:'flex',alignItems:'center',justifyContent:'space-around'}}>
      {items.map(it=>{
        const isActive = active===it.id;
        const c = isActive?T.primary:T.muted;
        return (<button key={it.id} onClick={()=>{onChange(it.id);if(navigator.vibrate)navigator.vibrate(8);}}
          style={{flex:1,minHeight:44,background:'none',border:'none',cursor:'pointer',display:'flex',flexDirection:'column',alignItems:'center',gap:2,padding:'4px 0',position:'relative'}}>
          {it.center && <div style={{position:'absolute',inset:'-6px 8px',background:isActive?'rgba(20,231,184,.18)':'transparent',borderRadius:99,transition:'background 200ms'}}/>}
          <div style={{position:'relative'}}>{it.icon(c)}</div>
          <span style={{...TY.caption,fontSize:10,color:c,fontWeight:isActive?700:500}}>{it.label}</span>
        </button>);
      })}
    </div>
  </div>);
}

/* Confetti burst */
function Confetti({active,colors=[T.primary,T.accent,T.purple,T.gold]}){
  if(!active) return null;
  return (<div style={{position:'absolute',inset:0,pointerEvents:'none',zIndex:60,overflow:'hidden'}}>
    {Array.from({length:18}).map((_,i)=>{
      const cx=Math.random()*360-180;
      const cdx=(Math.random()-.5)*200;
      const c = colors[i%colors.length];
      const sz = 6+Math.random()*8;
      return (<div key={i} style={{position:'absolute',top:120,left:'50%',width:sz,height:sz*.4,
        background:c,borderRadius:2,
        '--cx':`${cx}px`,'--cdx':`${cdx}px`,
        animation:`confettiFall ${1+Math.random()*.6}s ${M.ease} forwards`,animationDelay:`${Math.random()*.2}s`}}/>);
    })}
  </div>);
}

/* Specular sweep overlay */
function Specular({radius=20}){
  return (<svg style={{position:'absolute',inset:0,width:'100%',height:'100%',borderRadius:radius,pointerEvents:'none'}} preserveAspectRatio="none" viewBox="0 0 100 100" aria-hidden="true">
    <defs><linearGradient id="spec" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stopColor="white" stopOpacity=".18"/><stop offset="20%" stopColor="white" stopOpacity=".04"/><stop offset="60%" stopColor="white" stopOpacity="0"/>
    </linearGradient></defs>
    <rect width="100" height="100" fill="url(#spec)"/>
  </svg>);
}

/* Skeleton shimmer */
function Skeleton({h=16,w='100%',r=8}){
  return (<div style={{width:w,height:h,borderRadius:r,background:'rgba(255,255,255,.04)',position:'relative',overflow:'hidden'}}>
    <div style={{position:'absolute',inset:0,background:'linear-gradient(90deg,transparent,rgba(255,255,255,.08),transparent)',animation:'shimmer 1.5s linear infinite'}}/>
  </div>);
}

window.AuroraBackground=AuroraBackground;window.Spotlight=Spotlight;window.RivalaLogo=RivalaLogo;
window.LGTile=LGTile;window.LGButton=LGButton;window.LGSheet=LGSheet;
window.DivisionBadge=DivisionBadge;window.RivalaAvatar=RivalaAvatar;window.CoinChip=CoinChip;
window.StreakFlame=StreakFlame;window.LiveDot=LiveDot;window.Crest=Crest;
window.TopBar=TopBar;window.TabBar=TabBar;window.Confetti=Confetti;window.Specular=Specular;window.Skeleton=Skeleton;
