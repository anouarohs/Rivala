
const { useState, useEffect } = React;

// ─── SCORE INPUT ──────────────────────────────────────────────────────────────
function ScoreInput({ value, onChange, label }) {
  return (
    <div style={{ textAlign:'center' }}>
      <div style={{ color:T.muted, fontFamily:'Inter', fontSize:11, marginBottom:6 }}>{label}</div>
      <div style={{
        background:T.s3, borderRadius:16,
        border:'1px solid rgba(255,255,255,0.08)',
        padding:'6px 4px',
        display:'flex', flexDirection:'column', alignItems:'center', gap:2,
      }}>
        <button onClick={() => onChange(v => Math.min(v+1, 9))} style={{
          background:'none', border:'none', color:T.fg2, fontSize:16,
          cursor:'pointer', lineHeight:1, padding:'4px 14px',
        }}>▲</button>
        <span style={{
          fontFamily:'JetBrains Mono', fontWeight:700, fontSize:32,
          color:T.fg, width:52, textAlign:'center', lineHeight:1,
        }}>{value}</span>
        <button onClick={() => onChange(v => Math.max(v-1, 0))} style={{
          background:'none', border:'none', color:T.fg2, fontSize:16,
          cursor:'pointer', lineHeight:1, padding:'4px 14px',
        }}>▼</button>
      </div>
    </div>
  );
}

// ─── PREDICTION SHEET ─────────────────────────────────────────────────────────
function PredictionSheet({ match, onClose }) {
  const [pickType, setPickType] = useState('1x2');
  const [pick1x2,  setPick1x2]  = useState(null);
  const [homeGoals,setHomeGoals] = useState(1);
  const [awayGoals,setAwayGoals] = useState(0);
  const [ouPick,   setOuPick]   = useState(null);
  const [bttsPick, setBttsPick] = useState(null);
  const [stake,    setStake]    = useState(100);
  const [loading,  setLoading]  = useState(false);
  const [done,     setDone]     = useState(false);

  const pickTypes = [
    { id:'1x2',   label:'1X2'    },
    { id:'score',  label:'Score'  },
    { id:'ou25',   label:'+/−2.5' },
    { id:'btts',   label:'BTTS'   },
  ];
  const multipliers = { '1x2':1.8, score:5.5, ou25:1.6, btts:1.7 };
  const snaps       = [10, 50, 100, 250, 500, 1000];
  const reward      = Math.round(stake * multipliers[pickType]);

  const hasPick = () => {
    if (pickType==='1x2')  return pick1x2  !== null;
    if (pickType==='ou25') return ouPick   !== null;
    if (pickType==='btts') return bttsPick !== null;
    return true;
  };

  const handleSubmit = () => {
    if (!hasPick()) return;
    setLoading(true);
    setTimeout(() => { setLoading(false); setDone(true); }, 1400);
    setTimeout(() => onClose(), 3200);
  };

  // ── Success state ──────────────────────────────────────────────────────────
  if (done) return (
    <div style={{
      position:'absolute', inset:0, zIndex:300,
      background:'rgba(5,14,18,0.96)',
      display:'flex', flexDirection:'column', alignItems:'center', justifyContent:'center',
      gap:20, animation:'fadeSlideUp 0.3s ease-out',
    }}>
      <div style={{
        width:80, height:80, borderRadius:'50%',
        background:`rgba(20,231,184,0.12)`,
        border:`2px solid ${T.primary}`,
        boxShadow:`0 0 36px ${T.primary}44`,
        display:'flex', alignItems:'center', justifyContent:'center',
      }}>
        <svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke={T.primary} strokeWidth="2.5" strokeLinecap="round"><path d="M20 6 9 17l-5-5"/></svg>
      </div>
      <div style={{ textAlign:'center' }}>
        <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:21 }}>Prédiction verrouillée</div>
        <div style={{ color:T.muted, fontFamily:'Inter', fontSize:14, marginTop:4 }}>{match.home} vs {match.away}</div>
      </div>
      <div style={{
        background:`rgba(20,231,184,0.08)`,
        border:`1px solid rgba(20,231,184,0.2)`,
        borderRadius:16, padding:'14px 28px', textAlign:'center',
      }}>
        <div style={{ color:T.muted, fontFamily:'Inter', fontSize:12 }}>Récompense potentielle</div>
        <div style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:32, lineHeight:1.1 }}>+{reward}</div>
        <div style={{ color:T.warn, fontFamily:'Inter', fontSize:12, marginTop:2 }}>coins</div>
      </div>
    </div>
  );

  // ── Sheet ──────────────────────────────────────────────────────────────────
  return (
    <div
      style={{
        position:'absolute', inset:0, zIndex:200,
        background:'rgba(5,14,18,0.65)',
        backdropFilter:'blur(6px)', WebkitBackdropFilter:'blur(6px)',
        display:'flex', flexDirection:'column', justifyContent:'flex-end',
      }}
      onClick={e => { if (e.target===e.currentTarget) onClose(); }}
    >
      <div style={{
        borderRadius:'24px 24px 0 0',
        background:'rgba(7,16,24,0.96)',
        backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
        border:'1px solid rgba(255,255,255,0.08)',
        borderBottom:'none',
        padding:'10px 20px 32px',
        animation:'sheetUp 0.3s cubic-bezier(0.32,0.72,0,1)',
        maxHeight:'90%', overflowY:'auto', scrollbarWidth:'none',
      }}>
        {/* Handle */}
        <div style={{ width:36, height:4, borderRadius:2, background:'rgba(255,255,255,0.18)', margin:'0 auto 16px' }} />

        {/* Match header */}
        <div style={{
          display:'flex', alignItems:'center', gap:10,
          paddingBottom:14, marginBottom:16,
          borderBottom:'1px solid rgba(255,255,255,0.06)',
        }}>
          <TeamCrest name={match.home.substring(0,2)} color={match.homeColor} size={30} />
          <div style={{ flex:1, textAlign:'center' }}>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, textTransform:'uppercase', letterSpacing:1.2 }}>{match.competition}</div>
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:14, marginTop:2 }}>
              {match.home} <span style={{ color:T.muted }}>vs</span> {match.away}
            </div>
          </div>
          <TeamCrest name={match.away.substring(0,2)} color={match.awayColor} size={30} />
        </div>

        {/* Pick type pills */}
        <div style={{ display:'flex', gap:6, marginBottom:20 }}>
          {pickTypes.map(pt => (
            <button key={pt.id} onClick={() => setPickType(pt.id)} style={{
              flex:1, padding:'8px 0', borderRadius:10,
              background: pickType===pt.id ? 'rgba(20,231,184,0.15)' : T.s3,
              border:`1px solid ${pickType===pt.id ? T.primary : 'rgba(255,255,255,0.06)'}`,
              color: pickType===pt.id ? T.primary : T.muted,
              fontFamily:'JetBrains Mono', fontWeight:700, fontSize:11,
              cursor:'pointer', transition:'all 0.15s',
            }}>{pt.label}</button>
          ))}
        </div>

        {/* ── 1X2 ── */}
        {pickType==='1x2' && (
          <div style={{ display:'flex', gap:8, marginBottom:24 }}>
            {[['1', match.home,'home'],['X','Nul','draw'],['2',match.away,'away']].map(([label,sub,val]) => (
              <button key={val} onClick={() => setPick1x2(val)} style={{
                flex:1, padding:'14px 6px', borderRadius:12, cursor:'pointer', textAlign:'center',
                background: pick1x2===val ? 'rgba(20,231,184,0.18)' : T.s3,
                border:`1px solid ${pick1x2===val ? T.primary : 'rgba(255,255,255,0.06)'}`,
                boxShadow: pick1x2===val ? `0 0 14px rgba(20,231,184,0.18)` : 'none',
                transition:'all 0.15s',
              }}>
                <div style={{ color: pick1x2===val ? T.primary : T.fg, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:20 }}>{label}</div>
                <div style={{ color: pick1x2===val ? T.primary : T.muted, fontFamily:'Inter', fontSize:10, marginTop:3, overflow:'hidden', textOverflow:'ellipsis', whiteSpace:'nowrap' }}>{sub}</div>
              </button>
            ))}
          </div>
        )}

        {/* ── Exact Score ── */}
        {pickType==='score' && (
          <div style={{ display:'flex', alignItems:'center', gap:16, justifyContent:'center', marginBottom:24 }}>
            <ScoreInput value={homeGoals} onChange={setHomeGoals} label={match.home} />
            <div style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:28, fontWeight:300, marginTop:18 }}>:</div>
            <ScoreInput value={awayGoals} onChange={setAwayGoals} label={match.away} />
          </div>
        )}

        {/* ── Over / Under ── */}
        {pickType==='ou25' && (
          <div style={{ display:'flex', gap:10, marginBottom:24 }}>
            {[['over','Plus de 2.5','+'],['under','Moins de 2.5','−']].map(([val,label,sym]) => (
              <button key={val} onClick={() => setOuPick(val)} style={{
                flex:1, padding:'16px 8px', borderRadius:12, cursor:'pointer', textAlign:'center',
                background: ouPick===val ? 'rgba(20,231,184,0.18)' : T.s3,
                border:`1px solid ${ouPick===val ? T.primary : 'rgba(255,255,255,0.06)'}`,
                transition:'all 0.15s',
              }}>
                <div style={{ color: ouPick===val ? T.primary : T.fg, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:22 }}>{sym}2.5</div>
                <div style={{ color: ouPick===val ? T.primary : T.muted, fontFamily:'Inter', fontSize:11, marginTop:4 }}>{label}</div>
              </button>
            ))}
          </div>
        )}

        {/* ── BTTS ── */}
        {pickType==='btts' && (
          <div style={{ display:'flex', gap:10, marginBottom:24 }}>
            {[['yes','Les deux équipes marquent',T.profit],['no','Pas les deux équipes',T.loss]].map(([val,label,c]) => (
              <button key={val} onClick={() => setBttsPick(val)} style={{
                flex:1, padding:'16px 8px', borderRadius:12, cursor:'pointer', textAlign:'center',
                background: bttsPick===val ? `${c}18` : T.s3,
                border:`1px solid ${bttsPick===val ? c : 'rgba(255,255,255,0.06)'}`,
                transition:'all 0.15s',
              }}>
                <div style={{ color: bttsPick===val ? c : T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:16 }}>
                  {val==='yes' ? 'OUI' : 'NON'}
                </div>
                <div style={{ color: bttsPick===val ? c : T.muted, fontFamily:'Inter', fontSize:10, marginTop:4 }}>{label}</div>
              </button>
            ))}
          </div>
        )}

        {/* Stake */}
        <div style={{ marginBottom:20 }}>
          <div style={{ display:'flex', justifyContent:'space-between', alignItems:'center', marginBottom:10 }}>
            <span style={{ color:T.fg2, fontFamily:'Space Grotesk', fontWeight:700, fontSize:12, textTransform:'uppercase', letterSpacing:1.2 }}>Mise</span>
            <span style={{ color:T.warn, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:16 }}>⚡ {stake}</span>
          </div>
          <div style={{ display:'flex', gap:6, flexWrap:'wrap' }}>
            {snaps.map(s => (
              <button key={s} onClick={() => setStake(s)} style={{
                padding:'6px 11px', borderRadius:8,
                background: stake===s ? 'rgba(245,165,36,0.18)' : T.s3,
                border:`1px solid ${stake===s ? T.warn : 'rgba(255,255,255,0.06)'}`,
                color: stake===s ? T.warn : T.muted,
                fontFamily:'JetBrains Mono', fontWeight:600, fontSize:12,
                cursor:'pointer', transition:'all 0.15s',
              }}>{s>=1000?'1K':s}</button>
            ))}
          </div>
        </div>

        {/* Reward preview */}
        <ArenaCard level="subtle" glow={`${T.primary}33`} style={{ marginBottom:20 }} padding={14} animate={false}>
          <div style={{ display:'flex', justifyContent:'space-between', alignItems:'center' }}>
            <div>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:11, marginBottom:3 }}>Récompense potentielle</div>
              <div style={{ display:'flex', alignItems:'baseline', gap:5 }}>
                <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:28, lineHeight:1 }}>+{reward}</span>
                <span style={{ color:T.warn, fontFamily:'Inter', fontSize:12 }}>coins</span>
              </div>
            </div>
            <div style={{ textAlign:'right' }}>
              <div style={{ color:T.muted, fontFamily:'Inter', fontSize:11, marginBottom:3 }}>Multiplicateur</div>
              <div style={{ color:T.fg2, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:18 }}>×{multipliers[pickType]}</div>
            </div>
          </div>
        </ArenaCard>

        {/* Submit */}
        <ArenaButton onClick={handleSubmit} disabled={!hasPick()} loading={loading}>
          {loading ? 'Verrouillage...' : 'Verrouiller ma prédiction'}
        </ArenaButton>
      </div>
    </div>
  );
}

// ─── TAB COMPONENTS ───────────────────────────────────────────────────────────
function ResumeTab({ match }) {
  const events = match.status!=='upcoming' ? [
    { min:23, type:'goal',   side:'home', player:'En-Nesyri', score:'1–0' },
    { min:55, type:'yellow', side:'away', player:'Sofiane' },
    { min:67, type:'goal',   side:'away', player:'Bounedjah', score:'1–1' },
    { min:72, type:'sub',    side:'home', player:'Ounahi ↔ Amallah' },
  ] : [];

  return (
    <div>
      {/* AI Analyst */}
      <ArenaCard level="subtle" glow={`${T.purple}44`} style={{ marginBottom:16 }} padding={14}>
        <div style={{ display:'flex', alignItems:'center', gap:7, marginBottom:8 }}>
          <div style={{ width:7, height:7, borderRadius:'50%', background:T.purple, boxShadow:`0 0 6px ${T.purple}` }} />
          <span style={{ color:T.purple, fontFamily:'Space Grotesk', fontWeight:700, fontSize:11, letterSpacing:1.5, textTransform:'uppercase' }}>Analyse IA</span>
        </div>
        <p style={{ color:T.fg2, fontFamily:'Inter', fontSize:13, lineHeight:1.55, margin:0 }}>
          Match équilibré avec une légère domination marocaine. Probabilité de plus de 2.5 buts : <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:600 }}>62%</span>. En-Nesyri performant en format international — à surveiller.
        </p>
      </ArenaCard>
      {match.status==='upcoming'
        ? <div style={{ textAlign:'center', padding:'48px 0', color:T.muted, fontFamily:'Inter', fontSize:14 }}>
            Match à venir · <span style={{ fontFamily:'JetBrains Mono', color:T.fg2 }}>{match.time}</span>
          </div>
        : events.map((e,i) => (
          <div key={i} style={{
            display:'flex', alignItems:'center', gap:12,
            padding:'9px 0', borderBottom:'1px solid rgba(255,255,255,0.04)',
          }}>
            <span style={{ fontFamily:'JetBrains Mono', fontSize:12, color:T.muted, width:28, flexShrink:0 }}>{e.min}'</span>
            <span style={{ fontSize:15, flexShrink:0 }}>
              {e.type==='goal'?'⚽':e.type==='yellow'?'🟨':e.type==='red'?'🟥':'🔄'}
            </span>
            <span style={{ flex:1, color:T.fg, fontFamily:'Inter', fontSize:13 }}>{e.player}</span>
            {e.score && <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13 }}>{e.score}</span>}
          </div>
        ))
      }
    </div>
  );
}

function StatsTab({ match }) {
  const stats = [
    { label:'Possession', home:58, away:42, unit:'%' },
    { label:'Tirs',       home:14, away:8,  unit:''  },
    { label:'Tirs cadrés',home:6,  away:3,  unit:''  },
    { label:'Corners',    home:7,  away:3,  unit:''  },
    { label:'Fautes',     home:9,  away:14, unit:''  },
  ];
  return (
    <div>
      {stats.map(s => {
        const total = s.home + s.away;
        const hw = (s.home/total)*100;
        return (
          <div key={s.label} style={{ marginBottom:18 }}>
            <div style={{ display:'flex', justifyContent:'space-between', marginBottom:6 }}>
              <span style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:14, color:T.fg }}>{s.home}{s.unit}</span>
              <span style={{ color:T.muted, fontFamily:'Inter', fontSize:12 }}>{s.label}</span>
              <span style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:14, color:T.fg }}>{s.away}{s.unit}</span>
            </div>
            <div style={{ display:'flex', height:5, borderRadius:3, overflow:'hidden', gap:2 }}>
              <div style={{ width:`${hw}%`, background:`linear-gradient(90deg,${T.primary},${T.accent})`, borderRadius:'3px 0 0 3px', transition:'width 0.9s ease' }} />
              <div style={{ flex:1, background:T.s3, borderRadius:'0 3px 3px 0' }} />
            </div>
          </div>
        );
      })}
    </div>
  );
}

function H2HTab({ match }) {
  const games = [
    { date:'Jan 2025', comp:'CAN',    hs:2, as:1, res:'home' },
    { date:'Jun 2024', comp:'AMICAL', hs:0, as:0, res:'draw' },
    { date:'Jan 2023', comp:'CAN',    hs:1, as:0, res:'home' },
    { date:'Nov 2022', comp:'QUALIF', hs:0, as:2, res:'away' },
  ];
  return (
    <div>
      <div style={{ display:'flex', gap:10, marginBottom:16 }}>
        {[['3','Victoires',T.profit],['1','Nuls',T.muted],['1','Défaites',T.loss]].map(([v,l,c])=>(
          <ArenaCard key={l} level="subtle" style={{ flex:1, textAlign:'center' }} padding={10}>
            <div style={{ color:c, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:22 }}>{v}</div>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:10, marginTop:2 }}>{l}</div>
          </ArenaCard>
        ))}
      </div>
      {games.map((g,i)=>(
        <div key={i} style={{ display:'flex', alignItems:'center', gap:8, padding:'10px 0', borderBottom:'1px solid rgba(255,255,255,0.04)' }}>
          <span style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:11, width:56 }}>{g.date}</span>
          <span style={{ color:T.muted, fontFamily:'Inter', fontSize:10, width:38 }}>{g.comp}</span>
          <span style={{ flex:1, color:T.fg, fontFamily:'Inter', fontSize:12, textAlign:'right' }}>{match.home}</span>
          <span style={{
            fontFamily:'JetBrains Mono', fontWeight:700, fontSize:13,
            color: g.res==='home'?T.profit:g.res==='draw'?T.muted:T.loss,
            padding:'2px 8px', borderRadius:8,
            background: g.res==='home'?`${T.profit}15`:g.res==='draw'?`${T.muted}15`:`${T.loss}15`,
            minWidth:36, textAlign:'center',
          }}>{g.hs}–{g.as}</span>
          <span style={{ flex:1, color:T.fg, fontFamily:'Inter', fontSize:12 }}>{match.away}</span>
        </div>
      ))}
    </div>
  );
}

function ChatTab({ match }) {
  const msgs = [
    { user:'AtlasLion93',    div:'legend',  text:'Maroc va écraser ce soir, confiance totale !', self:false },
    { user:'ZizouFan93',     div:'captain', text:'En-Nesyri en forme — je mise sur 2-0',         self:true  },
    { user:'MaghrebAnalyst', div:'ultra',   text:'Stats montrent 62% de chances pour + 2.5 buts', self:false },
  ];
  return (
    <div style={{ display:'flex', flexDirection:'column', gap:12 }}>
      {msgs.map((m,i)=>(
        <div key={i} style={{ display:'flex', gap:8, flexDirection: m.self?'row-reverse':'row', animation:'fadeSlideUp 0.3s ease-out both', animationDelay:`${i*0.06}s` }}>
          {!m.self && <RivalaAvatar seed={m.user} division={m.div} size={30} />}
          <div style={{ maxWidth:'74%' }}>
            {!m.self && (
              <div style={{ display:'flex', alignItems:'center', gap:4, marginBottom:3 }}>
                <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:10 }}>{m.user}</span>
                <DivisionBadge division={m.div} size="xs" />
              </div>
            )}
            <div style={{
              padding:'8px 12px',
              borderRadius: m.self ? '14px 4px 14px 14px' : '4px 14px 14px 14px',
              background: m.self ? 'rgba(20,231,184,0.12)' : T.s3,
              border:`1px solid ${m.self ? 'rgba(20,231,184,0.2)' : 'rgba(255,255,255,0.05)'}`,
              borderLeft: !m.self ? `2px solid ${T.div[m.div]}` : undefined,
            }}>
              <span style={{ color:T.fg, fontFamily:'Inter', fontSize:13 }}>{m.text}</span>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}

// ─── MATCH DETAIL SCREEN ──────────────────────────────────────────────────────
function MatchDetailScreen({ match, onBack }) {
  const [activeTab, setActiveTab]       = useState('resume');
  const [showPrediction, setShowPrediction] = useState(false);
  const tabs = [
    { id:'resume',        label:'Résumé'      },
    { id:'stats',         label:'Stats'        },
    { id:'h2h',           label:'H2H'          },
    { id:'commentaires',  label:'Chat'         },
  ];

  return (
    <div data-screen-label="Match Detail" style={{ height:'100%', display:'flex', flexDirection:'column', position:'relative', overflow:'hidden' }}>

      {/* ── Hero header ── */}
      <div style={{
        background:`linear-gradient(180deg,rgba(20,231,184,0.07) 0%,transparent 100%)`,
        padding:'12px 16px 0',
        borderBottom:'1px solid rgba(255,255,255,0.04)',
        flexShrink:0,
      }}>
        {/* Top row */}
        <div style={{ display:'flex', alignItems:'center', gap:10, marginBottom:16 }}>
          <button onClick={onBack} style={{ background:'none', border:'none', cursor:'pointer', padding:4, color:T.fg2 }}>
            <BackIcon />
          </button>
          <span style={{ color:T.muted, fontFamily:'Inter', fontSize:12, textTransform:'uppercase', letterSpacing:1.2, flex:1 }}>{match.competition}</span>
          {match.status==='live' && (
            <span style={{ display:'flex', alignItems:'center', gap:4, color:T.accent, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:12 }}>
              <span style={{ width:6, height:6, borderRadius:'50%', background:T.accent, display:'inline-block', animation:'pulseOpacity 1.4s ease-in-out infinite' }} />
              {match.minute}'
            </span>
          )}
        </div>

        {/* Score block */}
        <div style={{ display:'flex', alignItems:'center', gap:10, marginBottom:18 }}>
          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.home.substring(0,2)} color={match.homeColor} size={52} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:14, marginTop:6 }}>{match.home}</div>
          </div>
          <div style={{ textAlign:'center', minWidth:80 }}>
            {match.status!=='upcoming'
              ? <div style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:46, color:T.fg, letterSpacing:2, lineHeight:1 }}>
                  {match.homeScore}<span style={{ color:T.muted, fontSize:26 }}>:</span>{match.awayScore}
                </div>
              : <div style={{ fontFamily:'JetBrains Mono', fontWeight:500, fontSize:18, color:T.muted }}>{match.time}</div>
            }
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:11, marginTop:4 }}>
              {match.status==='upcoming'?'À venir':match.status==='live'?'En direct':'Terminé'}
            </div>
          </div>
          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.away.substring(0,2)} color={match.awayColor} size={52} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:14, marginTop:6 }}>{match.away}</div>
          </div>
        </div>

        {/* Tabs */}
        <div style={{ display:'flex', gap:2, overflowX:'auto', scrollbarWidth:'none' }}>
          {tabs.map(tab => (
            <button key={tab.id} onClick={() => setActiveTab(tab.id)} style={{
              padding:'8px 14px', flexShrink:0,
              background:'transparent', border:'none', cursor:'pointer',
              color: activeTab===tab.id ? T.fg : T.muted,
              fontFamily:'Inter', fontWeight: activeTab===tab.id ? 600 : 400, fontSize:13,
              borderBottom:`2px solid ${activeTab===tab.id ? T.primary : 'transparent'}`,
              transition:'all 0.15s',
            }}>{tab.label}</button>
          ))}
        </div>
      </div>

      {/* ── Content ── */}
      <div style={{ flex:1, overflowY:'auto', padding:'16px', scrollbarWidth:'none', paddingBottom:90 }}>
        {activeTab==='resume'       && <ResumeTab match={match} />}
        {activeTab==='stats'        && <StatsTab  match={match} />}
        {activeTab==='h2h'          && <H2HTab    match={match} />}
        {activeTab==='commentaires' && <ChatTab   match={match} />}
      </div>

      {/* ── Fixed CTA ── */}
      {match.status!=='settled' && (
        <div style={{
          position:'absolute', bottom:0, left:0, right:0,
          padding:'12px 16px 20px',
          backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
          background:'rgba(5,14,18,0.92)',
          borderTop:'1px solid rgba(255,255,255,0.05)',
        }}>
          <ArenaButton onClick={() => setShowPrediction(true)}>Faire ma prédiction</ArenaButton>
        </div>
      )}

      {showPrediction && (
        <PredictionSheet match={match} onClose={() => setShowPrediction(false)} />
      )}
    </div>
  );
}

window.MatchDetailScreen = MatchDetailScreen;
window.PredictionSheet   = PredictionSheet;
