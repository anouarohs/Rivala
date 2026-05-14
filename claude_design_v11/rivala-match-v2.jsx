
const { useState } = React;

// ─── SLIDER HELPER ────────────────────────────────────────────────────────────
const sliderBg = (v,min,max) => {
  const p = ((v-min)/(max-min))*100;
  return `linear-gradient(90deg,${T.primary} ${p}%,#1A2A37 ${p}%)`;
};

// ─── HEX BOOSTER CHIP ─────────────────────────────────────────────────────────
function BoosterHex({ label, sub, active, onClick }) {
  return (
    <div onClick={onClick} style={{ display:'flex',flexDirection:'column',alignItems:'center',gap:5,cursor:'pointer' }}>
      <div style={{ width:58,height:58,clipPath:'polygon(50% 0%,100% 25%,100% 75%,50% 100%,0% 75%,0% 25%)',background:active?T.primary:T.s3,display:'flex',alignItems:'center',justifyContent:'center',transition:'all 0.2s',boxShadow:active?`0 0 22px ${T.primary}88`:'none' }}>
        <span style={{ color:active?T.bg:T.muted,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:13 }}>{label}</span>
      </div>
      <span style={{ color:active?T.primary:T.muted,fontFamily:'Inter',fontSize:9,textAlign:'center' }}>{sub}</span>
    </div>
  );
}

// ─── SCORE INPUT ──────────────────────────────────────────────────────────────
function ScoreInput({ value, onChange, label }) {
  return (
    <div style={{ textAlign:'center' }}>
      <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:6 }}>{label}</div>
      <div style={{ background:T.s3,borderRadius:16,border:'1px solid rgba(255,255,255,0.08)',padding:'4px',display:'flex',flexDirection:'column',alignItems:'center',gap:2 }}>
        <button onClick={()=>onChange(v=>Math.min(v+1,9))} style={{ background:'none',border:'none',color:T.fg2,fontSize:18,cursor:'pointer',lineHeight:1,padding:'4px 16px' }}>▲</button>
        <span style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:34,color:T.fg,width:54,textAlign:'center',lineHeight:1 }}>{value}</span>
        <button onClick={()=>onChange(v=>Math.max(v-1,0))} style={{ background:'none',border:'none',color:T.fg2,fontSize:18,cursor:'pointer',lineHeight:1,padding:'4px 16px' }}>▼</button>
      </div>
    </div>
  );
}

// ─── PREDICTION SHEET V2 ──────────────────────────────────────────────────────
function PredictionSheet({ match, onClose }) {
  const [pickType, setPickType] = useState('1x2');
  const [pick1x2,  setPick1x2]  = useState(null);
  const [hGoals,   setHGoals]   = useState(1);
  const [aGoals,   setAGoals]   = useState(0);
  const [ouPick,   setOuPick]   = useState(null);
  const [bttsPick, setBtts]     = useState(null);
  const [stake,    setStake]    = useState(100);
  const [booster,  setBooster]  = useState(1);
  const [loading,  setLoading]  = useState(false);
  const [done,     setDone]     = useState(false);

  const pickTypes = [
    { id:'1x2',   label:'1X2'     },
    { id:'score',  label:'Score'   },
    { id:'ou25',   label:'+/−2.5'  },
    { id:'btts',   label:'BTTS'    },
  ];
  const baseMulti = { '1x2':match.odds?.h??1.85, score:5.5, ou25:1.6, btts:1.7 };
  const multi = parseFloat((baseMulti[pickType] * booster).toFixed(2));
  const reward = Math.round(stake * multi);

  const hasPick = () => {
    if (pickType==='1x2')  return pick1x2 !== null;
    if (pickType==='ou25') return ouPick  !== null;
    if (pickType==='btts') return bttsPick!== null;
    return true;
  };

  const handleSubmit = () => {
    if (!hasPick()) return;
    setLoading(true);
    setTimeout(()=>{ setLoading(false); setDone(true); },1500);
    setTimeout(()=>onClose(), 3400);
  };

  // Success state
  if (done) return (
    <div style={{ position:'absolute',inset:0,zIndex:300,background:'rgba(5,14,18,0.97)',display:'flex',flexDirection:'column',alignItems:'center',justifyContent:'center',gap:22,animation:'fadeSlideUp 0.3s ease-out' }}>
      <div style={{ width:82,height:82,borderRadius:'50%',background:`rgba(20,231,184,0.12)`,border:`2px solid ${T.primary}`,boxShadow:`0 0 40px ${T.primary}55`,display:'flex',alignItems:'center',justifyContent:'center' }}>
        <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke={T.primary} strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5"/></svg>
      </div>
      <div style={{ textAlign:'center' }}>
        <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:22 }}>Prédiction verrouillée !</div>
        <div style={{ color:T.muted,fontFamily:'Inter',fontSize:14,marginTop:4 }}>{match.home} vs {match.away}</div>
      </div>
      <div style={{ background:`rgba(20,231,184,0.08)`,border:`1px solid ${T.primary}28`,borderRadius:18,padding:'16px 32px',textAlign:'center' }}>
        <div style={{ color:T.muted,fontFamily:'Inter',fontSize:12 }}>Gain potentiel</div>
        <div style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:36,lineHeight:1.1 }}>+{reward}</div>
        <div style={{ color:T.warn,fontFamily:'Inter',fontSize:13,marginTop:3 }}>coins · ×{multi}</div>
      </div>
    </div>
  );

  return (
    <div style={{ position:'absolute',inset:0,zIndex:200,background:'rgba(5,14,18,0.65)',backdropFilter:'blur(8px)',WebkitBackdropFilter:'blur(8px)',display:'flex',flexDirection:'column',justifyContent:'flex-end' }}
      onClick={e=>{ if(e.target===e.currentTarget) onClose(); }}>
      <div style={{ borderRadius:'26px 26px 0 0',background:'rgba(7,16,24,0.97)',backdropFilter:'blur(22px)',WebkitBackdropFilter:'blur(22px)',border:'1px solid rgba(255,255,255,0.09)',borderBottom:'none',padding:'10px 20px 32px',animation:'sheetUp 0.3s cubic-bezier(0.32,0.72,0,1)',maxHeight:'92%',overflowY:'auto' }}>

        {/* Handle */}
        <div style={{ width:38,height:4,borderRadius:2,background:'rgba(255,255,255,0.2)',margin:'0 auto 16px' }}/>

        {/* Match mini-header */}
        <div style={{ display:'flex',alignItems:'center',gap:10,paddingBottom:14,marginBottom:16,borderBottom:'1px solid rgba(255,255,255,0.06)' }}>
          <TeamCrest name={match.home} color={match.hc} size={30}/>
          <div style={{ flex:1,textAlign:'center' }}>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,textTransform:'uppercase',letterSpacing:1.2 }}>Mon Pick · {match.comp}</div>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:2 }}>{match.home} <span style={{ color:T.muted }}>vs</span> {match.away}</div>
          </div>
          <TeamCrest name={match.away} color={match.ac} size={30}/>
        </div>

        {/* Pick type tabs */}
        <div style={{ display:'flex',gap:6,marginBottom:20 }}>
          {pickTypes.map(pt=>(
            <button key={pt.id} onClick={()=>setPickType(pt.id)} style={{ flex:1,padding:'8px 0',borderRadius:10,background:pickType===pt.id?'rgba(20,231,184,0.15)':T.s3,border:`1px solid ${pickType===pt.id?T.primary:'rgba(255,255,255,0.06)'}`,color:pickType===pt.id?T.primary:T.muted,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11,cursor:'pointer',transition:'all 0.15s' }}>{pt.label}</button>
          ))}
        </div>

        {/* ── 1X2 with odds ── */}
        {pickType==='1x2' && (
          <div style={{ display:'flex',gap:8,marginBottom:22 }}>
            {[
              { label:'1', sub:match.home,  val:'home', odds:match.odds?.h??1.85 },
              { label:'X', sub:'Nul',        val:'draw', odds:match.odds?.d??3.20 },
              { label:'2', sub:match.away,   val:'away', odds:match.odds?.a??4.40 },
            ].map(p=>(
              <button key={p.val} onClick={()=>setPick1x2(p.val)} style={{ flex:1,padding:'12px 6px 10px',borderRadius:12,cursor:'pointer',textAlign:'center',background:pick1x2===p.val?'rgba(20,231,184,0.18)':T.s3,border:`1px solid ${pick1x2===p.val?T.primary:'rgba(255,255,255,0.06)'}`,boxShadow:pick1x2===p.val?`0 0 16px rgba(20,231,184,0.2)`:'none',transition:'all 0.15s' }}>
                <div style={{ color:pick1x2===p.val?T.primary:T.fg,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:22,lineHeight:1 }}>{p.label}</div>
                <div style={{ color:pick1x2===p.val?T.primary:T.muted,fontFamily:'Inter',fontSize:10,margin:'3px 0',overflow:'hidden',textOverflow:'ellipsis',whiteSpace:'nowrap' }}>{p.sub}</div>
                <div style={{ color:pick1x2===p.val?T.warn:T.muted,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>×{p.odds}</div>
              </button>
            ))}
          </div>
        )}

        {/* ── Score exact ── */}
        {pickType==='score' && (
          <div style={{ display:'flex',alignItems:'center',gap:18,justifyContent:'center',marginBottom:22 }}>
            <ScoreInput value={hGoals} onChange={setHGoals} label={match.home}/>
            <div style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:30,fontWeight:300,marginTop:18 }}>:</div>
            <ScoreInput value={aGoals} onChange={setAGoals} label={match.away}/>
          </div>
        )}

        {/* ── Over / Under ── */}
        {pickType==='ou25' && (
          <div style={{ display:'flex',gap:10,marginBottom:22 }}>
            {[['over','Plus de 2.5','+'],['under','Moins de 2.5','−']].map(([val,label,sym])=>(
              <button key={val} onClick={()=>setOuPick(val)} style={{ flex:1,padding:'16px 8px',borderRadius:12,cursor:'pointer',textAlign:'center',background:ouPick===val?'rgba(20,231,184,0.18)':T.s3,border:`1px solid ${ouPick===val?T.primary:'rgba(255,255,255,0.06)'}`,transition:'all 0.15s' }}>
                <div style={{ color:ouPick===val?T.primary:T.fg,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:26 }}>{sym}2.5</div>
                <div style={{ color:ouPick===val?T.primary:T.muted,fontFamily:'Inter',fontSize:11,marginTop:4 }}>{label}</div>
                <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:12,marginTop:3 }}>×1.60</div>
              </button>
            ))}
          </div>
        )}

        {/* ── BTTS ── */}
        {pickType==='btts' && (
          <div style={{ display:'flex',gap:10,marginBottom:22 }}>
            {[['yes','Les deux marquent',T.profit],['no','Pas les deux',T.loss]].map(([val,label,c])=>(
              <button key={val} onClick={()=>setBtts(val)} style={{ flex:1,padding:'16px 8px',borderRadius:12,cursor:'pointer',textAlign:'center',background:bttsPick===val?`${c}18`:T.s3,border:`1px solid ${bttsPick===val?c:'rgba(255,255,255,0.06)'}`,transition:'all 0.15s' }}>
                <div style={{ color:bttsPick===val?c:T.fg,fontFamily:'Space Grotesk',fontWeight:800,fontSize:18 }}>{val==='yes'?'OUI':'NON'}</div>
                <div style={{ color:bttsPick===val?c:T.muted,fontFamily:'Inter',fontSize:11,marginTop:4 }}>{label}</div>
                <div style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:12,marginTop:3 }}>×1.70</div>
              </button>
            ))}
          </div>
        )}

        {/* Stake slider */}
        <div style={{ marginBottom:20 }}>
          <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center',marginBottom:12 }}>
            <span style={{ color:T.fg2,fontFamily:'Space Grotesk',fontWeight:800,fontSize:12,textTransform:'uppercase',letterSpacing:1.5 }}>Mise</span>
            <span style={{ color:T.warn,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:18 }}>⚡ {stake} <span style={{ fontSize:12,color:'rgba(245,165,36,0.6)' }}>/ 1 000</span></span>
          </div>
          <input type="range" min={10} max={1000} step={10} value={stake}
            onChange={e=>setStake(Number(e.target.value))}
            className="rv-slider"
            style={{ background:sliderBg(stake,10,1000) }}
          />
          <div style={{ display:'flex',justifyContent:'space-between',marginTop:6 }}>
            <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>10</span>
            <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:10 }}>Max: 1000</span>
          </div>
        </div>

        {/* Booster */}
        <div style={{ marginBottom:22 }}>
          <div style={{ marginBottom:10 }}>
            <span style={{ color:T.fg2,fontFamily:'Space Grotesk',fontWeight:800,fontSize:12,textTransform:'uppercase',letterSpacing:1.5 }}>Booster</span>
          </div>
          <div style={{ display:'flex',justifyContent:'space-around' }}>
            {[[1,'×1.0','Odds ×1'],[2,'×2.0','Odds ×2'],[3,'×3.0','Odds ×3']].map(([b,l,s])=>(
              <BoosterHex key={b} label={l} sub={s} active={booster===b} onClick={()=>setBooster(b)}/>
            ))}
          </div>
        </div>

        {/* Reward preview */}
        <div style={{ borderRadius:16,background:`rgba(20,231,184,0.07)`,border:`1px solid ${T.primary}28`,padding:'14px 16px',marginBottom:20 }}>
          <div style={{ display:'flex',justifyContent:'space-between',alignItems:'center' }}>
            <div>
              <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:4 }}>Gain potentiel total</div>
              <div style={{ display:'flex',alignItems:'baseline',gap:5 }}>
                <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:30,lineHeight:1 }}>+{reward}</span>
                <span style={{ color:T.warn,fontFamily:'Inter',fontSize:13 }}>coins</span>
              </div>
            </div>
            <div style={{ textAlign:'right' }}>
              <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginBottom:4 }}>Multiplicateur</div>
              <div style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:800,fontSize:22 }}>×{multi}</div>
            </div>
          </div>
        </div>

        <ArenaButton onClick={handleSubmit} disabled={!hasPick()} loading={loading}>
          {loading ? 'Verrouillage...' : 'CONFIRMER MON PICK →'}
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── STAT GRID ────────────────────────────────────────────────────────────────
function StatGrid({ match }) {
  const stats = [
    { label:'POSSESSION', h:`${58}%`,     a:`${42}%` },
    { label:'TIRS',       h:'14 (6)',     a:'8 (3)'  },
    { label:'CORNERS',    h:'7',          a:'3'      },
    { label:'xG',         h:'1.67',       a:'1.22'   },
    { label:'FAUTES',     h:'9',          a:'14'     },
    { label:'CARTONS',    h:'2J, 0R',     a:'3J, 0R' },
  ];
  return (
    <div style={{ display:'grid',gridTemplateColumns:'1fr 1fr',gap:8,marginBottom:16 }}>
      {stats.map(s=>(
        <div key={s.label} style={{ background:T.s3,borderRadius:12,border:'1px solid rgba(255,255,255,0.06)',padding:'12px 10px',textAlign:'center' }}>
          <div style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:9,letterSpacing:1.5,textTransform:'uppercase',marginBottom:5 }}>{s.label}</div>
          <div style={{ color:T.fg,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{s.h} <span style={{ color:T.muted }}>–</span> {s.a}</div>
        </div>
      ))}
    </div>
  );
}

// ─── AI ANALYST CARD ─────────────────────────────────────────────────────────
function AIAnalystCard({ homeName, homePct=65 }) {
  return (
    <ArenaCard level="subtle" glow={`${T.purple}55`} padding={14} animate={false} style={{ marginBottom:16 }}>
      <div style={{ display:'flex',alignItems:'center',gap:8,marginBottom:10 }}>
        <div style={{ width:8,height:8,borderRadius:'50%',background:T.purple,boxShadow:`0 0 8px ${T.purple}` }}/>
        <span style={{ color:T.purple,fontFamily:'Space Grotesk',fontWeight:800,fontSize:11,letterSpacing:1.8,textTransform:'uppercase' }}>Rivala IA Analyst</span>
      </div>
      <div style={{ display:'flex',justifyContent:'space-between',marginBottom:8 }}>
        <span style={{ color:T.fg2,fontFamily:'Inter',fontSize:12 }}>Win probability</span>
        <span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:14 }}>{homeName} {homePct}%</span>
      </div>
      <div style={{ height:6,borderRadius:3,background:T.s3,overflow:'hidden',marginBottom:10 }}>
        <div style={{ height:'100%',width:`${homePct}%`,background:`linear-gradient(90deg,${T.primary},${T.accent})`,borderRadius:3,transition:'width 1s ease' }}/>
      </div>
      <p style={{ color:T.fg2,fontFamily:'Inter',fontSize:12,lineHeight:1.5,margin:0 }}>
        Pression élevée attendue. <span style={{ color:T.primary,fontWeight:600 }}>Recommande victoire à domicile.</span> xG cumulé : <span style={{ fontFamily:'JetBrains Mono',color:T.fg }}>1.67 – 1.22</span>
      </p>
    </ArenaCard>
  );
}

// ─── TAB CONTENTS ─────────────────────────────────────────────────────────────
function ResumeTab({ match }) {
  const events = match.status!=='upcoming'?[
    { min:23,type:'goal',  player:'En-Nesyri', score:'1–0' },
    { min:55,type:'yellow',player:'Sofiane' },
    { min:67,type:'goal',  player:'Bounedjah',score:'1–1' },
    { min:72,type:'sub',   player:'Ounahi ↔ Amallah' },
  ]:[];
  return (
    <div>
      <AIAnalystCard homeName={match.home} homePct={62}/>
      {match.status==='upcoming'
        ?<div style={{ textAlign:'center',padding:'40px 0',color:T.muted,fontFamily:'Inter',fontSize:14 }}>Match à venir · <span style={{ fontFamily:'JetBrains Mono',color:T.fg }}>{match.time}</span></div>
        :events.map((e,i)=>(
          <div key={i} style={{ display:'flex',alignItems:'center',gap:12,padding:'9px 0',borderBottom:'1px solid rgba(255,255,255,0.04)' }}>
            <span style={{ fontFamily:'JetBrains Mono',fontSize:12,color:T.muted,width:28,flexShrink:0 }}>{e.min}'</span>
            <span style={{ fontSize:15,flexShrink:0 }}>{e.type==='goal'?'⚽':e.type==='yellow'?'🟨':e.type==='red'?'🟥':'🔄'}</span>
            <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:13 }}>{e.player}</span>
            {e.score&&<span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13 }}>{e.score}</span>}
          </div>
        ))
      }
    </div>
  );
}

function StatsTab({ match }) { return <StatGrid match={match}/>; }

function H2HTab({ match }) {
  const games=[
    {date:'Jan 2025',comp:'CAN',   hs:2,as:1,res:'home'},
    {date:'Jun 2024',comp:'AMICAL',hs:0,as:0,res:'draw'},
    {date:'Jan 2023',comp:'CAN',   hs:1,as:0,res:'home'},
    {date:'Nov 2022',comp:'QUALIF',hs:0,as:2,res:'away'},
  ];
  return (
    <div>
      <div style={{ display:'flex',gap:10,marginBottom:16 }}>
        {[['3','Victoires',T.profit],['1','Nuls',T.muted],['1','Défaites',T.loss]].map(([v,l,c])=>(
          <div key={l} style={{ flex:1,background:T.s3,borderRadius:12,padding:'10px 6px',textAlign:'center',border:'1px solid rgba(255,255,255,0.06)' }}>
            <div style={{ color:c,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:22 }}>{v}</div>
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:10,marginTop:2 }}>{l}</div>
          </div>
        ))}
      </div>
      {games.map((g,i)=>(
        <div key={i} style={{ display:'flex',alignItems:'center',gap:8,padding:'10px 0',borderBottom:'1px solid rgba(255,255,255,0.04)' }}>
          <span style={{ color:T.muted,fontFamily:'JetBrains Mono',fontSize:11,width:60 }}>{g.date}</span>
          <span style={{ color:T.muted,fontFamily:'Inter',fontSize:10,width:40 }}>{g.comp}</span>
          <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:12,textAlign:'right' }}>{match.home}</span>
          <span style={{ fontFamily:'JetBrains Mono',fontWeight:700,fontSize:13,color:g.res==='home'?T.profit:g.res==='draw'?T.muted:T.loss,padding:'2px 8px',borderRadius:8,background:g.res==='home'?`${T.profit}15`:g.res==='draw'?`${T.muted}15`:`${T.loss}15`,minWidth:36,textAlign:'center' }}>{g.hs}–{g.as}</span>
          <span style={{ flex:1,color:T.fg,fontFamily:'Inter',fontSize:12 }}>{match.away}</span>
        </div>
      ))}
    </div>
  );
}

function ChatMini() {
  const msgs=[
    {u:'AtlasLion93',d:'legend', t:'Maroc va écraser ce soir, confiance totale !',self:false},
    {u:'ZizouFan93', d:'captain',t:'En-Nesyri en forme — je mise sur 2-0',         self:true },
    {u:'DzFootball', d:'ultra',  t:'62% de prob pour + 2.5 buts selon les stats',   self:false},
  ];
  return (
    <div style={{ display:'flex',flexDirection:'column',gap:12 }}>
      {msgs.map((m,i)=>(
        <div key={i} style={{ display:'flex',gap:8,flexDirection:m.self?'row-reverse':'row',animation:'fadeSlideUp 0.3s ease-out both',animationDelay:`${i*0.06}s` }}>
          {!m.self&&<RivalaAvatar seed={m.u} division={m.d} size={28}/>}
          <div style={{ maxWidth:'74%' }}>
            {!m.self&&<div style={{ display:'flex',alignItems:'center',gap:4,marginBottom:3 }}><span style={{ color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:10 }}>{m.u}</span><DivisionBadge division={m.d} size="xs"/></div>}
            <div style={{ padding:'8px 12px',borderRadius:m.self?'14px 4px 14px 14px':'4px 14px 14px 14px',background:m.self?'rgba(20,231,184,0.11)':T.s3,border:`1px solid ${m.self?'rgba(20,231,184,0.18)':'rgba(255,255,255,0.05)'}`,borderLeft:!m.self?`2px solid ${T.div[m.d]}`:undefined }}>
              <span style={{ color:T.fg,fontFamily:'Inter',fontSize:13 }}>{m.t}</span>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

// ─── MATCH DETAIL SCREEN ─────────────────────────────────────────────────────
function MatchDetailScreen({ match, onBack }) {
  const [activeTab,  setActiveTab]       = useState('resume');
  const [showPred,   setShowPred]        = useState(false);
  const tabs = [{id:'resume',label:'Résumé'},{id:'stats',label:'Stats'},{id:'h2h',label:'H2H'},{id:'chat',label:'Chat'}];

  return (
    <div data-screen-label="Match Detail" style={{ height:'100%',display:'flex',flexDirection:'column',position:'relative',overflow:'hidden' }}>
      {/* Stadium header */}
      <div style={{ flexShrink:0,background:`radial-gradient(ellipse at 50% -10%,rgba(20,231,184,0.18) 0%,transparent 55%),radial-gradient(ellipse at 10% 40%,rgba(255,255,255,0.07) 0%,transparent 40%),radial-gradient(ellipse at 90% 40%,rgba(255,255,255,0.07) 0%,transparent 40%),linear-gradient(180deg,#0b2535 0%,${T.bg} 100%)`,padding:'12px 16px 0',borderBottom:'1px solid rgba(255,255,255,0.05)' }}>
        <div style={{ display:'flex',alignItems:'center',gap:10,marginBottom:16 }}>
          <button onClick={onBack} style={{ background:'none',border:'none',cursor:'pointer',padding:4 }}><BackIcon/></button>
          <span style={{ color:T.muted,fontFamily:'Space Grotesk',fontWeight:700,fontSize:11,letterSpacing:1.5,textTransform:'uppercase',flex:1 }}>{match.comp}</span>
          {match.status==='live'&&<span style={{ display:'flex',alignItems:'center',gap:4,color:T.primary,fontFamily:'JetBrains Mono',fontWeight:700,fontSize:11 }}><span style={{ width:5,height:5,borderRadius:'50%',background:T.primary,display:'inline-block',animation:'pulseOpacity 1.2s ease-in-out infinite' }}/>LIVE {match.min}'</span>}
        </div>
        <div style={{ display:'flex',alignItems:'center',gap:10,marginBottom:18 }}>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.home} color={match.hc} size={54}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center',minWidth:88 }}>
            {match.status!=='upcoming'
              ?<div style={{ fontFamily:'JetBrains Mono',fontWeight:800,fontSize:50,color:'#fff',lineHeight:1,letterSpacing:2,animation:match.status==='live'?'scoreGlow 3s ease-in-out infinite':undefined }}>{match.hs}<span style={{ color:T.muted,fontSize:30,fontWeight:300 }}> – </span>{match.as}</div>
              :<div style={{ fontFamily:'JetBrains Mono',fontWeight:600,fontSize:18,color:T.muted }}>{match.time}</div>}
            <div style={{ color:T.muted,fontFamily:'Inter',fontSize:11,marginTop:4 }}>{match.status==='upcoming'?'À venir':match.status==='live'?'En direct':'Terminé'}</div>
          </div>
          <div style={{ flex:1,textAlign:'center' }}>
            <TeamCrest name={match.away} color={match.ac} size={54}/>
            <div style={{ color:T.fg,fontFamily:'Space Grotesk',fontWeight:700,fontSize:14,marginTop:6 }}>{match.away}</div>
          </div>
        </div>
        <div style={{ display:'flex',gap:2 }}>
          {tabs.map(t=>(
            <button key={t.id} onClick={()=>setActiveTab(t.id)} style={{ padding:'8px 14px',flexShrink:0,background:'transparent',border:'none',cursor:'pointer',color:activeTab===t.id?T.fg:T.muted,fontFamily:'Inter',fontWeight:activeTab===t.id?700:400,fontSize:13,borderBottom:`2px solid ${activeTab===t.id?T.primary:'transparent'}`,transition:'all 0.15s' }}>{t.label}</button>
          ))}
        </div>
      </div>
      <div style={{ flex:1,overflowY:'auto',padding:'16px',paddingBottom:90 }}>
        {activeTab==='resume'&&<ResumeTab match={match}/>}
        {activeTab==='stats' &&<StatsTab  match={match}/>}
        {activeTab==='h2h'  &&<H2HTab    match={match}/>}
        {activeTab==='chat' &&<ChatMini/>}
      </div>
      {match.status!=='settled'&&(
        <div style={{ position:'absolute',bottom:0,left:0,right:0,padding:'12px 16px 20px',backdropFilter:'blur(20px)',WebkitBackdropFilter:'blur(20px)',background:'rgba(5,14,18,0.94)',borderTop:'1px solid rgba(255,255,255,0.05)' }}>
          <ArenaButton onClick={()=>setShowPred(true)}>LOCK IN MY PICK →</ArenaButton>
        </div>
      )}
      {showPred&&<PredictionSheet match={match} onClose={()=>setShowPred(false)}/>}
    </div>
  );
}

window.MatchDetailScreen = MatchDetailScreen;
window.PredictionSheet   = PredictionSheet;
