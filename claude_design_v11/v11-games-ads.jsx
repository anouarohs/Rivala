/* ─── RIVALA v11 — GAMES + ADS ─────────────────────────────────────── */

/* ── Games Hub ── */
function GamesHubScreen({t,onGame,coins}){
  const games=[
    {k:'roulette',title:t.wheelTitle,sub:t.wheelSub,reward:'+200',color:C.gold,icon:'sparkle',bg:'linear-gradient(135deg,#3D2A0A 0%,#1a1500 100%)'},
    {k:'penalty',title:t.penaltyTitle,sub:t.penaltySub,reward:'×20',color:C.primary,icon:'target',bg:'linear-gradient(135deg,#0E4520 0%,#0A1F12 100%)'},
    {k:'scratch',title:t.scratchTitle,sub:t.scratchSub,reward:'1× free',color:C.accent,icon:'gamepad',bg:'linear-gradient(135deg,#0E3A52 0%,#0A1F2C 100%)'},
  ];
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column'}}>
      <div style={{padding:'52px 14px 8px',display:'flex',alignItems:'center',gap:10}}>
        <div style={{flex:1}}>
          <div style={{...T.title,color:C.fg}}>{t.games}</div>
          <div style={{...T.bodySm,color:C.fgMute,marginTop:2}}>{t.gamesHub}</div>
        </div>
        <CoinChip value={coins} size="sm"/>
      </div>
      <div style={{flex:1,overflowY:'auto',padding:'10px 14px 130px',display:'flex',flexDirection:'column',gap:14}}>
        {games.map(g=>(
          <div key={g.k} onClick={()=>onGame(g.k)} className="press" style={{position:'relative',borderRadius:R.lg,overflow:'hidden',cursor:'pointer',height:160,background:g.bg,
            boxShadow:`0 12px 36px rgba(0,0,0,.4),0 0 0 1px ${g.color}33`}}>
            <Specular radius={R.lg}/>
            <div style={{position:'absolute',right:-30,top:-30,width:160,height:160,borderRadius:'50%',background:`radial-gradient(circle,${g.color}33,transparent 65%)`}}/>
            <div style={{position:'absolute',right:24,top:24,opacity:.20}}>
              <Icon name={g.icon} size={120} color={g.color}/>
            </div>
            <div style={{position:'relative',zIndex:2,padding:18,height:'100%',display:'flex',flexDirection:'column',justifyContent:'space-between'}}>
              <span style={{alignSelf:'flex-start',padding:'4px 10px',borderRadius:R.pill,background:`${g.color}18`,border:`1px solid ${g.color}55`,...T.monoSm,fontSize:10,color:g.color,letterSpacing:'1px'}}>{g.reward}</span>
              <div>
                <div style={{fontFamily:"'Anton',sans-serif",fontSize:26,color:C.fg,letterSpacing:'1.5px',marginBottom:4,textTransform:'uppercase'}}>{g.title}</div>
                <div style={{...T.bodySm,color:C.fg2}}>{g.sub}</div>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

/* ── Roulette (Wheel of Rivalry) ── */
function RouletteScreen({onBack,onWin,t}){
  const [angle,setAngle]=useState(0);
  const [spinning,setSpinning]=useState(false);
  const [result,setResult]=useState(null);
  const slices=[
    {v:200,c:C.primary,l:'+200'},
    {v:50,c:C.fgDim,l:'+50'},
    {v:500,c:C.gold,l:'+500'},
    {v:100,c:C.accent,l:'+100'},
    {v:0,c:C.loss,l:'X'},
    {v:1000,c:C.gold,l:'JACKPOT'},
    {v:50,c:C.fgDim,l:'+50'},
    {v:200,c:C.primary,l:'+200'},
  ];
  const spin=()=>{
    if(spinning)return;
    setSpinning(true);setResult(null);
    const winIdx=Math.floor(Math.random()*slices.length);
    const target=360*5+(winIdx*45)+22;
    setAngle(a=>a+target);
    setTimeout(()=>{setSpinning(false);setResult(slices[winIdx].v);},3600);
  };
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:'radial-gradient(ellipse at 50% 30%,rgba(245,197,24,.10),transparent 60%),#050E12'}}>
      <TopBar onBack={onBack} title={t.wheelTitle}/>
      <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:'0 14px 130px',gap:24}}>
        <div style={{position:'relative',width:280,height:280}}>
          {/* Pointer */}
          <div style={{position:'absolute',top:-8,left:'50%',transform:'translateX(-50%)',width:0,height:0,borderLeft:'14px solid transparent',borderRight:'14px solid transparent',borderTop:`24px solid ${C.gold}`,filter:`drop-shadow(0 4px 8px rgba(212,175,55,.5))`,zIndex:5}}/>
          <div style={{width:'100%',height:'100%',borderRadius:'50%',background:'#0A0A0A',padding:8,boxShadow:`0 0 0 4px ${C.gold}66,0 0 40px rgba(212,175,55,.30),inset 0 0 0 1px rgba(255,255,255,.10)`}}>
            <div style={{width:'100%',height:'100%',borderRadius:'50%',position:'relative',overflow:'hidden',transform:`rotate(${angle}deg)`,transition:'transform 3.6s cubic-bezier(.18,.7,.18,1)'}}>
              {slices.map((s,i)=>{
                const start=i*45;
                return (
                  <div key={i} style={{position:'absolute',inset:0,clipPath:`polygon(50% 50%,${50+50*Math.cos((start-90)*Math.PI/180)}% ${50+50*Math.sin((start-90)*Math.PI/180)}%,${50+50*Math.cos((start+45-90)*Math.PI/180)}% ${50+50*Math.sin((start+45-90)*Math.PI/180)}%)`,background:`linear-gradient(${start+22}deg,${s.c}aa 0%,${s.c}55 100%)`}}>
                    <div style={{position:'absolute',left:'50%',top:'14%',transform:`translateX(-50%) rotate(${start+22}deg)`,...T.mono,fontWeight:700,fontSize:12,color:'#fff',textShadow:'0 1px 2px rgba(0,0,0,.6)',whiteSpace:'nowrap'}} className="force-ltr">{s.l}</div>
                  </div>
                );
              })}
            </div>
          </div>
          <div style={{position:'absolute',top:'50%',left:'50%',transform:'translate(-50%,-50%)',width:60,height:60,borderRadius:'50%',background:GRAD.gold,boxShadow:'0 4px 12px rgba(0,0,0,.4)',display:'flex',alignItems:'center',justifyContent:'center'}}>
            <CoinIcon size={36}/>
          </div>
        </div>
        {result!=null ? (
          <div style={{textAlign:'center'}}>
            <div style={{fontFamily:"'Anton',sans-serif",fontSize:48,color:result>0?C.primary:C.loss,letterSpacing:'.05em'}}>{result>0?`+${result}`:'RATÉ'}</div>
            <Btn variant="primary" size="md" onClick={()=>onWin(result)}>{t.continue}</Btn>
          </div>
        ) : (
          <Btn variant="gold" size="lg" onClick={spin} disabled={spinning} style={{minWidth:200}}>
            {spinning?'…':t.spinNow}
          </Btn>
        )}
      </div>
    </div>
  );
}

/* ── Penalty Shootout ── */
function PenaltyScreen({onBack,onWin,t}){
  const [shots,setShots]=useState([]);
  const [aim,setAim]=useState({x:50,y:50});
  const [shooting,setShooting]=useState(false);
  const [result,setResult]=useState(null);
  const shoot=zone=>{
    if(shooting||shots.length>=3)return;
    setShooting(true);
    const saved=Math.random()<.35;
    const r=saved?'saved':zone==='center'?'miss':'goal';
    setTimeout(()=>{
      const next=[...shots,r];
      setShots(next);setShooting(false);
      if(next.length>=3){
        const goals=next.filter(x=>x==='goal').length;
        setResult({goals,reward:goals*200});
      }
    },800);
  };
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:'linear-gradient(180deg,#0a2a18 0%,#050E12 60%)'}}>
      <TopBar onBack={onBack} title={t.penaltyTitle} right={<div style={{display:'flex',gap:4}}>{[0,1,2].map(i=>{
        const s=shots[i];
        return <span key={i} style={{width:14,height:14,borderRadius:'50%',background:s==='goal'?C.profit:s==='saved'?C.amber:s==='miss'?C.loss:'rgba(255,255,255,.10)',border:`1px solid ${C.border}`}}/>;
      })}</div>}/>
      <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:'0 14px 130px',gap:20}}>
        {!result && (
          <>
            {/* Goal frame */}
            <div style={{position:'relative',width:300,height:160}}>
              <svg viewBox="0 0 300 160" style={{position:'absolute',inset:0}}>
                <rect x="10" y="10" width="280" height="140" fill="rgba(255,255,255,.03)" stroke="#fff" strokeWidth="3" rx="2"/>
                <pattern id="net" x="0" y="0" width="14" height="14" patternUnits="userSpaceOnUse">
                  <path d="M0 0 L14 14 M14 0 L0 14" stroke="rgba(255,255,255,.18)" strokeWidth=".7"/>
                </pattern>
                <rect x="13" y="13" width="274" height="134" fill="url(#net)"/>
              </svg>
              {[['top-left',{l:'8%',t:'12%'}],['top-mid',{l:'42%',t:'12%'}],['top-right',{l:'76%',t:'12%'}],['bot-left',{l:'8%',t:'52%'}],['center',{l:'42%',t:'52%'}],['bot-right',{l:'76%',t:'52%'}]].map(([z,p])=>(
                <div key={z} onClick={()=>shoot(z)} className="press" style={{position:'absolute',width:60,height:40,left:p.l,top:p.t,borderRadius:R.sm,border:`2px dashed ${C.primary}66`,cursor:'pointer',display:'flex',alignItems:'center',justifyContent:'center'}}>
                  <Icon name="target" size={20} color={C.primary} stroke={2}/>
                </div>
              ))}
            </div>
            {shooting && <div style={{...T.titleSm,color:C.amber,animation:'fadeIn .2s'}}>…</div>}
            {shots.length>0 && !shooting && (
              <div style={{fontFamily:"'Anton',sans-serif",fontSize:36,color:shots[shots.length-1]==='goal'?C.primary:shots[shots.length-1]==='saved'?C.amber:C.loss,letterSpacing:'.05em'}}>
                {shots[shots.length-1]==='goal'?t.goal:shots[shots.length-1]==='saved'?t.saved:t.miss}
              </div>
            )}
            <div style={{...T.bodySm,color:C.fgMute,textAlign:'center'}}>Choisis ta zone · {3-shots.length} tirs restants</div>
          </>
        )}
        {result && (
          <div style={{textAlign:'center'}}>
            <div style={{fontFamily:"'Anton',sans-serif",fontSize:54,color:result.reward>0?C.primary:C.loss}}>
              {result.goals}/3
            </div>
            <div style={{...T.title,color:C.fg,marginTop:8,marginBottom:18}}>+{result.reward} coins</div>
            <Btn variant="primary" size="lg" onClick={()=>onWin(result.reward)}>{t.continue}</Btn>
          </div>
        )}
      </div>
    </div>
  );
}

/* ── Scratch Card (NEW in v11) ── */
function ScratchScreen({onBack,onWin,t}){
  /* 3 cells. If 3 match → big win. 2 match → small win. */
  const [symbols]=useState(()=>{
    const r=Math.random();
    if(r<.18)return ['🏆','🏆','🏆']; // big
    if(r<.5)return ['⚽','⚽','💎'];   // 2 match
    return ['⚽','🏆','💎']; // no match
  });
  const [revealed,setRevealed]=useState([false,false,false]);
  const allOpen=revealed.every(Boolean);
  const counts={};symbols.forEach(s=>{counts[s]=(counts[s]||0)+1;});
  const max=Math.max(...Object.values(counts));
  const win=allOpen?(max===3?500:max===2?120:0):0;
  return (
    <div style={{position:'absolute',inset:0,display:'flex',flexDirection:'column',background:'radial-gradient(ellipse at 50% 30%,rgba(31,213,255,.10),transparent 60%),#050E12'}}>
      <TopBar onBack={onBack} title={t.scratchTitle}/>
      <div style={{flex:1,display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',padding:'0 14px 130px',gap:18}}>
        <div style={{width:280,padding:18,borderRadius:R.lg,background:'linear-gradient(135deg,#2A3340 0%,#0F1820 100%)',border:`1px solid ${C.borderHi}`,boxShadow:'0 12px 36px rgba(0,0,0,.40)'}}>
          <div style={{...T.caption,fontSize:10,color:C.gold,marginBottom:6,letterSpacing:'1px',textAlign:'center'}}>RIVALA SCRATCH</div>
          <div style={{...T.bodySm,color:C.fgMute,marginBottom:14,textAlign:'center'}}>3 symboles identiques = jackpot</div>
          <div style={{display:'grid',gridTemplateColumns:'1fr 1fr 1fr',gap:10}}>
            {symbols.map((s,i)=>{
              const open=revealed[i];
              return (
                <div key={i} onClick={()=>{if(!open)setRevealed(r=>r.map((x,j)=>j===i?true:x));}} className="press" style={{
                  aspectRatio:'1',borderRadius:R.md,cursor:open?'default':'pointer',position:'relative',overflow:'hidden',
                  background:open?'linear-gradient(135deg,rgba(20,231,184,.18),rgba(31,213,255,.10))':'linear-gradient(135deg,#5A6470 0%,#3A4048 100%)',
                  border:`1px solid ${open?C.primary+'66':C.borderHi}`,
                  display:'flex',alignItems:'center',justifyContent:'center',
                  boxShadow:open?`inset 0 0 12px ${C.primary}33`:`inset 0 0 10px rgba(0,0,0,.4)`}}>
                  {open ? (
                    <span style={{fontSize:48,animation:'popIn .4s cubic-bezier(.34,1.56,.64,1)'}}>{s}</span>
                  ) : (
                    <div style={{position:'absolute',inset:0,display:'flex',alignItems:'center',justifyContent:'center',color:'rgba(255,255,255,.30)',fontSize:36,fontFamily:"'Anton',sans-serif"}}>?</div>
                  )}
                </div>
              );
            })}
          </div>
        </div>
        {allOpen && (
          <div style={{textAlign:'center',animation:'popIn .4s'}}>
            <div style={{fontFamily:"'Anton',sans-serif",fontSize:48,color:win>0?C.primary:C.loss,letterSpacing:'.05em'}}>{win>0?`+${win}`:t.miss}</div>
            <div style={{marginTop:18}}>
              <Btn variant="primary" size="lg" onClick={()=>onWin(win)}>{t.continue}</Btn>
            </div>
          </div>
        )}
        {!allOpen && <div style={{...T.bodySm,color:C.fgMute}}>Touche pour révéler · {3-revealed.filter(Boolean).length} restants</div>}
      </div>
    </div>
  );
}

/* ── Win Modal ── */
function WinModal({amount,onClose,t}){
  return (
    <div style={{position:'absolute',inset:0,zIndex:200,background:'rgba(0,0,0,.78)',backdropFilter:'blur(8px)',display:'flex',alignItems:'center',justifyContent:'center'}}>
      <Confetti count={36} colors={[C.primary,C.accent,C.gold]} big/>
      <div style={{position:'relative',padding:'48px 32px',background:'linear-gradient(135deg,rgba(8,19,26,.92),rgba(20,231,184,.10))',backdropFilter:'blur(40px)',border:`1px solid ${C.primary}55`,borderRadius:R.xl,textAlign:'center',animation:'popIn .5s cubic-bezier(.34,1.56,.64,1)',boxShadow:`0 24px 80px rgba(20,231,184,.30),inset 0 1px 0 rgba(255,255,255,.20)`}}>
        <div style={{fontFamily:"'Anton',sans-serif",fontSize:72,color:C.primary,letterSpacing:'.05em',filter:`drop-shadow(0 0 30px ${C.primary}88)`,marginBottom:14}}>{t.win}</div>
        <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:10,marginBottom:22}}>
          <CoinIcon size={32}/>
          <span className="force-ltr" style={{...T.monoLg,fontSize:34,color:C.gold,fontWeight:700}}>+{amount}</span>
        </div>
        <div style={{display:'flex',gap:8}}>
          <Btn variant="secondary" size="md" onClick={onClose}>{t.share2}</Btn>
          <Btn variant="primary" size="md" onClick={onClose}>{t.continue}</Btn>
        </div>
      </div>
    </div>
  );
}

/* ─── ADS — §5.16 ─────────────────────────────────────────────────── */

/* Format 1: in-feed Sponsored Banner */
function SponsoredBanner({t,onDismiss}){
  return (
    <LGTile level="subtle" radius={R.md} padding={12} style={{borderColor:'rgba(215,151,47,.30)'}}>
      <div style={{display:'flex',alignItems:'center',gap:12}}>
        <div style={{width:60,height:60,borderRadius:R.sm,background:'linear-gradient(135deg,#1a3a52,#0a1f2c)',display:'flex',alignItems:'center',justifyContent:'center',flexShrink:0}}>
          <Icon name="zap" size={32} color={C.amber}/>
        </div>
        <div style={{flex:1,minWidth:0}}>
          <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:2}}>
            <SponsoredTag t={t}/>
          </div>
          <div style={{...T.bodyMd,fontSize:13,color:C.fg,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>Boost stadium pre-order</div>
          <div style={{...T.bodySm,fontSize:11,color:C.fgMute,marginTop:2,whiteSpace:'nowrap',overflow:'hidden',textOverflow:'ellipsis'}}>20% sur les billets · MENA Cup 2026</div>
        </div>
        <Icon name="chevron-right" size={16} color={C.amber} className="flip-rtl"/>
      </div>
    </LGTile>
  );
}

/* Format 2: Reward Popup interstitial */
function RewardPopup({onWatch,onSkip,t}){
  return (
    <div style={{position:'absolute',inset:0,zIndex:180,background:'rgba(0,0,0,.78)',backdropFilter:'blur(8px)',display:'flex',alignItems:'center',justifyContent:'center',padding:24}}>
      <div className="lg-heavy" style={{padding:'28px 24px',borderRadius:R.xl,maxWidth:320,
        background:'rgba(8,19,26,.92)',backdropFilter:'blur(40px)',border:`1px solid ${C.borderHi}`,
        textAlign:'center',animation:'popIn .35s cubic-bezier(.34,1.56,.64,1)'}}>
        <div style={{width:64,height:64,borderRadius:'50%',background:GRAD.gold,margin:'0 auto 16px',display:'flex',alignItems:'center',justifyContent:'center',boxShadow:'0 8px 24px rgba(212,175,55,.30)'}}>
          <Icon name="play" size={28} color="#1F1500"/>
        </div>
        <SponsoredTag t={t}/>
        <div style={{...T.display3,color:C.fg,marginTop:10,marginBottom:8,fontSize:20}}>{t.adWatch}</div>
        <div style={{display:'flex',alignItems:'center',justifyContent:'center',gap:6,marginBottom:20}}>
          <CoinIcon size={20}/>
          <span className="force-ltr" style={{...T.mono,fontSize:24,fontWeight:700,color:C.gold}}>+200</span>
        </div>
        <Btn variant="gold" size="lg" full onClick={onWatch} icon={<Icon name="play" size={16} color="#1F1500"/>}>{t.adWatchNow}</Btn>
        <div onClick={onSkip} className="press" style={{marginTop:12,...T.bodySm,color:C.fgMute,cursor:'pointer',padding:8}}>{t.adSkip}</div>
      </div>
    </div>
  );
}

/* Format 3: Sponsored Pick (amplified) */
function SponsoredPickCard({t,onTap}){
  return (
    <LGTile level="tile" radius={R.md} padding={12} onClick={onTap} style={{borderColor:'rgba(215,151,47,.30)'}}>
      <div style={{display:'flex',alignItems:'center',gap:6,marginBottom:8}}>
        <SponsoredTag t={t}/>
        <span style={{...T.caption,fontSize:9,color:C.fgMute}}>· {t.sponsoredPick}</span>
      </div>
      <div style={{display:'flex',alignItems:'center',gap:10}}>
        <Avatar src={TIPSTERS[0].av} size={36} div={TIPSTERS[0].div} verified={TIPSTERS[0].verified}/>
        <div style={{flex:1,minWidth:0}}>
          <div style={{display:'flex',alignItems:'center',gap:6}}>
            <span style={{...T.bodyMd,fontSize:12,color:C.fg}}>{TIPSTERS[0].h}</span>
            <DivBadge div={TIPSTERS[0].div} size="sm"/>
          </div>
          <div style={{...T.bodySm,fontSize:12,color:C.fg2,marginTop:4}}>PSG · 1 · cote 1.85 · stake 200 <CoinIcon size={11}/></div>
        </div>
        <Btn variant="ghost" size="sm">+ {t.follow}</Btn>
      </div>
    </LGTile>
  );
}

window.GamesHubScreen=GamesHubScreen;
window.RouletteScreen=RouletteScreen;
window.PenaltyScreen=PenaltyScreen;
window.ScratchScreen=ScratchScreen;
window.WinModal=WinModal;
window.SponsoredBanner=SponsoredBanner;
window.RewardPopup=RewardPopup;
window.SponsoredPickCard=SponsoredPickCard;
