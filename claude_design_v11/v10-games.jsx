/* ─── RIVALA v10 — GAMES (Roulette, Penalty, Scratch) + Win Modal + Auth ─── */

/* WinModal — celebration */
function WinModal({amount,onClose,t}){
  const [v,setV]=useState(0);
  useEffect(()=>{const s=Date.now();const id=setInterval(()=>{const x=Math.min((Date.now()-s)/1100,1);setV(Math.round(amount*(1-Math.pow(1-x,3))));if(x>=1)clearInterval(id);},20);return()=>clearInterval(id);},[amount]);
  return (
    <div style={{position:'absolute',inset:0,zIndex:200,display:'flex',alignItems:'center',justifyContent:'center',padding:24,background:'rgba(0,0,0,.6)',backdropFilter:'blur(20px)',animation:'fadeIn 200ms'}}>
      <Confetti count={32}/>
      <RingBurst color={C.gold}/>
      <CoinFly count={6}/>
      <LGTile level="heavy" padding={24} radius={R.xl} style={{textAlign:'center',maxWidth:280,position:'relative',zIndex:5,animation:'popIn 600ms cubic-bezier(.34,1.56,.64,1)'}}>
        <Spotlight color={C.gold} intensity={.8} top={-20}/>
        <div style={{fontSize:64,marginBottom:12,filter:'drop-shadow(0 0 20px rgba(245,197,24,.6))',animation:'coinSpin 1.2s'}}>🏆</div>
        <div style={{...T.bebas,fontSize:32,color:C.ink,marginBottom:8,letterSpacing:'2px'}}>VICTOIRE !</div>
        <div style={{...T.body,color:C.ink2,marginBottom:18}}>{t.pickWin}</div>
        <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:10,marginBottom:24}}>
          <CoinChip size="lg" animate/>
          <span className="rs" style={{...T.monoHero,fontSize:42,color:C.gold,animation:'goldGlow 2s infinite'}}>+{v.toLocaleString()}</span>
        </div>
        <LGButton variant="gold" full size="lg" onClick={onClose}>Continuer</LGButton>
      </LGTile>
    </div>
  );
}

/* RouletteScreen — daily wheel */
function RouletteScreen({onBack,onWin,t}){
  const slots=[
    {v:50,c:C.cyan},{v:200,c:C.teal},{v:'×2',c:C.purple,boost:true},
    {v:100,c:C.cyan},{v:500,c:C.gold,big:true},{v:50,c:C.cyan},
    {v:1000,c:C.gold,big:true},{v:100,c:C.cyan},{v:'×3',c:C.purple,boost:true},
    {v:200,c:C.teal},{v:50,c:C.cyan},{v:300,c:C.teal},
  ];
  const [spinning,setSp]=useState(false);
  const [result,setRes]=useState(null);
  const [angle,setAngle]=useState(0);
  const spin=()=>{
    if(spinning) return;
    setSp(true);setRes(null);
    const winSlot=Math.floor(Math.random()*slots.length);
    const finalAngle = 1440 + (360 - winSlot*30) - 15;
    setAngle(finalAngle);
    setTimeout(()=>{setSp(false);setRes(slots[winSlot]);},3500);
  };
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <Spotlight color={C.gold} intensity={.4} top={20}/>
      <StatusBar/>
      <TopBar title={t.rouletteTitle} onBack={onBack}/>
      <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:24,position:'relative',zIndex:5}}>
        <div style={{...T.monoSm,color:C.gold,letterSpacing:'3px',marginBottom:8}}>{t.freeDaily}</div>
        <div style={{...T.bebas,fontSize:28,color:C.ink,marginBottom:30,letterSpacing:'2px'}}>TENTE TA CHANCE</div>

        {/* Wheel */}
        <div style={{position:'relative',width:300,height:300,marginBottom:40}}>
          {/* Pointer */}
          <div style={{position:'absolute',top:-12,left:'50%',transform:'translateX(-50%)',zIndex:10,width:0,height:0,
            borderLeft:'14px solid transparent',borderRight:'14px solid transparent',borderTop:`24px solid ${C.gold}`,
            filter:'drop-shadow(0 4px 8px rgba(245,197,24,.6))'}}/>
          <div style={{position:'absolute',top:0,left:'50%',transform:'translateX(-50%)',width:24,height:24,borderRadius:'50%',background:GRAD.gold,zIndex:11,boxShadow:'0 4px 12px rgba(245,197,24,.6)'}}/>
          
          {/* Wheel disk */}
          <div style={{position:'absolute',inset:0,borderRadius:'50%',
            transform:`rotate(${angle}deg)`,
            transition:spinning?'transform 3.4s cubic-bezier(.17,.67,.13,.99)':'none',
            boxShadow:`0 0 0 4px ${C.gold},0 0 0 6px rgba(0,0,0,.5),0 12px 40px rgba(245,197,24,.4),inset 0 0 60px rgba(0,0,0,.6)`}}>
            <svg viewBox="-150 -150 300 300" style={{width:'100%',height:'100%'}}>
              {slots.map((s,i)=>{
                const a1=(i*30-90)*Math.PI/180,a2=((i+1)*30-90)*Math.PI/180;
                const r=148;
                const x1=Math.cos(a1)*r,y1=Math.sin(a1)*r,x2=Math.cos(a2)*r,y2=Math.sin(a2)*r;
                const tx=Math.cos((a1+a2)/2)*100,ty=Math.sin((a1+a2)/2)*100;
                const tRot=(i*30+15);
                return (
                  <g key={i}>
                    <path d={`M0,0 L${x1},${y1} A${r},${r} 0 0,1 ${x2},${y2} Z`} fill={s.c+'44'} stroke={s.c} strokeWidth="1.5"/>
                    <text x={tx} y={ty} fill={s.c==C.gold?C.gold:C.ink} fontSize={s.big?20:16} fontWeight={s.big?700:500} fontFamily="'Bebas Neue',sans-serif" textAnchor="middle" dominantBaseline="middle" transform={`rotate(${tRot} ${tx} ${ty})`}>{s.v}</text>
                  </g>
                );
              })}
              <circle cx="0" cy="0" r="20" fill="url(#cgrad)" stroke={C.gold} strokeWidth="2"/>
              <defs><radialGradient id="cgrad"><stop offset="0" stopColor="#FFD84A"/><stop offset="1" stopColor="#C99A0A"/></radialGradient></defs>
              <text x="0" y="0" fill={C.bg} fontSize="14" fontWeight="900" fontFamily="'Anton',sans-serif" textAnchor="middle" dominantBaseline="middle">R</text>
            </svg>
          </div>
        </div>

        {result?(
          <div style={{textAlign:'center',marginBottom:14,animation:'popIn 400ms'}}>
            <div style={{...T.monoSm,color:C.teal,letterSpacing:'2px'}}>TU AS GAGNÉ</div>
            <div className="rs" style={{...T.monoHero,fontSize:48,color:C.gold,animation:'goldGlow 2s infinite'}}>{typeof result.v==='number'?`+${result.v}`:result.v}</div>
            {typeof result.v==='number' && <CoinChip size="md"/>}
          </div>
        ):null}

        <LGButton variant={spinning?'secondary':'gold'} size="lg" full disabled={spinning} onClick={result?()=>{setRes(null);setAngle(0);onWin(result.v);}:spin}>
          {spinning?'…':result?'Récupérer':t.spin}
        </LGButton>
      </div>
    </div>
  );
}

/* PenaltyScreen — tap to shoot */
function PenaltyScreen({onBack,onWin,t}){
  const [phase,setPh]=useState('aim'); // aim → shoot → result
  const [target,setTarget]=useState('center');
  const [result,setRes]=useState(null);
  const [shotPos,setShotPos]=useState({x:50,y:60});
  const shoot=zone=>{
    setTarget(zone);setPh('shoot');
    const targets={left:{x:18,y:30},center:{x:50,y:25},right:{x:82,y:30}};
    setShotPos(targets[zone]);
    setTimeout(()=>{
      const goalChance={left:.65,center:.55,right:.7};
      const isGoal=Math.random()<goalChance[zone];
      setRes(isGoal?'goal':'saved');setPh('result');
    },800);
  };
  const replay=()=>{setPh('aim');setRes(null);setShotPos({x:50,y:60});};
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:'#0A1F12'}}>
      {/* Stadium pitch */}
      <div style={{position:'absolute',inset:0,background:`linear-gradient(180deg,rgba(2,10,13,.8) 0%,rgba(10,40,20,.4) 30%,#0E4520 100%)`}}/>
      <StatusBar/>
      <TopBar title={t.penaltyTitle} onBack={onBack}/>

      <div style={{flex:1,position:'relative',padding:'20px 16px',display:'flex',flexDirection:'column'}}>
        {/* Goal */}
        <div style={{position:'relative',width:'100%',aspectRatio:'2/1',marginTop:20,marginBottom:30}}>
          {/* Net */}
          <div style={{position:'absolute',inset:0,border:'4px solid #fff',borderBottom:'none',borderRadius:'4px 4px 0 0',
            backgroundImage:`linear-gradient(to right,rgba(255,255,255,.18) 1px,transparent 1px),linear-gradient(to bottom,rgba(255,255,255,.18) 1px,transparent 1px)`,
            backgroundSize:'14px 14px',
            background:'rgba(255,255,255,.04)',
            boxShadow:'0 8px 24px rgba(0,0,0,.5)'}}/>
          {/* Net pattern */}
          <svg style={{position:'absolute',inset:4,width:'calc(100% - 8px)',height:'calc(100% - 4px)',pointerEvents:'none'}}>
            <defs><pattern id="net" width="14" height="14" patternUnits="userSpaceOnUse">
              <path d="M0,0 L14,14 M14,0 L0,14" stroke="rgba(255,255,255,.18)" strokeWidth=".8"/>
            </pattern></defs>
            <rect width="100%" height="100%" fill="url(#net)"/>
          </svg>
          {/* Keeper silhouette */}
          {phase!=='result' && <div style={{position:'absolute',bottom:0,left:'50%',transform:'translateX(-50%)',width:60,height:80,
            background:'linear-gradient(180deg,#222,#000)',borderRadius:'30px 30px 0 0',boxShadow:'0 4px 12px rgba(0,0,0,.5)',
            transition:'left 600ms cubic-bezier(.34,1.56,.64,1)',
            ...(phase==='shoot'?{left:target==='left'?'25%':target==='right'?'75%':'50%'}:{})}}>
            <div style={{position:'absolute',top:8,left:'50%',transform:'translateX(-50%)',width:20,height:20,borderRadius:'50%',background:'#FFD2B0'}}/>
          </div>}
          {/* Ball */}
          <div style={{position:'absolute',width:24,height:24,borderRadius:'50%',background:'radial-gradient(circle at 35% 30%,#fff,#aaa)',
            border:'1px solid #999',boxShadow:'0 4px 8px rgba(0,0,0,.5)',
            left:`calc(${shotPos.x}% - 12px)`,top:`${shotPos.y}%`,
            transition:phase==='shoot'?'all 800ms cubic-bezier(.4,.6,.6,1.2)':'none'}}/>
          
          {/* Target zones */}
          {phase==='aim' && (
            <div style={{position:'absolute',inset:0,display:'grid',gridTemplateColumns:'1fr 1fr 1fr',padding:'10% 4% 30%'}}>
              {['left','center','right'].map(z=>(
                <div key={z} onClick={()=>shoot(z)} className="press" style={{border:`2px dashed ${C.teal}66`,borderRadius:R.sm,margin:4,cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center',background:'rgba(20,231,184,.04)'}}>
                  <span style={{fontSize:24,color:C.teal,filter:`drop-shadow(0 0 8px ${C.teal})`}}>◎</span>
                </div>
              ))}
            </div>
          )}

          {/* Result overlay */}
          {phase==='result' && (
            <div style={{position:'absolute',inset:0,display:'flex',alignItems:'center',justifyContent:'center',animation:'popIn 400ms'}}>
              <div style={{...T.bebas,fontSize:64,color:result==='goal'?C.acid:C.loss,letterSpacing:'4px',textShadow:`0 0 30px ${result==='goal'?C.acid:C.loss}`,animation:result==='goal'?'goldGlow 1s ease-out':'shake 400ms'}}>
                {result==='goal'?t.goal:t.saved}
              </div>
            </div>
          )}
        </div>

        {/* Penalty spot */}
        <div style={{position:'absolute',bottom:120,left:'50%',transform:'translateX(-50%)',width:8,height:8,borderRadius:'50%',background:'#fff'}}/>

        {/* Bottom UI */}
        <div style={{marginTop:'auto'}}>
          {phase==='aim' && (
            <LGTile level="heavy" padding={14} radius={R.md} style={{textAlign:'center'}}>
              <div style={{...T.monoSm,color:C.teal,letterSpacing:'2px',marginBottom:6}}>VISE & TIRE</div>
              <div style={{...T.body,color:C.ink2}}>Tape une zone du but pour shooter</div>
              <div style={{display:'flex',justifyContent:'space-around',marginTop:10}}>
                <span style={{...T.caption,color:C.ink3}}>Gauche · 65%</span>
                <span style={{...T.caption,color:C.ink3}}>Centre · 55%</span>
                <span style={{...T.caption,color:C.ink3}}>Droite · 70%</span>
              </div>
            </LGTile>
          )}
          {phase==='result' && (
            <div style={{display:'flex',flexDirection:'column',gap:10}}>
              {result==='goal' && <CoinChip value={300} size="lg"/>}
              <div style={{display:'flex',gap:10}}>
                <LGButton variant="secondary" full onClick={replay}>Rejouer</LGButton>
                <LGButton variant="primary" full onClick={()=>onWin(result==='goal'?300:0)}>Récupérer</LGButton>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

/* ScratchScreen — scratch to reveal */
function ScratchScreen({onBack,onWin,t}){
  const [scratched,setSc]=useState(false);
  const [reward]=useState(()=>{const r=Math.random();return r<.5?150:r<.85?500:1500;});
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <Spotlight color={C.purple} intensity={.4} top={20}/>
      <StatusBar/>
      <TopBar title={t.scratchTitle} onBack={onBack}/>
      <div style={{flex:1,padding:'30px 20px',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',position:'relative',zIndex:5}}>
        <div style={{...T.bebas,fontSize:24,color:C.ink,marginBottom:6,letterSpacing:'2px'}}>GRATTE & GAGNE</div>
        <div style={{...T.caption,color:C.ink3,marginBottom:30}}>200 coins · 1 tentative</div>

        <div onClick={()=>!scratched&&setSc(true)} style={{position:'relative',width:280,height:340,borderRadius:R.lg,overflow:'hidden',cursor:scratched?'default':'pointer',
          boxShadow:'0 16px 60px rgba(164,110,240,.4),0 0 0 2px rgba(164,110,240,.4)'}}>
          {/* Reward beneath */}
          <div style={{position:'absolute',inset:0,background:'linear-gradient(135deg,#1a0d2e 0%,#3d1f5c 100%)',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:20,gap:14}}>
            <Spotlight color={C.purple} intensity={.6} top={10}/>
            <div style={{fontSize:60,filter:'drop-shadow(0 0 16px rgba(245,197,24,.7))',animation:scratched?'coinSpin 1.2s':'none'}}>{reward>=1500?'💎':reward>=500?'🏆':'🪙'}</div>
            <div style={{...T.bebas,fontSize:18,color:C.ink2,letterSpacing:'2px'}}>TU AS GAGNÉ</div>
            <div className="rs" style={{...T.monoHero,fontSize:54,color:C.gold,animation:scratched?'goldGlow 2s infinite':'none'}}>+{reward}</div>
            <CoinChip size="md"/>
          </div>
          {/* Cover */}
          {!scratched && (
            <div style={{position:'absolute',inset:0,background:'linear-gradient(135deg,#A46EF0 0%,#7C3AED 100%)',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:14,
              backgroundImage:`linear-gradient(135deg,#A46EF0,#7C3AED),repeating-linear-gradient(45deg,rgba(255,255,255,.05) 0,rgba(255,255,255,.05) 4px,transparent 4px,transparent 8px)`}}>
              <Specular radius={R.lg}/>
              <div style={{fontSize:64,opacity:.7}}>?</div>
              <div style={{...T.bebas,fontSize:22,color:'#fff',letterSpacing:'3px'}}>TAP TO SCRATCH</div>
              <div style={{...T.caption,color:'rgba(255,255,255,.7)'}}>Tape pour révéler</div>
            </div>
          )}
        </div>

        {scratched && (
          <div style={{marginTop:30,width:'100%'}}>
            <Confetti count={20} colors={[C.purple,C.gold,C.acid]}/>
            <LGButton variant="gold" size="lg" full onClick={()=>onWin(reward)}>Récupérer +{reward}</LGButton>
          </div>
        )}
      </div>
    </div>
  );
}

/* AuthScreen */
function AuthScreen({onDone,t}){
  const [age,setAge]=useState(false);
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{position:'absolute',inset:0,backgroundImage:`url(${IMG.st4})`,backgroundSize:'cover',backgroundPosition:'center',opacity:.35}}/>
      <div style={{position:'absolute',inset:0,background:'linear-gradient(180deg,rgba(2,10,13,.5) 0%,rgba(2,10,13,.98) 60%)'}}/>
      <Spotlight intensity={.4} top={0}/>
      <StatusBar/>
      <div style={{flex:1,position:'relative',zIndex:5,display:'flex',flexDirection:'column',justifyContent:'flex-end',padding:'0 24px 32px'}}>
        <Logo size={36} mode="lockup"/>
        <div style={{...T.hero,fontSize:36,color:C.ink,marginTop:24,marginBottom:10}}>{t.enterArena}</div>
        <div style={{...T.bodyLg,color:C.ink2,marginBottom:24}}>Compte créé en 10 secondes. Coins virtuels uniquement.</div>
        
        <div style={{display:'flex',flexDirection:'column',gap:8,marginBottom:14}}>
          <LGButton variant="secondary" full size="lg" onClick={age?onDone:undefined} disabled={!age} icon={<span style={{fontSize:16}}></span>}>{t.signApple}</LGButton>
          <LGButton variant="secondary" full size="lg" onClick={age?onDone:undefined} disabled={!age} icon={<span style={{fontSize:14}}>G</span>}>{t.signGoogle}</LGButton>
          <LGButton variant="ghost" full size="lg" onClick={age?onDone:undefined} disabled={!age}>{t.signPhone}</LGButton>
        </div>

        <div onClick={()=>setAge(!age)} className="press" style={{display:'flex',alignItems:'center',gap:10,padding:12,borderRadius:R.sm,background:'rgba(255,255,255,.04)',border:`1px solid ${age?C.teal:C.border}`,cursor:'pointer'}}>
          <div style={{width:20,height:20,borderRadius:6,border:`2px solid ${age?C.teal:C.border}`,background:age?C.teal:'transparent',display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0}}>
            {age && <span style={{color:C.bg,fontSize:14,fontWeight:900}}>✓</span>}
          </div>
          <span style={{...T.body,color:C.ink2,flex:1}}>{t.age18}</span>
        </div>
        <div style={{...T.caption,color:C.ink4,textAlign:'center',marginTop:14}}>En continuant tu acceptes nos CGU</div>
      </div>
    </div>
  );
}

window.WinModal=WinModal;window.RouletteScreen=RouletteScreen;
window.PenaltyScreen=PenaltyScreen;window.ScratchScreen=ScratchScreen;
window.AuthScreen=AuthScreen;
