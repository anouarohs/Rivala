
const { useState, useRef } = React;

// ─── SLIDER BG ────────────────────────────────────────────────────────────────
const sliderBg = (v,min,max) => {
  const p = ((v-min)/(max-min))*100;
  return `linear-gradient(90deg, ${T.primary} ${p}%, #1A2A37 ${p}%)`;
};

// ─── SCORE INPUT ─────────────────────────────────────────────────────────────
function ScoreInput({ value, onChange, label }) {
  return (
    <div style={{ textAlign:'center' }}>
      <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:7,fontWeight:500 }}>{label}</div>
      <div style={{ background:T.s3,borderRadius:18,border:'1px solid rgba(255,255,255,0.09)',padding:'5px',display:'inline-flex',flexDirection:'column',alignItems:'center',gap:3 }}>
        <button onClick={()=>onChange(v=>Math.min(v+1,9))} style={{ background:'none',border:'none',color:T.fg2,fontSize:20,cursor:'pointer',lineHeight:1,padding:'4px 18px',borderRadius:10,transition:'background 0.1s' }}>▲</button>
        <span style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:36,color:T.fg,width:56,textAlign:'center',lineHeight:1 }}>{value}</span>
        <button onClick={()=>onChange(v=>Math.max(v-1,0))} style={{ background:'none',border:'none',color:T.fg2,fontSize:20,cursor:'pointer',lineHeight:1,padding:'4px 18px',borderRadius:10,transition:'background 0.1s' }}>▼</button>
      </div>
    </div>
  );
}

// ─── BOOSTER HEX ─────────────────────────────────────────────────────────────
function BoosterHex({ icon, label, cost, active, onClick }) {
  return (
    <div onClick={onClick} style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:6,cursor:'pointer' }}>
      <div style={{ width:60,height:60,clipPath:'polygon(50% 0%,100% 25%,100% 75%,50% 100%,0% 75%,0% 25%)',
        background:active?T.primary:`rgba(164,110,240,0.12)`,
        display:'flex',alignItems:'center',justifyContent:'center',fontSize:22,
        transition:'all 0.2s',
        boxShadow:active?`0 0 24px ${T.primary}AA,0 0 0 4px rgba(20,231,184,0.15)`:`0 0 14px rgba(164,110,240,0.2)`,
        border:active?`1px solid ${T.primary}`:`1px solid rgba(164,110,240,0.3)` }}>
        {icon}
      </div>
      <div style={{ textAlign:'center' }}>
        <div style={{ color:active?T.primary:T.fg2,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>{label}</div>
        <div style={{ color:active?T.warn:T.muted,fontFamily:'Inter',fontSize:9,marginTop:1 }}>{cost}⚡</div>
      </div>
    </div>
  );
}

// ─── PREDICTION SHEET ─────────────────────────────────────────────────────────
function PredictionSheet({ match, onClose }) {
  const [pickType, setPickType] = useState('1x2');
  const [pick1x2,  setPick1x2]  = useState(null);
  const [hGoals,   setHGoals]   = useState(1);
  const [aGoals,   setAGoals]   = useState(0);
  const [ouPick,   setOuPick]   = useState(null);
  const [bttsPick, setBtts]     = useState(null);
  const [stake,    setStake]    = useState(150);
  const [booster,  setBooster]  = useState(0);
  const [loading,  setLoading]  = useState(false);
  const [done,     setDone]     = useState(false);
  const [shake,    setShake]    = useState(false);

  const pickTypes = [
    { id:'1x2',   label:'1X2',       icon:'×' },
    { id:'score',  label:'Score Exact',icon:'⚽' },
    { id:'buts',   label:'+/− Buts',  icon:'🥅' },
    { id:'btts',   label:'BTTS',      icon:'⚡' },
  ];

  const baseOdds = { '1x2':match.odds?.h??1.85, score:7.5, buts:1.80, btts:1.75 };
  const boostMult = [1, 2, 3][booster] ?? 1;
  const multi  = parseFloat((baseOdds[pickType] * boostMult).toFixed(2));
  const reward = Math.round(stake * multi);

  const hasPick = () => {
    if (pickType==='1x2')  return pick1x2!==null;
    if (pickType==='buts')  return ouPick!==null;
    if (pickType==='btts')  return bttsPick!==null;
    return true;
  };

  const handleSubmit = () => {
    if (!hasPick()) { setShake(true); setTimeout(()=>setShake(false),600); return; }
    setLoading(true);
    setTimeout(()=>{ setLoading(false); setDone(true); },1400);
  };

  // ── SUCCESS ─────────────────────────────────────────────────────────────────
  if (done) return (
    <div style={{ position:'absolute',inset:0,zIndex:300,background:'rgba(5,14,18,0.97)',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:20,animation:'fadeIn 0.3s ease-out' }}>
      <ConfettiBurst active={done}/>
      {/* Expand ring */}
      <div style={{ position:'absolute',width:160,height:160,borderRadius:'50%',border:`3px solid ${T.profit}`,animation:'expandRing 1.2s ease-out both 0.1s',zIndex:-1 }}/>
      <div style={{ width:88,height:88,borderRadius:'50%',background:`rgba(24,200,102,0.12)`,border:`2.5px solid ${T.profit}`,boxShadow:`0 0 44px ${T.profit}55`,display:'flex',alignItems:'center',justifyContent:'center',animation:'fadeSlideUp 0.4s ease-out both' }}>
        <svg width="38" height="38" viewBox="0 0 24 24" fill="none" stroke={T.profit} strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5"/></svg>
      </div>
      <div style={{ textAlign:'center',animation:'fadeSlideUp 0.4s ease-out both 0.1s' }}>
        <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:24,letterSpacing:-0.5 }}>PRÉDICTION VERROUILLÉE !</div>
        <div style={{ color:T.muted,fontFamily:'Inter',fontSize:14,marginTop:4 }}>{match.home} vs {match.away}</div>
      </div>
      <div style={{ background:'rgba(24,200,102,0.07)',border:`1px solid ${T.profit}28`,borderRadius:20,padding:'16px 36px',textAlign:'center',animation:'fadeSlideUp 0.4s ease-out both 0.18s' }}>
        <div style={{ color:T.muted,fontFamily:'Inter',fontSize:12,marginBottom:3 }}>⚡ {stake} misés · Gain potentiel</div>
        <div style={{ color:T.profit,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:40,lineHeight:1 }}>+{reward}</div>
        <div style={{ color:T.warn,fontFamily:'Inter',fontSize:13,marginTop:4 }}>coins · ×{multi}</div>
      </div>
      <ArenaButton onClick={onClose} variant="ghost" style={{ width:220,marginTop:4 }}>Voir mes picks actifs</ArenaButton>
    </div>
  );

  return (
    <div style={{ position:'absolute',inset:0,zIndex:200,background:'rgba(5,14,18,0.7)',backdropFilter:'blur(10px)',WebkitBackdropFilter:'blur(10px)',display:'flex',flexDirection:'column',justifyContent:'flex-end' }}
      onClick={e=>{ if(e.target===e.currentTarget) onClose(); }}>
      {/* Conic sweep top edge */}
      <div style={{ position:'absolute',bottom:0,left:0,right:0,height:3,background:`conic-gradient(from var(--angle,0deg),${T.primary},${T.accent},${T.purple},${T.primary})`,animation:'conicSpin 3s linear infinite',zIndex:201 }}/>

      <div style={{
        borderRadius:'26px 26px 0 0',
        background:'rgba(7,16,24,0.97)',
        backdropFilter:'blur(28px)',WebkitBackdropFilter:'blur(28px)',
        border:'1px solid rgba(255,255,255,0.1)',borderBottom:'none',
        padding:'10px 20px 36px',
        animation:'sheetUp 0.32s cubic-bezier(0.32,0.72,0,1)',
        maxHeight:'92%',overflowY:'auto',
        transform: shake ? 'translateX(0)' : 'none',
      }}>
        {/* Handle */}
        <div style={{ width:40,height:4,borderRadius:2,background:'rgba(255,255,255,0.22)',margin:'0 auto 16px' }}/>

        {/* Title */}
        <div style={{ textAlign:'center',marginBottom:16 }}>
          <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,letterSpacing:2,textTransform:'uppercase',marginBottom:5 }}>Mon Pick</div>
          <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:20,letterSpacing:-0.3 }}>
            {match.home} <span style={{ color:T.muted,fontWeight:400 }}>vs</span> {match.away}
          </div>
          {match.status==='live'&&<div style={{ display:'flex',alignItems:'center',justifyContent:'center',gap:4,marginTop:5 }}>
            <span style={{ width:5,height:5,borderRadius:'50%',background:'#FF4444',display:'inline-block',animation:'pulseOpacity 1s ease-in-out infinite' }}/>
            <span style={{ color:'#FF6B6B',fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>LIVE {match.min}'</span>
          </div>}
        </div>

        {/* Pick type pills */}
        <div style={{ marginBottom:5 }}>
          <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,textTransform:'uppercase',letterSpacing:2,textAlign:'center',marginBottom:10 }}>Type de Pick</div>
          <div style={{ display:'flex',gap:6 }}>
            {pickTypes.map(pt=>(
              <button key={pt.id} onClick={()=>setPickType(pt.id)} style={{
                flex:1,padding:'9px 4px',
                borderRadius:10,
                background:pickType===pt.id?'rgba(20,231,184,0.15)':T.s3,
                border:`1px solid ${pickType===pt.id?T.primary:'rgba(255,255,255,0.07)'}`,
                color:pickType===pt.id?T.primary:T.muted,
                fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,
                cursor:'pointer',transition:'all 0.15s',
                boxShadow:pickType===pt.id?`0 0 12px rgba(20,231,184,0.18)`:undefined,
              }}>{pt.label}</button>
            ))}
          </div>
        </div>

        {/* ── 1X2 ── */}
        {pickType==='1x2'&&(
          <div style={{ display:'flex',gap:8,marginTop:18,marginBottom:22 }}>
            {[
              { val:'home', name:match.home, result:'GAGNE', odds:match.odds?.h??1.85 },
              { val:'draw', name:'',         result:'NUL',   odds:match.odds?.d??3.20 },
              { val:'away', name:match.away, result:'GAGNE', odds:match.odds?.a??4.40 },
            ].map(p=>(
              <button key={p.val} onClick={()=>setPick1x2(p.val)} style={{
                flex:1,padding:'14px 6px 12px',borderRadius:14,cursor:'pointer',textAlign:'center',
                background:pick1x2===p.val?'rgba(20,231,184,0.15)':T.s3,
                border:`1.5px solid ${pick1x2===p.val?T.primary:'rgba(255,255,255,0.07)'}`,
                boxShadow:pick1x2===p.val?`0 0 20px rgba(20,231,184,0.22)`:undefined,
                transition:'all 0.15s',
              }}>
                {p.name&&<div style={{ color:pick1x2===p.val?T.fg:T.muted,fontFamily:'Space Grotesk',fontWeight:800,fontSize:11,marginBottom:2,overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap' }}>{p.name}</div>}
                <div style={{ color:pick1x2===p.val?T.primary:T.fg,fontFamily:'Space Grotesk',fontWeight:900,fontSize:16,letterSpacing:0.3 }}>{p.result}</div>
                <div style={{ color:pick1x2===p.val?T.warn:T.muted,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:15,marginTop:5 }}>×{p.odds}</div>
              </button>
            ))}
          </div>
        )}

        {/* ── Score exact ── */}
        {pickType==='score'&&(
          <div style={{ display:'flex',alignItems:'center',gap:20,justifyContent:'center',marginTop:18,marginBottom:22 }}>
            <ScoreInput value={hGoals} onChange={setHGoals} label={match.home}/>
            <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:34,fontWeight:300,marginTop:20 }}>—</div>
            <ScoreInput value={aGoals} onChange={setAGoals} label={match.away}/>
          </div>
        )}

        {/* ── Buts +/- ── */}
        {pickType==='buts'&&(
          <div style={{ display:'flex',gap:10,marginTop:18,marginBottom:22 }}>
            {[['over','Plus de 2.5 ⚽','1.80','+'  ],['under','Moins de 2.5 ⚽','2.10','−']].map(([val,label,odds,sym])=>(
              <button key={val} onClick={()=>setOuPick(val)} style={{ flex:1,padding:'16px 8px',borderRadius:14,cursor:'pointer',textAlign:'center',background:ouPick===val?'rgba(20,231,184,0.15)':T.s3,border:`1.5px solid ${ouPick===val?T.primary:'rgba(255,255,255,0.07)'}`,transition:'all 0.15s' }}>
                <div style={{ color:ouPick===val?T.primary:T.fg,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:28,lineHeight:1 }}>{sym}2.5</div>
                <div style={{ color:ouPick===val?T.fg2:T.muted,fontFamily:'Inter',fontSize:11,marginTop:5 }}>{label}</div>
                <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14,marginTop:6 }}>×{odds}</div>
              </button>
            ))}
          </div>
        )}

        {/* ── BTTS ── */}
        {pickType==='btts'&&(
          <div style={{ display:'flex',gap:10,marginTop:18,marginBottom:22 }}>
            {[['yes','Les 2 équipes marquent',T.profit,'OUI'],['no','Pas les 2 équipes',T.loss,'NON']].map(([val,label,c,t])=>(
              <button key={val} onClick={()=>setBtts(val)} style={{ flex:1,padding:'16px 8px',borderRadius:14,cursor:'pointer',textAlign:'center',background:bttsPick===val?`${c}14`:T.s3,border:`1.5px solid ${bttsPick===val?c:'rgba(255,255,255,0.07)'}`,transition:'all 0.15s' }}>
                <div style={{ color:bttsPick===val?c:T.fg,fontFamily:'Space Grotesk',fontWeight:900,fontSize:22 }}>{t}</div>
                <div style={{ color:bttsPick===val?c:T.muted,fontFamily:'Inter',fontSize:11,marginTop:5 }}>{label}</div>
                <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13,marginTop:6 }}>×1.75</div>
              </button>
            ))}
          </div>
        )}

        {/* Mise (EN COINS) — slider */}
        <div style={{ marginBottom:20 }}>
          <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,textTransform:'uppercase',letterSpacing:2,textAlign:'center',marginBottom:10 }}>Mise (en Coins)</div>
          <div style={{ color:T.fg,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:26,textAlign:'center',marginBottom:12 }}>{stake} <span style={{ color:T.muted,fontSize:16,fontWeight:400 }}>coins</span></div>
          <input type="range" min={10} max={1000} step={10} value={stake}
            onChange={e=>setStake(Number(e.target.value))}
            className="rv-slider"
            style={{ background:sliderBg(stake,10,1000) }}/>
          <div style={{ display:'flex',justifyContent:'space-between',marginTop:6 }}>
            {[10,50,100,200,500,1000].map(s=>(
              <button key={s} onClick={()=>setStake(s)} style={{ padding:'4px 7px',borderRadius:8,fontSize:10,cursor:'pointer',fontFamily:'JetBrains Mono',fontWeight:600,background:stake===s?'rgba(20,231,184,0.15)':T.s3,border:`1px solid ${stake===s?T.primary:'rgba(255,255,255,0.06)'}`,color:stake===s?T.primary:T.muted }}>
                {s>=1000?'MAX':s}
              </button>
            ))}
          </div>
        </div>

        {/* Boosters */}
        <div style={{ marginBottom:22 }}>
          <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:10,textTransform:'uppercase',letterSpacing:2,marginBottom:14 }}>Boosters</div>
          <div style={{ display:'flex',justifyContent:'space-around' }}>
            <BoosterHex icon="🔥" label="Double" cost={50} active={booster===1} onClick={()=>setBooster(b=>b===1?0:1)}/>
            <BoosterHex icon="🛡️" label="Défense" cost={30} active={booster===2} onClick={()=>setBooster(b=>b===2?0:2)}/>
            <BoosterHex icon="⚡" label="Flash" cost={80} active={booster===3} onClick={()=>setBooster(b=>b===3?0:3)}/>
          </div>
        </div>

        {/* Gain potentiel */}
        <div style={{ background:`rgba(20,231,184,0.06)`,border:`1px solid ${T.primary}28`,borderRadius:16,padding:'14px 16px',marginBottom:18,display:'flex',justifyContent:'space-between',alignItems:'center' }}>
          <div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:3 }}>Gain potentiel</div>
            <div style={{ display:'flex',alignItems:'baseline',gap:5 }}>
              <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:32,lineHeight:1 }}>+{reward}</span>
              <span style={{ color:T.warn,fontFamily:'Inter',fontSize:13 }}>coins</span>
            </div>
          </div>
          <div style={{ textAlign:'right' }}>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:3 }}>Multiplicateur</div>
            <div style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:24 }}>×{multi}</div>
          </div>
        </div>

        <ArenaButton onClick={handleSubmit} loading={loading} style={{ borderRadius:14 }}>
          🔒 CONFIRMER MON PICK
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── AI CARD ──────────────────────────────────────────────────────────────────
function AICard({ homeName, homePct=65 }) {
  return (
    <ArenaCard level="subtle" glow={`${T.purple}55`} padding={14} animate={false} style={{ marginBottom:16 }}>
      <div style={{ display:'flex',alignItems:'center',gap:8,marginBottom:10 }}>
        <div style={{ width:8,height:8,borderRadius:'50%',background:T.purple,boxShadow:`0 0 8px ${T.purple}` }}/>
        <span style={{ color:T.purple,fontFamily:'Space Grotesk',fontWeight:800,fontSize:11,letterSpacing:1.8,textTransform:'uppercase' }}>Rivala IA Analyst</span>
        <div style={{ marginLeft:'auto',background:`rgba(164,110,240,0.12)`,border:`1px solid ${T.purple}44`,borderRadius:8,padding:'2px 8px' }}>
          <span style={{ color:T.purple,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>72% confiance</span>
        </div>
      </div>
      {/* Circular confidence */}
      <div style={{ display:'flex',gap:14,alignItems:'center',marginBottom:10 }}>
        <svg width="56" height="56" viewBox="0 0 56 56" style={{ flexShrink:0 }}>
          <circle cx="28" cy="28" r="22" fill="none" stroke={T.s3} strokeWidth="5"/>
          <circle cx="28" cy="28" r="22" fill="none" stroke={T.purple} strokeWidth="5"
            strokeDasharray={`${2*Math.PI*22*0.72} ${2*Math.PI*22}`}
            strokeLinecap="round" strokeDashoffset={`${2*Math.PI*22*0.25}`}
            transform="rotate(-90 28 28)"/>
          <text x="28" y="33" textAnchor="middle" fill={T.purple} fontFamily="JetBrains Mono" fontWeight="800" fontSize="12">72%</text>
        </svg>
        <p style={{ color:T.fg2,fontFamily:'Inter',fontSize:12,lineHeight:1.55,margin:0 }}>
          Pression élevée attendue. <span style={{ color:T.primary,fontWeight:600 }}>{homeName} favori à {homePct}%.</span> xG cumulé : <span style={{ fontFamily:'JetBrains Mono',color:T.fg }}>1.67 – 1.22</span>. Gardez les buts en tête.
        </p>
      </div>
      {/* Boosters recommendation */}
      <div style={{ display:'flex',gap:6 }}>
        {['Momentum ⚡','Contrôle 🎯','Défense 🛡️'].map(b=>(
          <div key={b} style={{ flex:1,textAlign:'center',background:'rgba(164,110,240,0.08)',border:'1px solid rgba(164,110,240,0.2)',borderRadius:8,padding:'6px 4px',cursor:'pointer' }}>
            <span style={{ color:T.purple,fontFamily:'Inter',fontWeight:500,fontSize:10 }}>{b}</span>
          </div>
        ))}
      </div>
    </ArenaCard>
  );
}

// ─── MATCH DETAIL ─────────────────────────────────────────────────────────────
function MatchDetailScreen({ match, onBack }) {
  const [activeTab, setActiveTab] = useState('resume');
  const [showPred,  setShowPred]  = useState(false);
  const tabs = [{id:'resume',label:'Résumé'},{id:'stats',label:'Stats'},{id:'h2h',label:'H2H'},{id:'ia',label:'IA Analyse'},{id:'chat',label:'Chat'}];

  const events = match.status!=='upcoming'?[
    { min:23,type:'goal',  player:'En-Nesyri', score:'1–0' },
    { min:55,type:'yellow',player:'Sofiane' },
    { min:67,type:'goal',  player:'Bounedjah', score:'1–1' },
    { min:72,type:'sub',   player:'Ounahi ↔ Amallah' },
  ]:[];

  const stats=[
    { label:'POSSESSION',    h:58,a:42,unit:'%' },
    { label:'TIRS',          h:14,a:8,  unit:''  },
    { label:'TIRS CADRÉS',   h:6, a:3,  unit:''  },
    { label:'CORNERS',       h:7, a:3,  unit:''  },
    { label:'FAUTES',        h:9, a:14, unit:''  },
    { label:'xG',            h:167,a:122,unit:'', divide:100 },
  ];

  const h2h=[
    {date:'Jan 2025',comp:'CAN',   hs:2,as:1,res:'home'},
    {date:'Jun 2024',comp:'AMICAL',hs:0,as:0,res:'draw'},
    {date:'Jan 2023',comp:'CAN',   hs:1,as:0,res:'home'},
    {date:'Nov 2022',comp:'QUALIF',hs:0,as:2,res:'away'},
  ];

  const chatMsgs=[
    {u:'AtlasLion93',d:'legend', t:'Maroc va écraser ce soir, confiance totale !',self:false},
    {u:'ZizouFan93', d:'captain',t:'En-Nesyri en forme — je mise sur 2-0',         self:true },
    {u:'DzFootball', d:'ultra',  t:'62% de prob pour + 2.5 selon les stats IA',    self:false},
  ];

  return (
    <div data-screen-label="Match Detail" style={{ height:'100%',display:'flex',flexDirection:'column',position:'relative',overflow:'hidden' }}>
      {/* Stadium header */}
      <div style={{ flexShrink:0,position:'relative',overflow:'hidden' }}>
        <img src={IMAGES.stadium2} style={{ position:'absolute',inset:0,width:'100%',height:'100%',objectFit:'cover',opacity:0.22 }} alt="" loading="lazy"/>
        <div style={{ position:'absolute',inset:0,background:`radial-gradient(ellipse at 50% -10%,rgba(20,231,184,0.18) 0%,transparent 55%),linear-gradient(180deg,rgba(5,14,18,0.5) 0%,rgba(5,14,18,0.95) 100%)` }}/>
        {/* Conic sweep top */}
        <div style={{ position:'absolute',top:0,left:0,right:0,height:3,background:`conic-gradient(from var(--angle,0deg),${T.primary},${T.accent},${T.purple},${T.primary})`,animation:'conicSpin 3s linear infinite' }}/>
        <div style={{ position:'relative',padding:'12px 16px 0' }}>
          <div style={{ display:'flex',alignItems:'center',gap:10,marginBottom:14 }}>
            <button onClick={onBack} style={{ background:'rgba(255,255,255,0.06)',border:'1px solid rgba(255,255,255,0.1)',borderRadius:10,cursor:'pointer',padding:'5px 8px',display:'flex' }}><BackIcon/></button>
            <span style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,letterSpacing:1.5,textTransform:'uppercase',flex:1 }}>{match.comp}</span>
            {match.status==='live'&&<span style={{ display:'flex',alignItems:'center',gap:4,background:'rgba(255,68,68,0.15)',border:'1px solid rgba(255,68,68,0.4)',borderRadius:20,padding:'4px 10px' }}>
              <span style={{ width:5,height:5,borderRadius:'50%',background:'#FF4444',display:'inline-block',animation:'pulseOpacity 1s ease-in-out infinite' }}/>
              <span style={{ color:'#FF6B6B',fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}>LIVE {match.min}'</span>
            </span>}
          </div>
          <div style={{ display:'flex',alignItems:'center',gap:10,marginBottom:18 }}>
            <div style={{ flex:1,textAlign:'center' }}>
              <TeamCrest name={match.home} color={match.hc} size={56}/>
              <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.home}</div>
            </div>
            <div style={{ textAlign:'center',minWidth:90 }}>
              {match.status!=='upcoming'
                ?<div style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:52,color:'#fff',lineHeight:1,letterSpacing:3,animation:match.status==='live'?'scoreGlow 3s ease-in-out infinite':undefined }}>
                    {match.hs}<span style={{ color:T.muted,fontWeight:300,fontSize:32 }}> – </span>{match.as}
                  </div>
                :<div style={{ fontFamily:'JetBrains Mono',fontWeight:600,fontSize:18,color:T.muted }}>{match.time}</div>}
              <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:4 }}>
                {match.status==='upcoming'?'À venir':match.status==='live'?'En direct':'Terminé'}
              </div>
            </div>
            <div style={{ flex:1,textAlign:'center' }}>
              <TeamCrest name={match.away} color={match.ac} size={56}/>
              <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.away}</div>
            </div>
          </div>
          <div style={{ display:'flex',gap:1,overflowX:'auto' }}>
            {tabs.map(t=>(
              <button key={t.id} onClick={()=>setActiveTab(t.id)} style={{ padding:'8px 13px',flexShrink:0,background:'transparent',border:'none',cursor:'pointer',color:activeTab===t.id?T.fg:T.muted,fontFamily:'Inter',fontWeight:activeTab===t.id?700:400,fontSize:12,borderBottom:`2.5px solid ${activeTab===t.id?T.primary:'transparent'}`,transition:'all 0.15s' }}>{t.label}</button>
            ))}
          </div>
        </div>
      </div>

      {/* Content */}
      <div style={{ flex:1,overflowY:'auto',padding:'16px',paddingBottom:90 }}>
        {activeTab==='resume'&&(
          <div>
            <AICard homeName={match.home} homePct={62}/>
            {match.status==='upcoming'
              ?<div style={{ textAlign:'center',padding:'40px 0',color:T.muted,fontFamily:'Inter',fontSize:14 }}>Match à venir · <span style={{ fontFamily:'JetBrains Mono',color:T.fg }}>{match.time}</span></div>
              :events.map((e,i)=>(
                <div key={i} style={{ display:'flex',alignItems:'center',gap:12,padding:'9px 0',borderBottom:'1px solid rgba(255,255,255,0.04)' }}>
                  <span style={{ fontFamily:'JetBrains Mono',fontSize:12,color:T.muted,width:28,flexShrink:0 }}>{e.min}'</span>
                  <span style={{ fontSize:16,flexShrink:0 }}>{e.type==='goal'?'⚽':e.type==='yellow'?'🟨':e.type==='red'?'🟥':'🔄'}</span>
                  <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:13 }}>{e.player}</span>
                  {e.score&&<span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{e.score}</span>}
                </div>
              ))
            }
          </div>
        )}
        {activeTab==='stats'&&(
          <div style={{ display:'grid',gridTemplateColumns:'1fr 1fr',gap:10 }}>
            {stats.map(s=>(
              <div key={s.label} style={{ background:T.s3,borderRadius:14,padding:'13px 12px',border:'1px solid rgba(255,255,255,0.06)' }}>
                <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:9,letterSpacing:1.8,textTransform:'uppercase',marginBottom:6 }}>{s.label}</div>
                <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:7 }}>
                  <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>{s.divide?s.h/s.divide:s.h}{s.unit}</span>
                  <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>vs</span>
                  <span style={{ color:T.accent,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>{s.divide?s.a/s.divide:s.a}{s.unit}</span>
                </div>
                <div style={{ height:4,borderRadius:2,background:T.bg,overflow:'hidden',display:'flex' }}>
                  <div style={{ width:`${(s.h/(s.h+s.a))*100}%`,background:`linear-gradient(90deg,${T.primary},${T.accent})`,borderRadius:'2px 0 0 2px' }}/>
                  <div style={{ flex:1,background:`${T.accent}55`,borderRadius:'0 2px 2px 0' }}/>
                </div>
              </div>
            ))}
          </div>
        )}
        {activeTab==='h2h'&&(
          <div>
            <div style={{ display:'flex',gap:10,marginBottom:16 }}>
              {[['3','Victoires',T.profit],['1','Nuls',T.muted],['1','Défaites',T.loss]].map(([v,l,c])=>(
                <div key={l} style={{ flex:1,background:T.s3,borderRadius:12,padding:'12px 8px',textAlign:'center',border:'1px solid rgba(255,255,255,0.06)' }}>
                  <div style={{ color:c,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:24 }}>{v}</div>
                  <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:2 }}>{l}</div>
                </div>
              ))}
            </div>
            {h2h.map((g,i)=>(
              <div key={i} style={{ display:'flex',alignItems:'center',gap:8,padding:'10px 0',borderBottom:'1px solid rgba(255,255,255,0.04)' }}>
                <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:11,width:60 }}>{g.date}</span>
                <span style={{ color:T.muted,fontFamily:'Inter',fontSize:10,width:38 }}>{g.comp}</span>
                <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:12,textAlign:'right' }}>{match.home}</span>
                <span style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13,color:g.res==='home'?T.profit:g.res==='draw'?T.muted:T.loss,padding:'2px 8px',borderRadius:8,background:g.res==='home'?`${T.profit}15`:g.res==='draw'?`${T.muted}15`:`${T.loss}15`,minWidth:36,textAlign:'center' }}>{g.hs}–{g.as}</span>
                <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:12 }}>{match.away}</span>
              </div>
            ))}
          </div>
        )}
        {activeTab==='ia'&&<AICard homeName={match.home} homePct={62}/>}
        {activeTab==='chat'&&(
          <div style={{ display:'flex',flexDirection:'column',gap:12 }}>
            {chatMsgs.map((m,i)=>(
              <div key={i} style={{ display:'flex',gap:8,flexDirection:m.self?'row-reverse':'row' }}>
                {!m.self&&<RivalaAvatar seed={m.u} division={m.d} size={30}/>}
                <div style={{ maxWidth:'74%' }}>
                  {!m.self&&<div style={{ display:'flex',alignItems:'center',gap:4,marginBottom:3 }}><span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>{m.u}</span><DivisionBadge division={m.d} size="xs"/></div>}
                  <div style={{ padding:'8px 12px',borderRadius:m.self?'14px 4px 14px 14px':'4px 14px 14px 14px',background:m.self?'rgba(20,231,184,0.1)':T.s3,border:`1px solid ${m.self?'rgba(20,231,184,0.18)':'rgba(255,255,255,0.05)'}`,borderLeft:!m.self?`2px solid ${T.div[m.d]}`:undefined }}>
                    <span style={{ color:T.fg,fontFamily:'Inter',fontSize:13 }}>{m.t}</span>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Fixed CTA */}
      {match.status!=='settled'&&(
        <div style={{ position:'absolute',bottom:0,left:0,right:0,padding:'12px 16px 22px',backdropFilter:'blur(22px)',WebkitBackdropFilter:'blur(22px)',background:'rgba(5,14,18,0.95)',borderTop:'1px solid rgba(255,255,255,0.06)' }}>
          <ArenaButton onClick={()=>setShowPred(true)}>
            ⚡ FAIRE MA PRÉDICTION · Mise: {150}⚡
          </ArenaButton>
        </div>
      )}

      {showPred&&<PredictionSheet match={match} onClose={()=>setShowPred(false)}/>}
    </div>
  );
}

window.MatchDetailScreen = MatchDetailScreen;
window.PredictionSheet   = PredictionSheet;
