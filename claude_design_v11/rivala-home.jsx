
const { useState } = React;

// ─── STREAK BANNER ────────────────────────────────────────────────────────────
function StreakBanner({ days }) {
  return (
    <div style={{
      margin:'8px 16px 0',
      borderRadius:16,
      backdropFilter:'blur(12px)', WebkitBackdropFilter:'blur(12px)',
      background:'rgba(245,165,36,0.10)',
      border:'1px solid rgba(245,165,36,0.28)',
      padding:'10px 14px',
      display:'flex', alignItems:'center', gap:10,
      animation:'fadeSlideUp 0.35s ease-out both',
    }}>
      {/* Flame SVG (no emoji in product UI) */}
      <svg width="20" height="20" viewBox="0 0 24 24" fill={T.warn} style={{ flexShrink:0, animation:'flamePulse 0.75s ease-in-out infinite alternate' }}>
        <path d="M12 2c0 0-6 5.686-6 10a6 6 0 0 0 12 0c0-2-1-3.5-2-5-1 2-2 2.5-2 2.5S12 7 12 2z"/>
      </svg>
      <div style={{ flex:1 }}>
        <div style={{ color:T.warn, fontFamily:'Space Grotesk', fontWeight:700, fontSize:14 }}>
          Streak de <span style={{ fontFamily:'JetBrains Mono' }}>{days}</span> jours !
        </div>
        <div style={{ color:'rgba(245,165,36,0.65)', fontFamily:'Inter', fontSize:12, marginTop:1 }}>
          Continue ce soir pour +50 coins bonus
        </div>
      </div>
      <div style={{ flexShrink:0, textAlign:'right' }}>
        <span style={{ color:T.warn, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:14 }}>+50</span>
        <div style={{ color:'rgba(245,165,36,0.55)', fontFamily:'Inter', fontSize:10 }}>coins</div>
      </div>
    </div>
  );
}

// ─── DERBY CARD ───────────────────────────────────────────────────────────────
function DerbyCard({ match, onPredict }) {
  const [h, setH] = useState(18);
  const [m, setM] = useState(42);
  const [s, setS] = useState(7);

  React.useEffect(() => {
    const id = setInterval(() => {
      setS(ps => {
        if (ps > 0) return ps - 1;
        setM(pm => {
          if (pm > 0) return pm - 1;
          setH(ph => (ph > 0 ? ph - 1 : 0));
          return pm > 0 ? 59 : 0;
        });
        return 59;
      });
    }, 1000);
    return () => clearInterval(id);
  }, []);

  const pad = n => String(n).padStart(2, '0');

  return (
    <div style={{ margin:'0 16px', animation:'fadeSlideUp 0.4s ease-out both', animationDelay:'0.05s' }}>
      <ArenaCard level="heavy" glow={`${T.primary}44`} padding={18}>
        <div style={{ textAlign:'center', marginBottom:14 }}>
          <span style={{ color:T.primary, fontFamily:'JetBrains Mono', fontSize:10, fontWeight:600, letterSpacing:2, textTransform:'uppercase' }}>
            {match.competition} · Quart de finale
          </span>
        </div>

        <div style={{ display:'flex', alignItems:'center', gap:12 }}>
          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.home.substring(0,2)} color={match.homeColor} size={52} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:15, marginTop:6 }}>{match.home}</div>
          </div>

          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:11, marginBottom:6 }}>Dem. 20:00</div>
            <div style={{ display:'flex', gap:5 }}>
              {[[pad(h),'H'],[pad(m),'M'],[pad(s),'S']].map(([v,l]) => (
                <div key={l} style={{ background:T.s3, borderRadius:8, padding:'5px 8px', textAlign:'center', minWidth:36 }}>
                  <div style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:15, color:T.fg, lineHeight:1 }}>{v}</div>
                  <div style={{ fontFamily:'Inter', fontSize:8, color:T.muted, marginTop:2 }}>{l}</div>
                </div>
              ))}
            </div>
          </div>

          <div style={{ flex:1, textAlign:'center' }}>
            <TeamCrest name={match.away.substring(0,2)} color={match.awayColor} size={52} />
            <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:700, fontSize:15, marginTop:6 }}>{match.away}</div>
          </div>
        </div>

        <div style={{ marginTop:16 }}>
          <ArenaButton onClick={onPredict}>Verrouiller ma prédiction</ArenaButton>
        </div>
      </ArenaCard>
    </div>
  );
}

// ─── MINI TIPSTER CARD ────────────────────────────────────────────────────────
function MiniTipsterCard({ tipster }) {
  const [following, setFollowing] = useState(false);
  return (
    <ArenaCard level="subtle" style={{ minWidth:132, flexShrink:0 }} padding={12}>
      <div style={{ display:'flex', flexDirection:'column', alignItems:'center', gap:7 }}>
        <RivalaAvatar seed={tipster.name} division={tipster.division} size={42} />
        <div style={{ textAlign:'center' }}>
          <div style={{ color:T.fg, fontFamily:'Space Grotesk', fontWeight:600, fontSize:12 }}>{tipster.name}</div>
          <div style={{ marginTop:3 }}><DivisionBadge division={tipster.division} size="xs" /></div>
        </div>
        <div style={{ display:'flex', gap:12 }}>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.profit, fontFamily:'JetBrains Mono', fontWeight:700, fontSize:14 }}>{tipster.winRate}%</div>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Win</div>
          </div>
          <div style={{ textAlign:'center' }}>
            <div style={{ color:T.fg2, fontFamily:'JetBrains Mono', fontWeight:600, fontSize:14 }}>{tipster.followers}</div>
            <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9 }}>Abonnés</div>
          </div>
        </div>
        <button onClick={() => setFollowing(f => !f)} style={{
          width:'100%', padding:'6px 0', borderRadius:8,
          background: following ? 'rgba(20,231,184,0.15)' : 'transparent',
          border:`1px solid ${following ? T.primary : 'rgba(255,255,255,0.1)'}`,
          color: following ? T.primary : T.muted,
          fontFamily:'Inter', fontWeight:500, fontSize:11, cursor:'pointer',
        }}>{following ? '✓ Suivi' : 'Suivre'}</button>
      </div>
    </ArenaCard>
  );
}

// ─── UPCOMING ROW ─────────────────────────────────────────────────────────────
function UpcomingRow({ match, onClick }) {
  return (
    <ArenaCard level="subtle" padding={12} onClick={onClick} animate={false}>
      <div style={{ display:'flex', alignItems:'center', gap:10 }}>
        <div style={{ flex:1, display:'flex', alignItems:'center', gap:8 }}>
          <TeamCrest name={match.home.substring(0,2)} color={match.homeColor} size={22} />
          <span style={{ color:T.fg, fontFamily:'Inter', fontWeight:500, fontSize:13 }}>{match.home}</span>
        </div>
        <div style={{ textAlign:'center', flexShrink:0 }}>
          <div style={{ color:T.muted, fontFamily:'JetBrains Mono', fontSize:11 }}>{match.time}</div>
          <div style={{ color:T.muted, fontFamily:'Inter', fontSize:9, textTransform:'uppercase', letterSpacing:0.8, marginTop:1 }}>{match.competition}</div>
        </div>
        <div style={{ flex:1, display:'flex', alignItems:'center', gap:8, justifyContent:'flex-end' }}>
          <span style={{ color:T.fg, fontFamily:'Inter', fontWeight:500, fontSize:13 }}>{match.away}</span>
          <TeamCrest name={match.away.substring(0,2)} color={match.awayColor} size={22} />
        </div>
      </div>
    </ArenaCard>
  );
}

// ─── COUNTRY WAR ─────────────────────────────────────────────────────────────
const COUNTRY_WAR = [
  { name:'Maroc',    pts:145800, color:T.primary },
  { name:'Algérie',  pts:132400, color:T.accent  },
  { name:'Tunisie',  pts:98200,  color:T.warn    },
  { name:'Égypte',   pts:87500,  color:'#D93636' },
  { name:'Arabie S.', pts:76300, color:T.profit  },
];

function CountryWarSection() {
  const max = COUNTRY_WAR[0].pts;
  return (
    <ArenaCard level="standard" padding={16} animate={false}>
      {COUNTRY_WAR.map((c, i) => (
        <div key={c.name} style={{ display:'flex', alignItems:'center', gap:10, marginBottom: i < COUNTRY_WAR.length-1 ? 12 : 0 }}>
          <span style={{ fontFamily:'JetBrains Mono', fontWeight:700, fontSize:11, color:T.muted, width:14 }}>{i+1}</span>
          <span style={{ fontFamily:'Inter', fontSize:12, color:T.fg2, width:58, flexShrink:0 }}>{c.name}</span>
          <div style={{ flex:1, height:5, borderRadius:3, background:T.s3, overflow:'hidden' }}>
            <div style={{
              height:'100%', borderRadius:3,
              width:`${(c.pts/max)*100}%`,
              background: i===0 ? `linear-gradient(90deg,${T.primary},${T.accent})` : c.color,
              transition:'width 1.2s cubic-bezier(0.4,0,0.2,1)',
            }} />
          </div>
          <span style={{ fontFamily:'JetBrains Mono', fontWeight:600, fontSize:10, color:T.fg2, width:40, textAlign:'right' }}>
            {(c.pts/1000).toFixed(0)}K
          </span>
        </div>
      ))}
    </ArenaCard>
  );
}

// ─── HOME SCREEN ──────────────────────────────────────────────────────────────
function HomeScreen({ onMatchTap, onNavigate, streakActive=true }) {
  const liveMatches     = MATCHES.filter(m => m.status === 'live');
  const upcomingMatches = MATCHES.filter(m => m.status === 'upcoming');
  const derbyMatch      = MATCHES[2]; // Maroc vs Algérie

  return (
    <div data-screen-label="01 Home" style={{
      height:'100%', overflowY:'auto', overflowX:'hidden',
      paddingBottom:90, scrollbarWidth:'none',
    }}>
      <style>{`div::-webkit-scrollbar{display:none}`}</style>

      {/* ── Sticky header ── */}
      <div style={{
        position:'sticky', top:0, zIndex:50,
        display:'flex', alignItems:'center', gap:8, padding:'14px 16px',
        backdropFilter:'blur(20px)', WebkitBackdropFilter:'blur(20px)',
        background:'rgba(5,14,18,0.88)',
        borderBottom:'0.5px solid rgba(255,255,255,0.04)',
      }}>
        <div style={{ flex:1 }}>
          {/* Double-R Rivala wordmark */}
          <svg width="90" height="22" viewBox="0 0 90 22">
            <text fontFamily="Space Grotesk" fontWeight="700" fontSize="20" fill={T.primary} y="18">RIVALA</text>
          </svg>
        </div>
        <CoinChip balance={2450} />
        <div style={{ position:'relative', cursor:'pointer', padding:4 }}>
          <BellIcon />
          <div style={{ position:'absolute', top:4, right:4, width:7, height:7, borderRadius:'50%', background:T.primary, border:`1.5px solid ${T.bg}` }} />
        </div>
        <RivalaAvatar seed="ZizouFan93" division="captain" size={32} />
      </div>

      {/* ── Streak banner ── */}
      {streakActive && <StreakBanner days={5} />}

      {/* ── Live now ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Live maintenant" onAction={() => onNavigate(2)} />
      </div>
      <div style={{ display:'flex', gap:12, padding:'0 16px 4px', overflowX:'auto', scrollbarWidth:'none' }}>
        {liveMatches.map(m => (
          <MatchCard key={m.id} match={m} onClick={() => onMatchTap(m)} />
        ))}
        {/* Upcoming peek */}
        {upcomingMatches.slice(0,1).map(m => (
          <MatchCard key={m.id} match={m} onClick={() => onMatchTap(m)} />
        ))}
      </div>

      {/* ── Derby card ── */}
      <div style={{ padding:'20px 0 0' }}>
        <div style={{ padding:'0 16px' }}><SectionHeader title="Ton derby" /></div>
        <DerbyCard match={derbyMatch} onPredict={() => onMatchTap(derbyMatch)} />
      </div>

      {/* ── Tipsters ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Tipsters à suivre" onAction={() => onNavigate(1)} />
      </div>
      <div style={{ display:'flex', gap:10, padding:'0 16px 4px', overflowX:'auto', scrollbarWidth:'none' }}>
        {TIPSTERS.map(t => <MiniTipsterCard key={t.id} tipster={t} />)}
      </div>

      {/* ── Guerre des nations ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="Guerre des nations" />
        <CountryWarSection />
      </div>

      {/* ── À venir ── */}
      <div style={{ padding:'20px 16px 0' }}>
        <SectionHeader title="À venir ce soir" onAction={() => onNavigate(2)} />
        <div style={{ display:'flex', flexDirection:'column', gap:8 }}>
          {upcomingMatches.map(m => (
            <UpcomingRow key={m.id} match={m} onClick={() => onMatchTap(m)} />
          ))}
        </div>
      </div>
    </div>
  );
}

window.HomeScreen = HomeScreen;
