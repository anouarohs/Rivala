/* ─── v4 AURORA — TOKENS + DATA ──────────────────────────────────── */
const { useState, useEffect, useRef, useMemo, useCallback } = React;

const T = {
  bg:'#050E12', bgElev:'#08131A', s2:'#0B1A22', s3:'#10222C', s4:'#172E3A',
  border:'rgba(255,255,255,0.08)', borderHi:'rgba(255,255,255,0.14)',
  fg:'#F2F5F8', fg2:'#C8D1DA', muted:'#8B95A1', dim:'#5A6470',
  primary:'#14E7B8', primaryHi:'#22F5C7', accent:'#1FD5FF',
  purple:'#A46EF0', gold:'#D4AF37', crimson:'#BE123C',
  profit:'#18C866', loss:'#D93636', warn:'#F5A524', info:'#3B82F6',
  div:{rookie:'#78848F',starter:'#3B82F6',captain:'#10B981',ultra:'#7C3AED',elite:'#D4AF37',legend:'#BE123C',icon:'#E5E4E2'},
};

const TY = {
  display:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:32,lineHeight:1.05,letterSpacing:'-.6px'},
  h1:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:24,lineHeight:1.15,letterSpacing:'-.3px'},
  h2:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:600,fontSize:18,lineHeight:1.25},
  bodyLg:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:15,lineHeight:1.45},
  body:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:13,lineHeight:1.4},
  caption:{fontFamily:"'Inter',sans-serif",fontWeight:500,fontSize:11,lineHeight:1.35},
  monoHero:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:48,lineHeight:1,letterSpacing:'-1px',fontVariantNumeric:'tabular-nums'},
  monoLg:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:24,lineHeight:1,letterSpacing:'.5px',fontVariantNumeric:'tabular-nums'},
  monoMd:{fontFamily:"'JetBrains Mono',monospace",fontWeight:600,fontSize:14,lineHeight:1,letterSpacing:'.5px',fontVariantNumeric:'tabular-nums'},
  monoSm:{fontFamily:"'JetBrains Mono',monospace",fontWeight:600,fontSize:10,lineHeight:1,letterSpacing:'1.2px',fontVariantNumeric:'tabular-nums'},
};

const SP={1:4,2:8,3:12,4:16,5:20,6:24,8:32,10:40,12:48};
const R={xs:8,sm:12,md:16,lg:20,xl:24,pill:999};
const M={ease:'cubic-bezier(0.22,1,0.36,1)',spring:'cubic-bezier(0.34,1.56,0.64,1)',fast:150,base:250,slow:400,hero:600};

/* ─── i18n strings ─── */
const STRINGS = {
  fr:{home:'Accueil',live:'Live',tipsters:'Tipsters',chat:'Chat',profile:'Profil',
    activePicks:'Mes picks actifs',topTipsters:'Top tipsters',upcoming:'À venir',
    lockIn:'Faire ma prédiction',followBtn:'Suivre',following:'Abonné',
    coins:'Coins',streak:'Série',picks:'Picks',wins:'Victoires',rank:'Rang',
    confirmPick:'Confirmer mon pick',potential:'Gain potentiel',stake:'Mise',
    boosters:'Boosters',global:'Global',friends:'Amis',country:'Mon pays',
    yourRank:'Ton rang',addCoins:'Ajouter des coins',allCaught:'Tu es à jour',
    browseMatches:'Voir les matchs',today:'Aujourd\'hui',yesterday:'Hier',
    skip:'Passer',getStarted:'Commencer',signApple:'Continuer avec Apple',
    signGoogle:'Continuer avec Google',signPhone:'Continuer avec téléphone',
    age18:'J\'ai 18 ans ou plus',
    onb1Title:'Vis la rivalité',onb1Sub:'Chaque match, une bataille pour le prestige.',
    onb2Title:'Prédis et grimpe',onb2Sub:'Lock in tes picks, gagne des coins, monte les divisions.',
    onb3Title:'Chatte avec tes rivaux',onb3Sub:'Salons live par match. Provoque, célèbre, domine.',
    onb4Title:'Rejoins l\'arène',onb4Sub:'Crée ton compte en 10 secondes. Coins virtuels uniquement.',
  },
  en:{home:'Home',live:'Live',tipsters:'Tipsters',chat:'Chat',profile:'Profile',
    activePicks:'My active picks',topTipsters:'Top tipsters',upcoming:'Upcoming',
    lockIn:'Lock in my pick',followBtn:'Follow',following:'Following',
    coins:'Coins',streak:'Streak',picks:'Picks',wins:'Wins',rank:'Rank',
    confirmPick:'Lock in my pick',potential:'Potential gain',stake:'Stake',
    boosters:'Boosters',global:'Global',friends:'Friends',country:'My country',
    yourRank:'Your rank',addCoins:'Add coins',allCaught:'All caught up',
    browseMatches:'Browse matches',today:'Today',yesterday:'Yesterday',
    skip:'Skip',getStarted:'Get started',signApple:'Continue with Apple',
    signGoogle:'Continue with Google',signPhone:'Continue with phone',
    age18:'I am 18 or older',
    onb1Title:'Live the rivalry',onb1Sub:'Every match is a battle for prestige.',
    onb2Title:'Predict & climb',onb2Sub:'Lock in picks, earn coins, climb divisions.',
    onb3Title:'Chat with rivals',onb3Sub:'Live rooms per match. Taunt, celebrate, dominate.',
    onb4Title:'Enter the Arena',onb4Sub:'Create your account in 10 seconds. Virtual coins only.',
  },
  ar:{home:'الرئيسية',live:'مباشر',tipsters:'الخبراء',chat:'الدردشة',profile:'الملف',
    activePicks:'توقعاتي النشطة',topTipsters:'أفضل الخبراء',upcoming:'القادمة',
    lockIn:'سجل توقعي',followBtn:'متابعة',following:'متابع',
    coins:'عملات',streak:'سلسلة',picks:'توقعات',wins:'انتصارات',rank:'الترتيب',
    confirmPick:'تأكيد التوقع',potential:'الربح المحتمل',stake:'الرهان',
    boosters:'معززات',global:'عالمي',friends:'الأصدقاء',country:'بلدي',
    yourRank:'ترتيبك',addCoins:'إضافة عملات',allCaught:'لا جديد',
    browseMatches:'تصفح المباريات',today:'اليوم',yesterday:'أمس',
    skip:'تخطي',getStarted:'ابدأ',signApple:'تابع مع آبل',
    signGoogle:'تابع مع جوجل',signPhone:'تابع بالهاتف',
    age18:'عمري 18 سنة أو أكثر',
    onb1Title:'عش المنافسة',onb1Sub:'كل مباراة معركة من أجل المجد.',
    onb2Title:'توقع واصعد',onb2Sub:'سجل توقعاتك، اكسب العملات، اصعد الأقسام.',
    onb3Title:'تحدث مع منافسيك',onb3Sub:'غرف مباشرة لكل مباراة.',
    onb4Title:'ادخل الحلبة',onb4Sub:'أنشئ حسابك في 10 ثوان. عملات افتراضية فقط.',
  },
};

/* ─── DATA ─── */
const MATCHES = [
  {id:'m1',home:'FC ATLAS',away:'DYNAMO XI',homeColor:'#BE123C',awayColor:'#1FD5FF',score:[2,1],minute:68,status:'live',watching:12480,locking:1840,league:'Champions Cup',xG:[1.8,1.1],possession:[58,42]},
  {id:'m2',home:'IBERIA',away:'NORDIC FC',homeColor:'#D4AF37',awayColor:'#10B981',score:[1,1],minute:42,status:'live',watching:8204,locking:920,league:'Premier League'},
  {id:'m3',home:'AL BAHR',away:'CITRUS SC',homeColor:'#A46EF0',awayColor:'#F5A524',score:[0,0],minute:0,status:'upcoming',kickoff:'21:00',watching:0,locking:412,league:'Liga Sur'},
  {id:'m4',home:'BLACKSEA',away:'ALPINE',homeColor:'#3B82F6',awayColor:'#BE123C',score:[3,2],minute:90,status:'live',watching:15230,locking:2104,league:'Continental'},
  {id:'m5',home:'OASIS FC',away:'TIDE UTD',homeColor:'#10B981',awayColor:'#D93636',score:[0,0],minute:0,status:'upcoming',kickoff:'22:30',watching:0,locking:88,league:'League One'},
];

const TIPSTERS = [
  {id:'t1',handle:'@rachid_picks',name:'Rachid B.',division:'elite',winRate:78,picks:2547,wins:1892,streak:12,topPct:1,verified:true,country:'MA',avatar:'https://i.pravatar.cc/150?u=rachid'},
  {id:'t2',handle:'@elena_s',name:'Elena S.',division:'captain',winRate:75,picks:1820,wins:1244,streak:9,topPct:3,verified:true,country:'ES',avatar:'https://i.pravatar.cc/150?u=elena'},
  {id:'t3',handle:'@marco_v',name:'Marco V.',division:'ultra',winRate:74,picks:3104,wins:2050,streak:6,topPct:2,verified:false,country:'IT',avatar:'https://i.pravatar.cc/150?u=marco'},
  {id:'t4',handle:'@yasmine_k',name:'Yasmine K.',division:'legend',winRate:81,picks:4220,wins:3018,streak:18,topPct:1,verified:true,country:'TN',avatar:'https://i.pravatar.cc/150?u=yasmine'},
  {id:'t5',handle:'@kofi_g',name:'Kofi G.',division:'starter',winRate:68,picks:512,wins:312,streak:4,topPct:8,verified:false,country:'GH',avatar:'https://i.pravatar.cc/150?u=kofi'},
  {id:'t6',handle:'@nadia_m',name:'Nadia M.',division:'icon',winRate:84,picks:8204,wins:6024,streak:24,topPct:1,verified:true,country:'FR',avatar:'https://i.pravatar.cc/150?u=nadia'},
];

const FRIENDS = [
  {id:'f1',name:'Sara',avatar:'https://i.pravatar.cc/100?u=sara',action:'locking…',color:T.primary},
  {id:'f2',name:'Mike',avatar:'https://i.pravatar.cc/100?u=mike',action:'won +320',color:T.profit},
  {id:'f3',name:'Chloe',avatar:'https://i.pravatar.cc/100?u=chloe',action:'live',color:T.loss},
  {id:'f4',name:'Omar',avatar:'https://i.pravatar.cc/100?u=omar',action:'locking…',color:T.primary},
  {id:'f5',name:'Lina',avatar:'https://i.pravatar.cc/100?u=lina',action:'streak +1',color:T.warn},
];

const CHAT_MESSAGES = [
  {id:1,user:'Neymar_Jr_Elite',role:'elite',avatar:'https://i.pravatar.cc/80?u=ney',text:'Quel but ! Ramos de la tête !',time:'68\''},
  {id:2,user:'Marseille_Cap',role:'captain',avatar:'https://i.pravatar.cc/80?u=mars',text:'Incroyable. Faut une réponse !',time:'68\''},
  {id:3,user:'MessiFan10',role:'ultra',avatar:'https://i.pravatar.cc/80?u=msi',text:'',time:'69\'',embed:{pick:'PSG TO WIN',stake:500,potential:850}},
  {id:4,user:'Mbappe_Speed',role:'starter',avatar:'https://i.pravatar.cc/80?u=mba',text:'Quelqu\'un sur le nul ? Cote intéressante.',time:'70\''},
  {id:5,user:'Griezmann_Fan',role:'elite',avatar:'https://i.pravatar.cc/80?u=gri',text:'',time:'71\'',embed:{pick:'OVER 3.5 GOALS',stake:250,potential:425}},
  {id:6,user:'Ultra_DZ',role:'rookie',avatar:'https://i.pravatar.cc/80?u=alg',text:'Allez le PSG !',time:'72\''},
];

const NOTIFS = [
  {id:'n1',group:'today',type:'win',title:'Pick gagné !',body:'PSG vs OM — +850 coins',time:'12 min',color:T.profit,icon:'🏆'},
  {id:'n2',group:'today',type:'follow',title:'@yasmine_k te suit',body:'Légende division Légende',time:'1 h',color:T.gold,icon:'⚡'},
  {id:'n3',group:'today',type:'live',title:'Match live',body:'Atlas vs Dynamo XI commence',time:'2 h',color:T.loss,icon:'●'},
  {id:'n4',group:'yesterday',type:'streak',title:'Série +1',body:'7 jours d\'affilée. +50 coins',time:'hier',color:T.warn,icon:'🔥'},
  {id:'n5',group:'yesterday',type:'division',title:'Promotion !',body:'Tu passes Captain → Ultra',time:'hier',color:T.purple,icon:'★'},
  {id:'n6',group:'week',type:'tip',title:'Pick partagé',body:'@rachid_picks a partagé un pick',time:'3 j',color:T.accent,icon:'◆'},
];

const TRANSACTIONS = [
  {id:'tx1',type:'won',label:'Pick gagné · PSG vs OM',amount:850,balance:12340,date:'Aujourd\'hui · 14:32',color:T.profit},
  {id:'tx2',type:'spent',label:'Pack Booster x3',amount:-200,balance:11490,date:'Aujourd\'hui · 11:08',color:T.loss},
  {id:'tx3',type:'earned',label:'Streak bonus · 7j',amount:50,balance:11690,date:'Hier · 09:00',color:T.profit},
  {id:'tx4',type:'lost',label:'Pick perdu · BAR vs RMA',amount:-300,balance:11640,date:'Hier · 22:45',color:T.loss},
  {id:'tx5',type:'won',label:'Pick gagné · Liverpool',amount:1200,balance:11940,date:'Hier · 19:15',color:T.profit},
  {id:'tx6',type:'earned',label:'Daily check-in',amount:25,balance:10740,date:'Avant-hier',color:T.profit},
];

const SCREENS = [
  {id:'splash',label:'Splash'},{id:'onboarding',label:'Onboarding'},
  {id:'home',label:'Home'},{id:'match',label:'Live Match'},
  {id:'predict',label:'Prediction Sheet'},{id:'tipsters',label:'Tipsters'},
  {id:'tipster',label:'Tipster Profile'},{id:'chat',label:'Chat Room'},
  {id:'leaderboard',label:'Leaderboard'},{id:'profile',label:'Profile'},
  {id:'wallet',label:'Wallet'},{id:'notifs',label:'Notifications'},
];

window.T=T; window.TY=TY; window.SP=SP; window.R=R; window.M=M;
window.STRINGS=STRINGS; window.MATCHES=MATCHES; window.TIPSTERS=TIPSTERS;
window.FRIENDS=FRIENDS; window.CHAT_MESSAGES=CHAT_MESSAGES; window.NOTIFS=NOTIFS;
window.TRANSACTIONS=TRANSACTIONS; window.SCREENS=SCREENS;
