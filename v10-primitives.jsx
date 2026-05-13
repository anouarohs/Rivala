/* ─── RIVALA v10 — PRIMITIVES (Liquid Glass + Aurora + UI atoms) ─── */

/* AuroraBg — drifting radial gradients teal+cyan+purple */
function AuroraBg({intensity=1}){
  return (<>
    <div className="rs" style={{position:'absolute',inset:0,zIndex:0,pointerEvents:'none',opacity:intensity,
      background:`radial-gradient(ellipse 90% 60% at 80% 0%,rgba(20,231,184,.16),transparent 60%),
                  radial-gradient(ellipse 70% 50% at 0% 100%,rgba(31,213,255,.12),transparent 60%),
                  radial-gradient(ellipse 60% 40% at 50% 60%,rgba(164,110,240,.08),transparent 60%)`,
      animation:'auroraDrift 24s ease-in-out infinite alternate'}}/>
    <svg style={{position:'absolute',inset:0,width:'100%',height:'100%',pointerEvents:'none',opacity:.025*intensity,zIndex:0}}>
      <defs><pattern id="hex" width="56" height="48" patternUnits="userSpaceOnUse">
        <polygon points="28,4 52,18 52,42 28,56 4,42 4,18" fill="none" stroke="#14E7B8" strokeWidth=".8"/>
      </pattern></defs>
      <rect width="100%" height="100%" fill="url(#hex)"/>
    </svg>
  </>);
}

function Spotlight({color='#14E7B8',intensity=.4,top=-40}){
  return <div className="rs" style={{position:'absolute',top,left:'50%',transform:'translateX(-50%)',width:'90%',height:'55%',pointerEvents:'none',zIndex:1,
    background:`radial-gradient(ellipse 50% 100% at 50% 0%,${color}${Math.round(intensity*255).toString(16).padStart(2,'0')} 0%,transparent 65%)`,filter:'blur(20px)',animation:'spotPulse 6s ease-in-out infinite alternate'}}/>;
}

/* Specular highlight overlay for liquid glass */
function Specular({radius=20}){
  return <div style={{position:'absolute',inset:0,borderRadius:radius,pointerEvents:'none',
    background:'linear-gradient(135deg,rgba(255,255,255,.22) 0%,rgba(255,255,255,0) 35%,rgba(255,255,255,0) 100%)',
    mixBlendMode:'overlay',opacity:.7,zIndex:1}}/>;
}

/* LGTile — liquid glass container */
function LGTile({level='base',padding=16,radius=20,style,children,onClick,className=''}){
  const cls = level==='heavy'?'lg-heavy':level==='subtle'?'lg-subtle':level==='accent'?'lg-accent':'lg-tile';
  return (
    <div onClick={onClick} className={cls+' '+className} style={{padding,borderRadius:radius,position:'relative',cursor:onClick?'pointer':'default',...style}}>
      <Specular radius={radius}/>
      <div style={{position:'relative',zIndex:2}}>{children}</div>
    </div>
  );
}

/* LGButton */
function LGButton({variant='primary',full,size='md',onClick,children,disabled,style,icon}){
  const sizes={sm:{h:36,fs:13,px:14},md:{h:44,fs:14,px:18},lg:{h:54,fs:15,px:22}};
  const s = sizes[size];
  const variants={
    primary:{background:GRAD.primary,color:C.bg,fontWeight:700,boxShadow:`0 8px 24px rgba(20,231,184,.35),inset 0 1px 0 rgba(255,255,255,.4)`},
    secondary:{background:'rgba(255,255,255,.08)',color:C.ink,fontWeight:600,backdropFilter:'blur(20px)',border:`1px solid ${C.border}`},
    ghost:{background:'transparent',color:C.ink2,fontWeight:600,border:`1px solid ${C.border}`},
    gold:{background:GRAD.gold,color:'#1a1500',fontWeight:700,boxShadow:`0 8px 24px rgba(245,197,24,.35),inset 0 1px 0 rgba(255,255,255,.5)`},
    danger:{background:'rgba(255,71,87,.12)',color:C.loss,fontWeight:600,border:`1px solid rgba(255,71,87,.3)`},
  };
  return (
    <button disabled={disabled} onClick={onClick} className="press" style={{
      height:s.h,padding:`0 ${s.px}px`,borderRadius:R.pill,border:'none',cursor:disabled?'not-allowed':'pointer',
      fontSize:s.fs,fontFamily:"'Space Grotesk',sans-serif",letterSpacing:'.2px',
      width:full?'100%':'auto',display:'inline-flex',alignItems:'center',justifyContent:'center',gap:8,
      opacity:disabled?.5:1,transition:'transform 100ms,filter 200ms',position:'relative',overflow:'hidden',
      ...variants[variant],...style}}>
      {icon}{children}
    </button>
  );
}

/* RIVALA Logo */
function Logo({size=28,mode='lockup',glow=true}){
  const ball=Math.round(size*.9);
  const Mark=(
    <svg width={ball} height={ball} viewBox="0 0 32 32" style={{flexShrink:0,filter:glow?'drop-shadow(0 0 12px rgba(20,231,184,.55))':'none'}}>
      <defs><linearGradient id="lgrad" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stopColor="#14E7B8"/><stop offset="1" stopColor="#1FD5FF"/></linearGradient></defs>
      <polygon points="16,2 28,9 28,23 16,30 4,23 4,9" fill="rgba(20,231,184,.16)" stroke="url(#lgrad)" strokeWidth="1.6"/>
      <polygon points="16,8 22,11.5 22,18.5 16,22 10,18.5 10,11.5" fill="url(#lgrad)" opacity=".25"/>
      <circle cx="16" cy="15" r="3.4" fill="url(#lgrad)"/>
    </svg>
  );
  if(mode==='mark') return Mark;
  const Word=(<span style={{fontFamily:"'Anton',sans-serif",fontWeight:400,fontSize:size,fontStyle:'italic',letterSpacing:'-1.2px',lineHeight:.9,
    background:'linear-gradient(135deg,#FFFFFF 0%,#14E7B8 60%,#1FD5FF 100%)',
    WebkitBackgroundClip:'text',WebkitTextFillColor:'transparent',
    filter:glow?'drop-shadow(0 0 14px rgba(20,231,184,.45))':'none'}}>RIVALA</span>);
  if(mode==='wordmark') return Word;
  return <div style={{display:'inline-flex',alignItems:'center',gap:8}}>{Mark}{Word}</div>;
}

/* Crest — simple SVG team crest */
function Crest({code,c,c2,size=44}){
  return (
    <div style={{width:size,height:size,borderRadius:'50%',
      background:`linear-gradient(135deg,${c} 0%,${c2||c} 100%)`,
      display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0,
      boxShadow:`0 4px 16px ${c}55,inset 0 1px 0 rgba(255,255,255,.3),inset 0 -2px 8px rgba(0,0,0,.4)`,
      border:'1px solid rgba(255,255,255,.18)'}}>
      <span style={{...T.bebas,fontSize:size*.34,color:'#fff',letterSpacing:'.5px',textShadow:'0 1px 2px rgba(0,0,0,.4)'}}>{code}</span>
    </div>
  );
}

/* DivisionBadge */
function DivBadge({div='captain',size='sm',label}){
  const d=DIV[div]||DIV.captain;
  const sz=size==='lg'?32:size==='md'?22:16;
  const fs=size==='lg'?11:size==='md'?9:8;
  return (
    <div style={{display:'inline-flex',alignItems:'center',gap:6,padding:size==='sm'?'3px 8px':'5px 10px',borderRadius:R.pill,
      background:'rgba(0,0,0,.35)',border:`1px solid ${d.color}55`,boxShadow:`0 0 12px ${d.color}33`}}>
      <div style={{width:sz/2,height:sz/2,borderRadius:'50%',background:d.grad,boxShadow:`0 0 8px ${d.color}aa`}}/>
      <span style={{...T.monoSm,fontSize:fs,color:d.color,letterSpacing:'1.5px'}}>{label||d.label.toUpperCase()}</span>
    </div>
  );
}

/* Avatar */
function Avatar({src,size=40,div,ring}){
  const d=div?DIV[div]:null;
  return (
    <div style={{position:'relative',width:size,height:size,flexShrink:0}}>
      <div style={{width:size,height:size,borderRadius:'50%',overflow:'hidden',
        boxShadow:d?`0 0 0 2px ${d.color}aa,0 0 16px ${d.color}66`:`0 0 0 2px ${C.border}`,
        background:C.bg3}}>
        {src?<img src={src} alt="" style={{width:'100%',height:'100%',objectFit:'cover'}}/>:null}
      </div>
      {ring?<div style={{position:'absolute',inset:-3,borderRadius:'50%',border:`2px solid ${C.teal}`,opacity:.6,animation:'pulseRing 2s infinite'}}/>:null}
    </div>
  );
}

/* CoinChip — gold coin with RIVALA logo */
function CoinChip({value,size='md',animate=false}){
  const sz=size==='lg'?32:size==='sm'?16:22;
  return (
    <div style={{display:'inline-flex',alignItems:'center',gap:6}}>
      <div style={{width:sz,height:sz,borderRadius:'50%',background:GRAD.gold,
        boxShadow:`0 4px 12px rgba(245,197,24,.45),inset 0 1px 0 rgba(255,255,255,.6),inset 0 -2px 4px rgba(0,0,0,.25)`,
        display:'flex',alignItems:'center',justifyContent:'center',position:'relative',flexShrink:0,
        animation:animate?'coinSpin 1.2s ease-out':'none'}}>
        <span style={{...T.bebas,fontSize:sz*.45,color:'#5A4500',fontWeight:900}}>R</span>
      </div>
      {value!=null?<span style={{...T.mono,fontWeight:700,fontSize:sz*.55,color:C.gold}}>{value.toLocaleString()}</span>:null}
    </div>
  );
}

/* StreakFlame — animated flame */
function StreakFlame({days=7,size='md'}){
  const sz=size==='lg'?54:size==='sm'?28:38;
  return (
    <div style={{display:'inline-flex',alignItems:'center',gap:8}}>
      <div style={{position:'relative',width:sz,height:sz,flexShrink:0}}>
        <div style={{position:'absolute',inset:0,fontSize:sz*.95,lineHeight:1,filter:`drop-shadow(0 0 ${sz/4}px rgba(255,158,44,.7))`,animation:'flameDance 1.4s ease-in-out infinite'}}>🔥</div>
      </div>
      <div style={{lineHeight:1}}>
        <div style={{...T.mono,fontWeight:700,fontSize:sz*.55,color:C.hot,fontVariantNumeric:'tabular-nums'}}>{days}</div>
        <div style={{...T.monoSm,fontSize:8,color:C.ink3,letterSpacing:'1.5px'}}>STREAK</div>
      </div>
    </div>
  );
}

/* LiveDot */
function LiveDot({size=8}){
  return <span style={{display:'inline-block',width:size,height:size,borderRadius:'50%',background:C.loss,boxShadow:`0 0 8px ${C.loss}cc`,animation:'livePulse 1.4s infinite'}}/>;
}

/* Pull-banner — match banner with photo + score */
function MatchBanner({m,onTap,t,large=false}){
  const team=m.h, away=m.a;
  const tH=TEAMS[team]||{n:m.h,c:'#333'},tA=TEAMS[away]||{n:m.a,c:'#333'};
  return (
    <div onClick={onTap} className="press" style={{position:'relative',borderRadius:R.lg,overflow:'hidden',cursor:'pointer',
      height:large?180:152,
      boxShadow:`0 16px 48px rgba(0,0,0,.5),0 0 0 1px ${m.status==='live'?'rgba(255,71,87,.30)':'rgba(20,231,184,.18)'}`}}>
      <div style={{position:'absolute',inset:0,backgroundImage:`url(${m.img})`,backgroundSize:'cover',backgroundPosition:'center',transform:'scale(1.05)'}}/>
      <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(2,10,13,.45) 0%,rgba(2,10,13,.85) 100%)'}}/>
      <Specular radius={R.lg}/>
      <div style={{position:'relative',zIndex:2,height:'100%',padding:14,display:'flex',flexDirection:'column',justifyContent:'space-between'}}>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between'}}>
          {m.status==='live'?
            <div style={{display:'inline-flex',alignItems:'center',gap:6,padding:'4px 10px',borderRadius:R.pill,background:'rgba(255,71,87,.16)',border:'1px solid rgba(255,71,87,.4)'}}>
              <LiveDot size={6}/><span style={{...T.monoSm,color:C.loss,fontSize:9}}>{t.live} · {m.min}'</span>
            </div>
            :<div style={{...T.monoSm,color:C.cyan,fontSize:9,padding:'4px 10px',borderRadius:R.pill,background:'rgba(31,213,255,.12)',border:'1px solid rgba(31,213,255,.3)'}}>⏱ {m.kickoff}</div>
          }
          <span style={{...T.caption,color:C.ink2}}>{m.league}</span>
        </div>
        <div style={{display:'grid',gridTemplateColumns:'1fr auto 1fr',alignItems:'center',gap:8}}>
          <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
            <Crest code={m.h} c={tH.c} c2={tH.c2} size={large?44:38}/>
            <div style={{...T.bebas,fontSize:13,color:C.ink}}>{m.h}</div>
          </div>
          <div style={{textAlign:'center'}}>
            {m.status==='live'?
              <div className="rs" style={{...T.monoHero,fontSize:large?48:38,color:C.ink,animation:'scoreGlow 3s ease-in-out infinite',letterSpacing:'-1px'}}>
                {m.score[0]}<span style={{color:C.ink3,margin:'0 6px'}}>·</span>{m.score[1]}
              </div>
              :<div style={{...T.bebas,fontSize:large?20:18,color:C.cyan,letterSpacing:'2px'}}>VS</div>
            }
          </div>
          <div style={{display:'flex',flexDirection:'column',alignItems:'center',gap:6}}>
            <Crest code={m.a} c={tA.c} c2={tA.c2} size={large?44:38}/>
            <div style={{...T.bebas,fontSize:13,color:C.ink}}>{m.a}</div>
          </div>
        </div>
        <div style={{display:'flex',alignItems:'center',justifyContent:'space-between',gap:8}}>
          <div style={{display:'flex',alignItems:'center',gap:5,fontSize:10}}>
            <span style={{...T.caption,color:C.ink3}}>👁 {(m.watching/1000|0)}k</span>
            <span style={{...T.caption,color:C.teal}}>·  🎯 {(m.locking/1000|0)}k {t.picks.toLowerCase()}</span>
          </div>
          <span style={{...T.monoSm,fontSize:9,color:C.teal}}>›</span>
        </div>
      </div>
    </div>
  );
}

/* TabBar — floating liquid glass */
function TabBar({tab,onTab,t}){
  const tabs=[
    {k:'home',l:t.home,i:'⌂'},
    {k:'tipsters',l:t.tipsters,i:'★'},
    {k:'games',l:t.games,i:'◇'},
    {k:'leaderboard',l:t.leaderboard||t.top3,i:'♔'},
    {k:'profile',l:t.profile,i:'◉'},
  ];
  return (
    <div style={{position:'absolute',bottom:24,left:14,right:14,zIndex:40}}>
      <LGTile level="heavy" radius={R.pill} padding={6} style={{display:'flex',justifyContent:'space-between',alignItems:'center'}}>
        {tabs.map(tb=>{
          const active=tab===tb.k;
          return (
            <div key={tb.k} onClick={()=>onTab(tb.k)} className="press" style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:2,padding:'8px 2px',borderRadius:R.pill,cursor:'pointer',position:'relative',
              background:active?GRAD.primary:'transparent',
              boxShadow:active?'0 4px 12px rgba(20,231,184,.4),inset 0 1px 0 rgba(255,255,255,.5)':'none',
              transition:'all 200ms cubic-bezier(.34,1.56,.64,1)'}}>
              <span style={{fontSize:18,color:active?C.bg:C.ink2,fontWeight:700,lineHeight:1}}>{tb.i}</span>
              <span style={{...T.monoSm,fontSize:8,color:active?C.bg:C.ink3,letterSpacing:'.8px'}}>{tb.l.toUpperCase()}</span>
            </div>
          );
        })}
      </LGTile>
    </div>
  );
}

/* TopBar */
function TopBar({title,onBack,right}){
  return (
    <div style={{position:'sticky',top:0,zIndex:20,padding:'52px 16px 8px',display:'flex',alignItems:'center',gap:10,
      background:'linear-gradient(180deg,rgba(2,10,13,.9) 0%,rgba(2,10,13,.4) 80%,transparent 100%)',backdropFilter:'blur(16px)'}}>
      {onBack?<div onClick={onBack} className="press" style={{width:36,height:36,borderRadius:'50%',background:'rgba(255,255,255,.06)',border:`1px solid ${C.border}`,display:'flex',alignItems:'center',justifyContent:'center',cursor:'pointer',color:C.ink}}>
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" className="flip-rtl"><path d="M15 18l-6-6 6-6"/></svg>
      </div>:null}
      <div style={{...T.h2,color:C.ink,flex:1}}>{title}</div>
      {right}
    </div>
  );
}

/* StatusBar (iOS) */
function StatusBar(){
  return (
    <div style={{position:'absolute',top:0,left:0,right:0,height:47,zIndex:50,display:'flex',alignItems:'flex-end',justifyContent:'space-between',padding:'0 28px 8px',pointerEvents:'none'}}>
      <span style={{...T.mono,fontSize:14,color:C.ink,fontWeight:700}}>9:41</span>
      <div style={{position:'absolute',top:11,left:'50%',transform:'translateX(-50%)',width:120,height:32,borderRadius:99,background:'#000'}}/>
      <div style={{display:'flex',alignItems:'center',gap:6}}>
        <svg width="17" height="11" fill={C.ink}><rect x="0" y="7" width="3" height="4" rx="1"/><rect x="5" y="5" width="3" height="6" rx="1"/><rect x="10" y="2" width="3" height="9" rx="1"/></svg>
        <svg width="27" height="12"><rect x="0" y="0" width="22" height="12" rx="3" fill="none" stroke={C.ink} strokeOpacity=".4"/><rect x="2" y="2" width="18" height="8" rx="1.5" fill={C.ink}/><rect x="23" y="4" width="2" height="4" rx="1" fill={C.ink} fillOpacity=".4"/></svg>
      </div>
    </div>
  );
}

/* HomeIndicator */
function HomeIndicator(){
  return <div style={{position:'absolute',bottom:8,left:'50%',transform:'translateX(-50%)',width:134,height:5,borderRadius:99,background:C.ink,opacity:.85,zIndex:60,pointerEvents:'none'}}/>;
}

/* Confetti */
function Confetti({count=24,colors}){
  const cs=colors||[C.teal,C.cyan,C.gold,C.acid,C.purple];
  const items=Array.from({length:count},(_,i)=>i);
  return (
    <div style={{position:'absolute',inset:0,zIndex:90,pointerEvents:'none',overflow:'hidden'}}>
      {items.map(i=>{
        const cx=(Math.random()-.5)*340;
        const dx=(Math.random()-.5)*120;
        const c=cs[i%cs.length];
        return <div key={i} style={{position:'absolute',top:'40%',left:'50%',width:6,height:10,background:c,borderRadius:1,
          ['--cx']:`${cx}px`,['--cdx']:`${dx}px`,
          animation:`confettiFall ${1.2+Math.random()*.8}s cubic-bezier(.2,.5,.6,1) ${Math.random()*.3}s forwards`}}/>;
      })}
    </div>
  );
}

/* RingBurst */
function RingBurst({color=C.teal}){
  return <div style={{position:'absolute',inset:0,display:'flex',alignItems:'center',justifyContent:'center',pointerEvents:'none',zIndex:85}}>
    {[0,.2,.4].map((d,i)=><div key={i} style={{position:'absolute',width:80,height:80,border:`3px solid ${color}`,borderRadius:'50%',animation:`ringBurst 1.4s cubic-bezier(.2,.6,.2,1) ${d}s forwards`}}/>)}
  </div>;
}

/* CoinFly — coin shooting toward wallet */
function CoinFly({count=6}){
  return <div style={{position:'absolute',inset:0,zIndex:88,pointerEvents:'none'}}>
    {Array.from({length:count},(_,i)=>{
      const fx=120+(Math.random()-.5)*60;
      const fy=-180-(Math.random()*100);
      return <div key={i} style={{position:'absolute',top:'50%',left:'50%',['--fx']:`${fx}px`,['--fy']:`${fy}px`,animation:`coinFly 1s cubic-bezier(.3,1,.4,1) ${i*.08}s forwards`}}>
        <CoinChip size="sm"/>
      </div>;
    })}
  </div>;
}

window.AuroraBg=AuroraBg;window.Spotlight=Spotlight;window.Specular=Specular;
window.LGTile=LGTile;window.LGButton=LGButton;
window.Logo=Logo;window.Crest=Crest;window.DivBadge=DivBadge;window.Avatar=Avatar;
window.CoinChip=CoinChip;window.StreakFlame=StreakFlame;window.LiveDot=LiveDot;
window.MatchBanner=MatchBanner;window.TabBar=TabBar;window.TopBar=TopBar;
window.StatusBar=StatusBar;window.HomeIndicator=HomeIndicator;
window.Confetti=Confetti;window.RingBurst=RingBurst;window.CoinFly=CoinFly;
