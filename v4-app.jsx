/* ─── v4 AURORA — APP SHELL + TWEAKS ─────────────────────────────────── */

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "lang": "fr",
  "reduceMotion": false,
  "streak": 7,
  "screen": "home",
  "auroraIntensity": 1
} /*EDITMODE-END*/;

const SCREENS = [
['splash', 'Splash'],
['onboarding', 'Onboarding'],
['home', 'Home'],
['match', 'Live Match'],
['predict', 'Prediction Sheet'],
['tipsters', 'Tipsters'],
['tipster', 'Tipster Profile'],
['chat', 'Chat Room'],
['leaderboard', 'Leaderboard'],
['profile', 'Profile'],
['wallet', 'Wallet'],
['notifs', 'Notifications'],
['empty', 'Empty State']];


function App() {
  const [tw, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const [screen, setScreen] = useState(tw.screen || 'splash');
  const [matchId, setMatchId] = useState('m1');
  const [tipsterId, setTipsterId] = useState('t1');
  const [predictOpen, setPredictOpen] = useState(false);
  const [winModal, setWinModal] = useState(false);
  const [confetti, setConfetti] = useState(false);

  // Sync screen → tweak
  useEffect(() => {if (screen !== tw.screen) setTweak('screen', screen);}, [screen]);
  useEffect(() => {if (tw.screen && tw.screen !== screen) setScreen(tw.screen);}, [tw.screen]);

  const lang = tw.lang || 'fr';
  const t = STRINGS[lang] || STRINGS.fr;
  const dir = lang === 'ar' ? 'rtl' : 'ltr';

  useEffect(() => {
    document.documentElement.lang = lang;
    document.documentElement.dir = dir;
  }, [lang, dir]);

  const openMatch = (id) => {setMatchId(id);setScreen('match');};
  const openPredict = (id) => {setMatchId(id);setPredictOpen(true);};
  const openTipster = (id) => {setTipsterId(id);setScreen('tipster');};
  const confirmPick = () => {
    setPredictOpen(false);
    setConfetti(true);
    if (navigator.vibrate) navigator.vibrate([10, 30, 10]);
    setTimeout(() => setWinModal(true), 350);
    setTimeout(() => setConfetti(false), 2000);
  };

  // Apply reduce-motion via class
  const rmCls = tw.reduceMotion ? 'rm-on' : '';

  const renderScreen = () => {
    switch (screen) {
      case 'splash':return <SplashScreen onDone={() => setScreen('onboarding')} t={t} />;
      case 'onboarding':return <OnboardingScreen onDone={() => setScreen('home')} t={t} />;
      case 'home':return <HomeScreen onMatch={openMatch} onPredict={openPredict} onTipster={openTipster} onNotifs={() => setScreen('notifs')} onChat={() => setScreen('chat')} onLeaderboard={() => setScreen('leaderboard')} onProfile={() => setScreen('profile')} onTipstersTab={() => setScreen('tipsters')} streak={tw.streak} t={t} />;
      case 'match':return <MatchScreen matchId={matchId} onBack={() => setScreen('home')} onPredict={() => setPredictOpen(true)} onChat={() => setScreen('chat')} t={t} />;
      case 'tipsters':return <TipstersScreen onTipster={openTipster} t={t} />;
      case 'tipster':return <TipsterProfileScreen tipsterId={tipsterId} onBack={() => setScreen('tipsters')} t={t} />;
      case 'chat':return <ChatScreen onBack={() => setScreen('match')} t={t} />;
      case 'leaderboard':return <LeaderboardScreen onProfile={openTipster} t={t} />;
      case 'profile':return <ProfileScreen onWallet={() => setScreen('wallet')} onNotifs={() => setScreen('notifs')} streak={tw.streak} t={t} />;
      case 'wallet':return <WalletScreen onBack={() => setScreen('profile')} t={t} />;
      case 'notifs':return <NotifsScreen onBack={() => setScreen('profile')} t={t} />;
      case 'empty':return <NotifsScreen onBack={() => setScreen('profile')} t={t} empty />;
      case 'predict':return <HomeScreen onMatch={openMatch} onPredict={openPredict} onTipster={openTipster} onNotifs={() => setScreen('notifs')} onChat={() => setScreen('chat')} onLeaderboard={() => setScreen('leaderboard')} onProfile={() => setScreen('profile')} onTipstersTab={() => setScreen('tipsters')} streak={tw.streak} t={t} />;
      default:return null;
    }
  };

  // Auto-open predict sheet when on predict screen
  useEffect(() => {
    if (screen === 'predict') setPredictOpen(true);
  }, [screen]);

  return (
    <div className={rmCls} style={{
      width: '100vw', height: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
      background: 'radial-gradient(ellipse at 50% 30%, #0a1820 0%, #020609 60%, #000 100%)',
      overflow: 'hidden', position: 'relative'
    }}>
      {/* Phone frame */}
      <div dir={dir} style={{
        position: 'relative', height: 844, borderRadius: 54, overflow: 'hidden',
        background: T.bg,
        border: '10px solid #0a0d10',
        boxShadow: '0 0 0 2px #1a1d20, 0 40px 100px rgba(0,0,0,.7), 0 0 80px rgba(20,231,184,.08)',
        flexShrink: 0, width: "90px"
      }}>
        {/* Aurora layer (background of phone) */}
        <div style={{ position: 'absolute', inset: 0, background: T.bg, zIndex: 0 }} />
        <div style={{ opacity: tw.auroraIntensity }}>
          <AuroraBackground />
        </div>

        {/* Status bar (fake iOS) */}
        <div style={{ position: 'absolute', top: 0, left: 0, right: 0, height: 47, zIndex: 50, display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', padding: '0 28px 8px', pointerEvents: 'none' }}>
          <span style={{ ...TY.monoMd, fontSize: 14, color: T.fg, fontWeight: 700 }}>9:41</span>
          {/* Dynamic Island */}
          <div style={{ position: 'absolute', top: 11, left: '50%', transform: 'translateX(-50%)', width: 120, height: 32, borderRadius: 99, background: '#000' }} />
          <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
            {/* signal */}
            <svg width="17" height="11" viewBox="0 0 17 11" fill={T.fg}><rect x="0" y="7" width="3" height="4" rx="1" /><rect x="5" y="5" width="3" height="6" rx="1" /><rect x="10" y="2" width="3" height="9" rx="1" /></svg>
            {/* wifi */}
            <svg width="16" height="11" viewBox="0 0 16 11" fill={T.fg}><path d="M8 11 L10 9 A2.83 2.83 0 0 0 6 9 Z" /><path d="M8 7 L12 3 A5.66 5.66 0 0 0 4 3 Z" opacity=".9" /><path d="M8 3 L14 -3 A8.49 8.49 0 0 0 2 -3 Z" opacity=".7" /></svg>
            {/* battery */}
            <svg width="27" height="12" viewBox="0 0 27 12"><rect x="0" y="0" width="22" height="12" rx="3" fill="none" stroke={T.fg} strokeOpacity=".4" /><rect x="2" y="2" width="18" height="8" rx="1.5" fill={T.fg} /><rect x="23" y="4" width="2" height="4" rx="1" fill={T.fg} fillOpacity=".4" /></svg>
          </div>
        </div>

        {/* Screen content */}
        <div style={{ position: 'absolute', inset: 0, zIndex: 2 }}>
          {renderScreen()}
        </div>

        {/* Bottom home indicator */}
        <div style={{ position: 'absolute', bottom: 8, left: '50%', transform: 'translateX(-50%)', width: 134, height: 5, borderRadius: 99, background: T.fg, opacity: .85, zIndex: 60, pointerEvents: 'none' }} />

        {/* Prediction sheet (overlay) */}
        <PredictionSheet open={predictOpen} matchId={matchId} onClose={() => setPredictOpen(false)} onConfirm={confirmPick} t={t} />

        {/* Win modal */}
        {winModal && <WinModal onClose={() => setWinModal(false)} t={t} />}

        {/* Confetti */}
        {confetti && <Confetti count={28} />}
      </div>

      {/* Tweaks panel */}
      <TweaksPanel title="Tweaks">
        <TweakSection title="Demo">
          <TweakSelect label="Screen" value={tw.screen || 'home'} onChange={(v) => {setTweak('screen', v);setScreen(v);}} options={SCREENS.map(([v, l]) => ({ value: v, label: l }))} />
          <TweakButton onClick={() => {setConfetti(true);setWinModal(true);if (navigator.vibrate) navigator.vibrate([20, 40, 20, 40, 20]);setTimeout(() => setConfetti(false), 2200);}}>🎉 Trigger Win Celebration</TweakButton>
          <TweakButton onClick={() => setPredictOpen(true)}>📲 Open Prediction Sheet</TweakButton>
        </TweakSection>
        <TweakSection title="Locale">
          <TweakRadio label="Language" value={tw.lang || 'fr'} onChange={(v) => setTweak('lang', v)} options={[{ value: 'fr', label: 'FR' }, { value: 'en', label: 'EN' }, { value: 'ar', label: 'AR' }]} />
        </TweakSection>
        <TweakSection title="Motion & Vibe">
          <TweakToggle label="Reduce motion" value={!!tw.reduceMotion} onChange={(v) => setTweak('reduceMotion', v)} />
          <TweakSlider label="Aurora intensity" min={0} max={1.4} step={.1} value={tw.auroraIntensity ?? 1} onChange={(v) => setTweak('auroraIntensity', v)} />
        </TweakSection>
        <TweakSection title="State">
          <TweakSlider label="Streak (days)" min={0} max={30} step={1} value={tw.streak ?? 7} onChange={(v) => setTweak('streak', v)} />
        </TweakSection>
      </TweaksPanel>
    </div>);

}

/* ─── Win celebration modal ─── */
function WinModal({ onClose, t }) {
  const [count, setCount] = useState(0);
  useEffect(() => {
    const start = Date.now();
    const target = 1850;
    const dur = 800;
    const id = setInterval(() => {
      const p = Math.min((Date.now() - start) / dur, 1);
      setCount(Math.round(target * p));
      if (p >= 1) clearInterval(id);
    }, 30);
    return () => clearInterval(id);
  }, []);
  return (
    <div onClick={onClose} style={{ position: 'absolute', inset: 0, zIndex: 80, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 24, background: 'rgba(2,6,9,.7)', backdropFilter: 'blur(8px)', animation: 'fadeUp 300ms' }}>
      <div className="lg-heavy" onClick={(e) => e.stopPropagation()} style={{ padding: '28px 24px', borderRadius: R.xl, width: '100%', maxWidth: 320, textAlign: 'center', position: 'relative',
        boxShadow: `0 0 60px ${T.profit}55, 0 24px 64px rgba(0,0,0,.6)`, border: `1px solid ${T.profit}55` }}>
        <Specular radius={R.xl} />
        <div style={{ fontSize: 56, marginBottom: 8, position: 'relative', zIndex: 2 }}>🏆</div>
        <div style={{ ...TY.monoSm, color: T.profit, letterSpacing: 2, marginBottom: 8, position: 'relative', zIndex: 2 }}>WIN CONFIRMED</div>
        <div style={{ ...TY.h1, color: T.fg, marginBottom: 14, position: 'relative', zIndex: 2 }}>Pick gagné !</div>
        <div style={{ ...TY.monoHero, fontSize: 48, color: T.gold, marginBottom: 6, letterSpacing: '-1px', position: 'relative', zIndex: 2,
          textShadow: `0 0 24px ${T.gold}88` }}>+{count.toLocaleString()}</div>
        <div style={{ ...TY.body, color: T.muted, marginBottom: 18, position: 'relative', zIndex: 2 }}>{t.coins} ajoutés à ton wallet</div>
        <div style={{ height: 6, borderRadius: 99, background: 'rgba(255,255,255,.06)', overflow: 'hidden', marginBottom: 18, position: 'relative', zIndex: 2 }}>
          <div style={{ height: '100%', width: `${Math.min(count / 1850 * 73, 73)}%`, background: `linear-gradient(90deg,${T.div.captain},${T.div.ultra})`, boxShadow: `0 0 12px ${T.div.captain}` }} />
        </div>
        <LGButton variant="primary" full onClick={onClose}>Continuer →</LGButton>
      </div>
    </div>);

}

ReactDOM.createRoot(document.getElementById('root')).render(<App />);