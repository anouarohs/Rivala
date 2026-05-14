/* ─── RIVALA v11 — TOKENS + i18n + DATA ─────────────────────────── */
const {useState,useEffect,useRef,useMemo,useCallback,Fragment}=React;

/* PALETTE — locked per §2.1 of v11 brief */
const C={
  bg:'#050E12',
  surface2:'#071018',
  surface3:'#0D1924',
  surfaceHover:'#131F2C',
  fg:'#E6EAEE',
  fg2:'#B8C2CC',
  fgMute:'#8B95A1',
  fgDim:'#5A6470',
  border:'rgba(255,255,255,.08)',
  borderHi:'rgba(255,255,255,.14)',

  /* accents */
  primary:'#14E7B8',  /* teal neon */
  primaryHi:'#22F5C7',
  accent:'#1FD5FF',   /* cyan */
  accentHi:'#5BE0FF',
  gold:'#D4AF37',
  goldHi:'#F5C518',
  amber:'#D7972F',    /* warning / sponsored label */

  /* semantic */
  profit:'#18C866',
  loss:'#E0455B',
  live:'#FF4757',

  /* divisions — violet restricted to Ultra */
  divRookie:'#78848F',
  divStarter:'#3B82F6',
  divCaptain:'#10B981',
  divUltra:'#7C3AED',
  divElite:'#D4AF37',
  divLegend:'#BE123C',
  divIcon:'#0A0A0A',
};

const GRAD={
  primary:'linear-gradient(135deg,#22F5C7 0%,#1FD5FF 100%)',
  aurora:'linear-gradient(135deg,rgba(20,231,184,.10) 0%,rgba(31,213,255,.06) 50%,rgba(245,197,24,.04) 100%)',
  stadium:'radial-gradient(ellipse at 50% 30%,rgba(20,231,184,.12) 0%,rgba(5,14,18,1) 60%)',
  gold:'linear-gradient(135deg,#F5C518 0%,#D4AF37 100%)',
  loss:'linear-gradient(135deg,#FF6B7A 0%,#E0455B 100%)',
  live:'linear-gradient(135deg,#FF4757 0%,#FF1744 100%)',
};

const T={
  display1:{fontFamily:"'Anton',sans-serif",fontWeight:400,letterSpacing:'-.01em',lineHeight:.9,textTransform:'uppercase'},
  display2:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:36,letterSpacing:'-.5px',lineHeight:1.05},
  display3:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:24,letterSpacing:'-.2px',lineHeight:1.1},
  title:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:600,fontSize:18,letterSpacing:'-.1px',lineHeight:1.2},
  titleSm:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:600,fontSize:15,lineHeight:1.25},
  body:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:14,lineHeight:1.5},
  bodySm:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:13,lineHeight:1.45},
  bodyMd:{fontFamily:"'Inter',sans-serif",fontWeight:500,fontSize:14,lineHeight:1.45},
  caption:{fontFamily:"'Inter',sans-serif",fontWeight:500,fontSize:11,letterSpacing:'.8px',textTransform:'uppercase',lineHeight:1.3},
  mono:{fontFamily:"'JetBrains Mono',monospace",fontFeatureSettings:"'tnum'",fontVariantNumeric:'tabular-nums'},
  monoSm:{fontFamily:"'JetBrains Mono',monospace",fontWeight:600,fontSize:11,letterSpacing:'.6px',fontVariantNumeric:'tabular-nums'},
  monoMd:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:16,fontVariantNumeric:'tabular-nums'},
  monoLg:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:28,letterSpacing:'-.2px',fontVariantNumeric:'tabular-nums'},
  monoXl:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:54,letterSpacing:'-.8px',fontVariantNumeric:'tabular-nums',lineHeight:1},
  micro:{fontFamily:"'JetBrains Mono',monospace",fontWeight:500,fontSize:11,fontVariantNumeric:'tabular-nums'},
};

const SP={1:4,2:8,3:12,4:16,5:20,6:24,8:32,10:40,12:48,16:64};
const R={xs:6,sm:8,md:12,lg:16,xl:20,xxl:28,pill:999};

/* DIVISIONS */
const DIV={
  rookie:{label:'Rookie',color:C.divRookie,grad:'linear-gradient(135deg,#9AA5B0,#4A5460)',rank:1},
  starter:{label:'Starter',color:C.divStarter,grad:'linear-gradient(135deg,#5BA1FF,#2563EB)',rank:2},
  captain:{label:'Captain',color:C.divCaptain,grad:'linear-gradient(135deg,#34D399,#059669)',rank:3},
  ultra:{label:'Ultra',color:C.divUltra,grad:'linear-gradient(135deg,#A78BFA,#7C3AED)',rank:4},
  elite:{label:'Elite',color:C.divElite,grad:'linear-gradient(135deg,#F5C518,#A0801A)',rank:5},
  legend:{label:'Legend',color:C.divLegend,grad:'linear-gradient(135deg,#FB7185,#BE123C)',rank:6},
  icon:{label:'Icon',color:'#E5E4E2',grad:'linear-gradient(135deg,#1F1F1F,#0A0A0A)',rank:7,rim:C.gold},
};

/* ── STRICT i18n — never hard-code strings outside this object ── */
const STR={
  fr:{
    /* nav */
    home:'Accueil', live:'Live', predict:'Prédire', tipsters:'Tipsters', profile:'Profil',
    games:'Jeux', leaderboard:'Classement', wallet:'Portefeuille', settings:'Paramètres',
    search:'Rechercher', chat:'Salons',
    /* chat */
    chatTitle:'Salons', chatSub:'Discute, célèbre, provoque.',
    chatNational:'Rivalités nationales', chatLive:'Salons live', chatLeagues:'Ligues', chatCountries:'Championnats',
    chatMembers:'membres', chatTyping:'écrit…', chatSendPh:'Tape ton pronostic…',
    chatShareMyPick:'Partager mon pick', chatPinnedPick:'PRÉDICTION PARTAGÉE', chatPickPending:'EN COURS', chatPickWon:'GAGNÉ', chatPickLost:'PERDU',
    /* dynamic island */
    diMatchLive:'EN DIRECT', diStreak:'STREAK', diCoins:'+',
    /* notifs */
    notifsTitle:'Notifications', notifToday:'Aujourd\'hui', notifYesterday:'Hier', notifEarlier:'Plus tôt', notifEmpty:'Tu es à jour',
    /* common */
    back:'Retour', skip:'Passer', next:'Suivant', done:'Terminé', cancel:'Annuler',
    save:'Enregistrer', share:'Partager', seeAll:'Voir tout', viewAll:'Voir tout',
    confirm:'Confirmer', verify:'Vérifier', verified:'Vérifié', notVerified:'Non vérifié',
    follow:'Suivre', following:'Abonné', unfollow:'Ne plus suivre',
    /* tagline */
    tagline:'Le foot, en live, entre rivaux.',
    tapToContinue:'Touche pour continuer',
    /* onboarding */
    chooseLang:'Choisis ta langue', chooseCountry:'Choisis ton pays', chooseClub:'Choisis ton club',
    onbStep:'Étape', age17:'17 ans et plus · Coins virtuels uniquement',
    /* auth */
    contApple:'Continuer avec Apple', contGoogle:'Continuer avec Google', contEmail:'Email + code',
    whyNoPwd:'Pourquoi pas de mot de passe ?',
    /* home */
    countryWar:'Guerre des pays · 24h', liveNow:'En direct', yourDerby:'Ton derby',
    tipstersToFollow:'Tipsters à suivre', sponsored:'Sponsorisé',
    tipsterOfWeek:'Tipster de la semaine', voteEndsIn:'Vote termine dans',
    friendsActivity:'Amis en action', missionsDay:'Missions du jour',
    lockPick:'Verrouille ta prédiction', kickoffIn:'Coup d\'envoi dans',
    /* match */
    predictions:'Prédictions', stats:'Stats', lineups:'Compos', chat:'Chat',
    crowdPicks:'Prédictions des rivaux', yourPick:'Ton pick',
    /* prediction */
    pickTitle:'Verrouille ta prédiction', oneXTwo:'1·X·2', exactScore:'Score exact', overUnder:'Plus / Moins 2.5',
    stake:'Mise', booster:'Booster', potentialWin:'Gain potentiel', lockIn:'Verrouiller',
    /* tipster */
    winRate:'Taux 30j', roi:'ROI 30j', trustScore:'Trust score', followers:'Abonnés',
    notify:'Notifier', priority:'Priorité', free:'Gratuit',
    telegram:'Telegram', whatsapp:'WhatsApp',
    verifyChannels:'Vérifie tes canaux', verifyTipster:'Vérifier mon profil',
    verifyIntro:'Augmente ta confiance auprès des rivaux',
    /* verify steps */
    vStep1:'Profil de base', vStep2:'Canal Telegram', vStep3:'Canal WhatsApp',
    vEnterTg:'Colle ton @username Telegram', vEnterWa:'Numéro WhatsApp (E.164)',
    vSendCode:'Envoie ce code à @RivalaVerifyBot',
    vEnterOtp:'Saisis le code reçu',
    vBadge1:'Tipster vérifié', vBadge2:'Telegram vérifié', vBadge3:'WhatsApp vérifié',
    /* wallet */
    balance:'Solde', topUp:'Acheter coins', history:'Historique', invite:'Inviter +500', store:'Boutique',
    virtualOnly:'Coins virtuels uniquement · Pas d\'argent réel · Pas un produit de jeu d\'argent',
    /* leaderboard */
    lbCountry:'Pays', lbLeague:'Ligue', lbWorld:'Monde', lbTipsters:'Tipsters',
    week:'Semaine', month:'Mois', season:'Saison', yourRank:'Ton rang', topPct:'Top',
    /* profile */
    coins:'Coins', xp:'XP', recentForm:'Forme récente',
    /* settings */
    account:'Compte', preferences:'Préférences', privacy:'Confidentialité', about:'À propos', support:'Support',
    language:'Langue', notifs:'Notifications', sound:'Son', reduceMotion:'Réduire animations', forceRtl:'Forcer RTL',
    logout:'Déconnexion',
    /* search */
    searchPh:'Cherche un match, tipster, stat…',
    searchAi:'Généré par Rivala AI',
    suggested:'Suggestions', recent:'Récentes',
    /* games */
    gamesHub:'Joue. Gagne. Recommence.',
    wheelTitle:'Roue des rivaux', wheelSub:'1 spin gratuit par jour',
    penaltyTitle:'Tir au but', penaltySub:'100 coins · Gagne jusqu\'à 2000',
    scratchTitle:'Carte à gratter', scratchSub:'Gratis toutes les 4h',
    spinNow:'Spin', shootNow:'Tirer', scratchNow:'Gratter',
    goal:'BUT', miss:'RATÉ', saved:'ARRÊT',
    /* celebrations */
    win:'GAGNÉ', share2:'Partager', continue:'Continuer', predictNext:'Prédire le suivant',
    /* misc */
    sponsoredPick:'Pick sponsorisé', adWatch:'Regarde une pub 30s — gagne +200 coins',
    adWatchNow:'Regarder', adSkip:'Passer',
    minutesShort:'min', live2:'LIVE',
    sponsoredCta:'En savoir plus', dismissAd:'Cacher',
    /* missions */
    missionPredict:'Verrouille 3 picks aujourd\'hui',
    missionFollow:'Suis un nouveau tipster',
    missionChat:'Participe à un chat live',
    /* country war labels */
    points:'pts',
    /* division up */
    divUp:'NOUVELLE DIVISION',
  },
  en:{
    home:'Home', live:'Live', predict:'Predict', tipsters:'Tipsters', profile:'Profile',
    games:'Games', leaderboard:'Leaderboard', wallet:'Wallet', settings:'Settings', search:'Search',
    chat:'Chat',
    chatTitle:'Chat', chatSub:'Tap, celebrate, taunt.',
    chatNational:'National rivalries', chatLive:'Live rooms', chatLeagues:'Leagues', chatCountries:'Championships',
    chatMembers:'members', chatTyping:'typing…', chatSendPh:'Type your take…',
    chatShareMyPick:'Share my pick', chatPinnedPick:'SHARED PICK', chatPickPending:'PENDING', chatPickWon:'WON', chatPickLost:'LOST',
    diMatchLive:'LIVE', diStreak:'STREAK', diCoins:'+',
    notifsTitle:'Notifications', notifToday:'Today', notifYesterday:'Yesterday', notifEarlier:'Earlier', notifEmpty:'All caught up',
    back:'Back', skip:'Skip', next:'Next', done:'Done', cancel:'Cancel',
    save:'Save', share:'Share', seeAll:'See all', viewAll:'View all',
    confirm:'Confirm', verify:'Verify', verified:'Verified', notVerified:'Unverified',
    follow:'Follow', following:'Following', unfollow:'Unfollow',
    tagline:'Football. Live. Rivals.',
    tapToContinue:'Tap to continue',
    chooseLang:'Choose your language', chooseCountry:'Choose your country', chooseClub:'Choose your club',
    onbStep:'Step', age17:'17+ · Virtual coins only',
    contApple:'Continue with Apple', contGoogle:'Continue with Google', contEmail:'Email + OTP',
    whyNoPwd:'Why no password?',
    countryWar:'Country War · 24h', liveNow:'Live now', yourDerby:'Your derby',
    tipstersToFollow:'Tipsters to follow', sponsored:'Sponsored',
    tipsterOfWeek:'Tipster of the Week', voteEndsIn:'Vote ends in',
    friendsActivity:'Friends in action', missionsDay:'Daily missions',
    lockPick:'Lock your pick', kickoffIn:'Kickoff in',
    predictions:'Predictions', stats:'Stats', lineups:'Lineups', chat:'Chat',
    crowdPicks:'Crowd picks', yourPick:'Your pick',
    pickTitle:'Lock your pick', oneXTwo:'1·X·2', exactScore:'Exact score', overUnder:'Over / Under 2.5',
    stake:'Stake', booster:'Booster', potentialWin:'Potential win', lockIn:'Lock in',
    winRate:'Win rate 30d', roi:'ROI 30d', trustScore:'Trust score', followers:'Followers',
    notify:'Notify', priority:'Priority', free:'Free',
    telegram:'Telegram', whatsapp:'WhatsApp',
    verifyChannels:'Verify your channels', verifyTipster:'Verify my profile',
    verifyIntro:'Boost your trust score',
    vStep1:'Base profile', vStep2:'Telegram channel', vStep3:'WhatsApp channel',
    vEnterTg:'Paste your Telegram @username', vEnterWa:'WhatsApp number (E.164)',
    vSendCode:'Send this code to @RivalaVerifyBot',
    vEnterOtp:'Enter the code you received',
    vBadge1:'Verified tipster', vBadge2:'Telegram verified', vBadge3:'WhatsApp verified',
    balance:'Balance', topUp:'Buy coins', history:'History', invite:'Invite +500', store:'Store',
    virtualOnly:'Virtual coins only · No real money · Not a gambling product',
    lbCountry:'Country', lbLeague:'League', lbWorld:'World', lbTipsters:'Tipsters',
    week:'Week', month:'Month', season:'Season', yourRank:'Your rank', topPct:'Top',
    coins:'Coins', xp:'XP', recentForm:'Recent form',
    account:'Account', preferences:'Preferences', privacy:'Privacy', about:'About', support:'Support',
    language:'Language', notifs:'Notifications', sound:'Sound', reduceMotion:'Reduce motion', forceRtl:'Force RTL',
    logout:'Logout',
    searchPh:'Search match, tipster, stat…',
    searchAi:'Generated by Rivala AI',
    suggested:'Suggested', recent:'Recent',
    gamesHub:'Play. Win. Repeat.',
    wheelTitle:'Wheel of Rivalry', wheelSub:'1 free spin daily',
    penaltyTitle:'Penalty Shootout', penaltySub:'100 coins · Win up to 2000',
    scratchTitle:'Scratch Card', scratchSub:'Free every 4h',
    spinNow:'Spin', shootNow:'Shoot', scratchNow:'Scratch',
    goal:'GOAL', miss:'MISS', saved:'SAVED',
    win:'WIN', share2:'Share', continue:'Continue', predictNext:'Predict next',
    sponsoredPick:'Sponsored pick', adWatch:'Watch a 30s ad — earn +200 coins',
    adWatchNow:'Watch', adSkip:'Skip',
    minutesShort:'min', live2:'LIVE',
    sponsoredCta:'Learn more', dismissAd:'Hide',
    missionPredict:'Lock in 3 picks today',
    missionFollow:'Follow a new tipster',
    missionChat:'Join a live chat',
    points:'pts',
    divUp:'NEW DIVISION',
  },
  ar:{
    home:'الرئيسية', live:'مباشر', predict:'توقع', tipsters:'الخبراء', profile:'الملف',
    games:'الألعاب', leaderboard:'الترتيب', wallet:'المحفظة', settings:'الإعدادات', search:'بحث',
    chat:'الدردشة',
    chatTitle:'الدردشة', chatSub:'تفاعل، احتفل، تحدّ.',
    chatNational:'منافسات وطنية', chatLive:'غرف مباشرة', chatLeagues:'الدوريات', chatCountries:'البطولات',
    chatMembers:'عضو', chatTyping:'يكتب…', chatSendPh:'اكتب توقعك…',
    chatShareMyPick:'شارك توقعي', chatPinnedPick:'توقع مشارك', chatPickPending:'قيد التنفيذ', chatPickWon:'ربح', chatPickLost:'خسر',
    diMatchLive:'مباشر', diStreak:'سلسلة', diCoins:'+',
    notifsTitle:'الإشعارات', notifToday:'اليوم', notifYesterday:'أمس', notifEarlier:'سابقاً', notifEmpty:'لا إشعارات جديدة',
    back:'رجوع', skip:'تخطي', next:'التالي', done:'تم', cancel:'إلغاء',
    save:'حفظ', share:'مشاركة', seeAll:'الكل', viewAll:'الكل',
    confirm:'تأكيد', verify:'تحقق', verified:'موثّق', notVerified:'غير موثّق',
    follow:'متابعة', following:'متابع', unfollow:'إلغاء',
    tagline:'كرة القدم. مباشرة. منافسين.',
    tapToContinue:'اضغط للمتابعة',
    chooseLang:'اختر لغتك', chooseCountry:'اختر بلدك', chooseClub:'اختر ناديك',
    onbStep:'خطوة', age17:'17+ · عملات افتراضية فقط',
    contApple:'متابعة بـ Apple', contGoogle:'متابعة بـ Google', contEmail:'بريد إلكتروني',
    whyNoPwd:'لماذا بدون كلمة سر؟',
    countryWar:'حرب البلدان · 24س', liveNow:'مباشر الآن', yourDerby:'مباراتك',
    tipstersToFollow:'خبراء للمتابعة', sponsored:'إعلان',
    tipsterOfWeek:'خبير الأسبوع', voteEndsIn:'ينتهي التصويت في',
    friendsActivity:'نشاط الأصدقاء', missionsDay:'مهام اليوم',
    lockPick:'سجّل توقعك', kickoffIn:'الانطلاق في',
    predictions:'توقعات', stats:'إحصائيات', lineups:'التشكيلات', chat:'الدردشة',
    crowdPicks:'توقعات المنافسين', yourPick:'توقعك',
    pickTitle:'سجّل توقعك', oneXTwo:'1·X·2', exactScore:'النتيجة', overUnder:'فوق/تحت 2.5',
    stake:'الرهان', booster:'معزز', potentialWin:'الربح المحتمل', lockIn:'تأكيد',
    winRate:'نسبة الفوز', roi:'العائد', trustScore:'الثقة', followers:'المتابعون',
    notify:'تنبيه', priority:'أولوية', free:'مجاناً',
    telegram:'تليجرام', whatsapp:'واتساب',
    verifyChannels:'تحقق من قنواتك', verifyTipster:'وثّق ملفي',
    verifyIntro:'ارفع درجة ثقتك',
    vStep1:'الملف الأساسي', vStep2:'قناة تليجرام', vStep3:'قناة واتساب',
    vEnterTg:'الصق @اسمك على تليجرام', vEnterWa:'رقم واتساب',
    vSendCode:'أرسل هذا الرمز إلى @RivalaVerifyBot',
    vEnterOtp:'أدخل الرمز المستلم',
    vBadge1:'خبير موثّق', vBadge2:'تليجرام موثّق', vBadge3:'واتساب موثّق',
    balance:'الرصيد', topUp:'شراء عملات', history:'السجل', invite:'دعوة +500', store:'المتجر',
    virtualOnly:'عملات افتراضية · بدون مال حقيقي · ليست منتج قمار',
    lbCountry:'البلد', lbLeague:'الدوري', lbWorld:'العالم', lbTipsters:'الخبراء',
    week:'أسبوع', month:'شهر', season:'موسم', yourRank:'ترتيبك', topPct:'الأعلى',
    coins:'عملات', xp:'خبرة', recentForm:'الأداء الأخير',
    account:'الحساب', preferences:'التفضيلات', privacy:'الخصوصية', about:'حول', support:'الدعم',
    language:'اللغة', notifs:'الإشعارات', sound:'الصوت', reduceMotion:'قلّل الحركة', forceRtl:'إجبار يمين-يسار',
    logout:'تسجيل خروج',
    searchPh:'ابحث عن مباراة، خبير، إحصائية…',
    searchAi:'بواسطة Rivala AI',
    suggested:'مقترح', recent:'حديث',
    gamesHub:'العب. اربح. كرر.',
    wheelTitle:'عجلة المنافسة', wheelSub:'دورة مجانية يوميا',
    penaltyTitle:'ضربة جزاء', penaltySub:'100 عملة · اربح حتى 2000',
    scratchTitle:'بطاقة الحظ', scratchSub:'مجانية كل 4 ساعات',
    spinNow:'لف', shootNow:'سدد', scratchNow:'احكّ',
    goal:'هدف', miss:'ضائع', saved:'تصدي',
    win:'فوز', share2:'مشاركة', continue:'متابعة', predictNext:'التالي',
    sponsoredPick:'توقع مدفوع', adWatch:'شاهد إعلان 30 ثانية — +200 عملة',
    adWatchNow:'مشاهدة', adSkip:'تخطي',
    minutesShort:'د', live2:'مباشر',
    sponsoredCta:'المزيد', dismissAd:'إخفاء',
    missionPredict:'سجّل 3 توقعات اليوم',
    missionFollow:'تابع خبيراً جديداً',
    missionChat:'شارك في دردشة',
    points:'نقطة',
    divUp:'قسم جديد',
  },
};

/* DATA */
const TEAMS={
  PSG:{n:'PSG',c:'#004170',c2:'#ED1C24'},
  RMA:{n:'Real Madrid',c:'#FEBE10',c2:'#00529F'},
  BAR:{n:'Barcelona',c:'#A50044',c2:'#004D98'},
  MCI:{n:'Man City',c:'#6CABDD',c2:'#1C2C5B'},
  LIV:{n:'Liverpool',c:'#C8102E',c2:'#00B2A9'},
  BAY:{n:'Bayern',c:'#DC052D',c2:'#0066B2'},
  ARS:{n:'Arsenal',c:'#EF0107',c2:'#063672'},
  JUV:{n:'Juventus',c:'#000000',c2:'#FFFFFF'},
  ATL:{n:'Atletico',c:'#CB3524',c2:'#272E61'},
  MIL:{n:'AC Milan',c:'#FB090B',c2:'#000000'},
  WAC:{n:'Wydad AC',c:'#C8102E',c2:'#FFFFFF'},
  RCA:{n:'Raja CA',c:'#13A538',c2:'#FFFFFF'},
};

const IMG={
  st1:'https://images.unsplash.com/photo-1522778526097-ce0a22ceb253?w=900&q=70&auto=format',
  st2:'https://images.unsplash.com/photo-1577223625816-7546f13df25d?w=900&q=70&auto=format',
  st3:'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=900&q=70&auto=format',
  st4:'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=900&q=70&auto=format',
  st5:'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=900&q=70&auto=format',
  st6:'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=900&q=70&auto=format',
};

const MATCHES=[
  {id:'m1',h:'PSG',a:'RMA',score:[2,1],min:68,status:'live',watching:124800,locking:18400,league:'Champions League',img:IMG.st1,xG:[1.8,1.1],crowd:[58,22,20]},
  {id:'m2',h:'BAR',a:'MCI',score:[1,1],min:42,status:'live',watching:82040,locking:9200,league:'Champions League',img:IMG.st2,xG:[1.2,1.4],crowd:[42,30,28]},
  {id:'m3',h:'WAC',a:'RCA',score:[0,0],min:0,status:'soon',kickoff:'21:00',watching:0,locking:8120,league:'Botola Pro · DERBY',img:IMG.st3,xG:[0,0],crowd:[44,28,28],derby:true},
  {id:'m4',h:'ARS',a:'JUV',score:[3,2],min:90,status:'live',watching:152300,locking:21040,league:'Europa League',img:IMG.st5,xG:[2.4,1.7],crowd:[51,18,31]},
  {id:'m5',h:'LIV',a:'BAY',score:[0,0],min:0,status:'soon',kickoff:'22:30',watching:0,locking:880,league:'Champions League',img:IMG.st6,xG:[0,0],crowd:[35,32,33]},
];

const TIPSTERS=[
  {id:'t1',h:'@rachid_picks',n:'Rachid B.',div:'elite',wr:78,p:2547,w:1892,streak:12,pct:1,verified:true,tgVer:true,waVer:true,country:'🇲🇦',av:'https://i.pravatar.cc/150?u=rachid',roi:'+340%',trust:92,followers:18420},
  {id:'t2',h:'@elena_s',n:'Elena S.',div:'captain',wr:75,p:1820,w:1244,streak:9,pct:3,verified:true,tgVer:true,waVer:false,country:'🇪🇸',av:'https://i.pravatar.cc/150?u=elena',roi:'+182%',trust:78,followers:6240},
  {id:'t3',h:'@marco_v',n:'Marco V.',div:'ultra',wr:74,p:3104,w:2050,streak:6,pct:2,verified:false,tgVer:false,waVer:false,country:'🇮🇹',av:'https://i.pravatar.cc/150?u=marco',roi:'+220%',trust:54,followers:9810},
  {id:'t4',h:'@yasmine_k',n:'Yasmine K.',div:'legend',wr:81,p:4220,w:3018,streak:18,pct:1,verified:true,tgVer:true,waVer:true,country:'🇹🇳',av:'https://i.pravatar.cc/150?u=yasmine',roi:'+520%',trust:95,followers:28900},
  {id:'t5',h:'@kofi_g',n:'Kofi G.',div:'starter',wr:68,p:512,w:312,streak:4,pct:8,verified:false,tgVer:false,waVer:false,country:'🇬🇭',av:'https://i.pravatar.cc/150?u=kofi',roi:'+88%',trust:32,followers:412},
  {id:'t6',h:'@nadia_m',n:'Nadia M.',div:'icon',wr:84,p:8204,w:6024,streak:24,pct:1,verified:true,tgVer:true,waVer:true,country:'🇫🇷',av:'https://i.pravatar.cc/150?u=nadia',roi:'+780%',trust:98,followers:54200},
];

const COUNTRY_WAR=[
  {code:'MA',flag:'🇲🇦',name:'Maroc',pts:284910,delta:+12.4,you:true},
  {code:'DZ',flag:'🇩🇿',name:'Algérie',pts:251020,delta:+8.1},
  {code:'TN',flag:'🇹🇳',name:'Tunisie',pts:198440,delta:-2.3},
  {code:'EG',flag:'🇪🇬',name:'Égypte',pts:172300,delta:+5.6},
  {code:'FR',flag:'🇫🇷',name:'France',pts:158910,delta:+1.2},
];

const TX=[
  {id:1,t:'won',label:'Pick gagné · PSG vs Real',amount:850,date:'14:32',type:'prediction_win'},
  {id:2,t:'spent',label:'Pack Booster ×3',amount:-200,date:'11:08',type:'iap_purchase'},
  {id:3,t:'won',label:'Roue des rivaux',amount:120,date:'09:14',type:'wheel_win'},
  {id:4,t:'won',label:'Tir au but',amount:60,date:'hier',type:'penalty_win'},
  {id:5,t:'lost',label:'Pick perdu · Bayern',amount:-200,date:'hier',type:'pick_stake'},
  {id:6,t:'won',label:'Carte à gratter',amount:340,date:'hier',type:'scratch_win'},
  {id:7,t:'won',label:'Bonus inscription',amount:500,date:'12 mai',type:'signup_bonus'},
];

const LEADERS=[
  {pos:1,...TIPSTERS[5]},
  {pos:2,...TIPSTERS[3]},
  {pos:3,...TIPSTERS[0]},
  {pos:4,...TIPSTERS[2]},
  {pos:5,...TIPSTERS[1]},
  {pos:6,...TIPSTERS[4]},
];

const MISSIONS=[
  {id:'m1',k:'predict',progress:1,total:3,reward:150},
  {id:'m2',k:'follow',progress:0,total:1,reward:80},
  {id:'m3',k:'chat',progress:1,total:1,reward:50,done:true},
];

const FRIENDS_ACT=[
  {id:'f1',n:'Mehdi',av:'https://i.pravatar.cc/100?u=mehdi',a:'a verrouillé PSG · 250 coins',time:'2m'},
  {id:'f2',n:'Lina',av:'https://i.pravatar.cc/100?u=lina',a:'suit @yasmine_k en priorité',time:'12m'},
  {id:'f3',n:'Karim',av:'https://i.pravatar.cc/100?u=karim',a:'monte en Captain · +400 XP',time:'31m'},
];

/* CHAT ROOMS — country / league / match / national */
const CHAT_ROOMS=[
  /* National rivalries */
  {id:'cr1',kind:'national',name:'Maroc vs Algérie',sub:'Rivalité nationale · derby maghrébin',members:1247,unread:8,live:false,flag:'🇲🇦',flag2:'🇩🇿',
    lastUser:'AtlasLion93',lastDiv:'legend',lastMsg:'Je mets tout sur Maroc ce soir 🔥',hot:true},
  {id:'cr2',kind:'match',name:'Wydad vs Raja',sub:'Botola · Derby de Casablanca',matchId:'m3',members:892,unread:3,live:true,score:'0-0',
    lastUser:'CasaUltra',lastDiv:'ultra',lastMsg:'L\'ambiance va être folle',hot:true},
  {id:'cr3',kind:'match',name:'PSG vs Real Madrid',sub:'Champions League · live',matchId:'m1',members:18420,unread:124,live:true,score:'2-1',
    lastUser:'TipsterPro',lastDiv:'elite',lastMsg:'J\'avais lock PSG, ça paye 💰'},
  {id:'cr4',kind:'league',name:'Champions League',sub:'Tous les matchs',members:4200,unread:0,live:false,
    lastUser:'Marco_V',lastDiv:'ultra',lastMsg:'Quart de finale demain, vos prédictions ?',badge:'UCL'},
  {id:'cr5',kind:'country',name:'Botola Pro',sub:'Championnat marocain',members:2840,unread:12,live:false,flag:'🇲🇦',
    lastUser:'BoubaCasa',lastDiv:'captain',lastMsg:'FAR Rabat va surprendre cette saison'},
  {id:'cr6',kind:'country',name:'Ligue 1 Algérie',sub:'Championnat algérien',members:1920,unread:0,live:false,flag:'🇩🇿',
    lastUser:'MCAlgerYazid',lastDiv:'starter',lastMsg:'MCA reprend la tête !'},
  {id:'cr7',kind:'league',name:'La Liga',sub:'Tous les matchs',members:6720,unread:2,live:false,
    lastUser:'BarcaForever',lastDiv:'captain',lastMsg:'El Clásico approche…'},
  {id:'cr8',kind:'national',name:'Tunisie vs Égypte',sub:'CAN qualifs · prochain match',members:680,unread:0,live:false,flag:'🇹🇳',flag2:'🇪🇬',
    lastUser:'CarthageEagle',lastDiv:'starter',lastMsg:'Pharaons solides à domicile'},
];

const CHAT_MSGS=[
  {id:1,u:'AtlasLion93',div:'legend',av:'https://i.pravatar.cc/80?u=atlas',msg:'Match de folie ce soir, Maroc va tout déchirer 🇲🇦',self:false,time:'20:12'},
  {id:2,u:'@anouar',div:'captain',av:'https://i.pravatar.cc/80?u=me',msg:'Ma prédiction : 1-0 Maroc, très serré',self:true,time:'20:15'},
  {id:3,u:'KingPredik',div:'elite',av:'https://i.pravatar.cc/80?u=king',isPick:true,pick:{match:'Maroc vs Algérie',team:'Maroc · 1',odds:'×2.10',stake:300,status:'pending'},self:false,time:'20:17'},
  {id:4,u:'MaghrebAnalyst',div:'ultra',av:'https://i.pravatar.cc/80?u=mag',msg:'62% de prob pour + 2.5 buts selon mes stats',self:false,time:'20:19'},
  {id:5,u:'DzFootball',div:'starter',av:'https://i.pravatar.cc/80?u=dz',msg:'On va voir qui rigole à la fin 😎',self:false,time:'20:21'},
  {id:6,u:'@anouar',div:'captain',av:'https://i.pravatar.cc/80?u=me',msg:'On lock-in à 21:00 alors',self:true,time:'20:22'},
];

const NOTIFS=[
  {id:'n1',g:'today',type:'win',title:'Pick gagné',body:'PSG vs Real · +850',time:'12min',icon:'trophy',color:'#18C866'},
  {id:'n2',g:'today',type:'follow',title:'@yasmine_k te suit',body:'Division Legend',time:'1h',icon:'zap',color:'#D4AF37'},
  {id:'n3',g:'today',type:'streak',title:'Streak +1',body:'Tu es à 7 jours d\'affilée',time:'2h',icon:'flame',color:'#D7972F'},
  {id:'n4',g:'today',type:'match',title:'Wydad vs Raja',body:'Coup d\'envoi dans 30 min',time:'3h',icon:'radio',color:'#1FD5FF'},
  {id:'n5',g:'yesterday',type:'reward',title:'Roulette disponible',body:'Spin gratuit du jour',time:'hier',icon:'sparkle',color:'#A78BFA'},
  {id:'n6',g:'yesterday',type:'verify',title:'Telegram vérifié',body:'Trust score +12',time:'hier',icon:'badge-check',color:'#14E7B8'},
];

const SEARCH_SUGGEST=[
  'Combien de fois Wydad a battu Raja cette saison ?',
  'Qui est le tipster le plus rentable du Maroc ?',
  'Mon historique vs PSG',
  'Les 5 meilleurs picks de la semaine',
];

const COUNTRIES=[
  {code:'MA',flag:'🇲🇦',name:'Maroc'},
  {code:'DZ',flag:'🇩🇿',name:'Algérie'},
  {code:'TN',flag:'🇹🇳',name:'Tunisie'},
  {code:'EG',flag:'🇪🇬',name:'Égypte'},
  {code:'SA',flag:'🇸🇦',name:'Arabie Saoudite'},
  {code:'FR',flag:'🇫🇷',name:'France'},
  {code:'ES',flag:'🇪🇸',name:'Espagne'},
  {code:'IT',flag:'🇮🇹',name:'Italie'},
];

const CLUBS=[
  {code:'WAC',n:'Wydad AC',c:'#C8102E'},
  {code:'RCA',n:'Raja CA',c:'#13A538'},
  {code:'PSG',n:'PSG',c:'#004170'},
  {code:'RMA',n:'Real Madrid',c:'#FEBE10'},
  {code:'BAR',n:'Barcelona',c:'#A50044'},
  {code:'LIV',n:'Liverpool',c:'#C8102E'},
  {code:'ARS',n:'Arsenal',c:'#EF0107'},
  {code:'BAY',n:'Bayern',c:'#DC052D'},
];

window.C=C; window.GRAD=GRAD; window.T=T; window.SP=SP; window.R=R; window.DIV=DIV;
window.STR=STR; window.TEAMS=TEAMS; window.IMG=IMG;
window.MATCHES=MATCHES; window.TIPSTERS=TIPSTERS; window.COUNTRY_WAR=COUNTRY_WAR;
window.TX=TX; window.LEADERS=LEADERS; window.MISSIONS=MISSIONS; window.FRIENDS_ACT=FRIENDS_ACT;
window.SEARCH_SUGGEST=SEARCH_SUGGEST; window.COUNTRIES=COUNTRIES; window.CLUBS=CLUBS;
window.CHAT_ROOMS=CHAT_ROOMS; window.CHAT_MSGS=CHAT_MSGS; window.NOTIFS=NOTIFS;
