/* ─── RIVALA v10 — TOKENS + i18n + DATA ─────────────────────────── */
const {useState,useEffect,useRef,useMemo,useCallback,Fragment}=React;

/* PALETTE — teal + cyan gradient primary, gold legendary */
const C={
  bg:'#020A0D', bg2:'#050E12', bg3:'#08131A', bg4:'#0B1A22', bg5:'#10222C',
  border:'rgba(255,255,255,.10)', borderHi:'rgba(255,255,255,.16)',
  ink:'#F2F5F8', ink2:'#C8D1DA', ink3:'#8B95A1', ink4:'#5A6470', ink5:'#3A4048',
  teal:'#14E7B8', tealHi:'#22F5C7', tealDim:'#0FAE8A',
  cyan:'#1FD5FF', cyanHi:'#5BE0FF',
  gold:'#F5C518', goldHi:'#FFD84A',
  purple:'#A46EF0',
  acid:'#CFFF3D',
  hot:'#FF9E2C', hotHi:'#FFB347',
  red:'#FF4757',
  ok:'#14E7B8', loss:'#FF4757', warn:'#F5A524',
};
const GRAD={
  primary:'linear-gradient(135deg,#14E7B8 0%,#1FD5FF 100%)',
  primaryHi:'linear-gradient(135deg,#22F5C7 0%,#5BE0FF 100%)',
  gold:'linear-gradient(135deg,#FFD84A 0%,#F5C518 50%,#C99A0A 100%)',
  hot:'linear-gradient(135deg,#FFB347 0%,#FF6B00 100%)',
  bgHero:'radial-gradient(ellipse at 50% 0%,rgba(20,231,184,.18) 0%,transparent 60%),radial-gradient(ellipse at 100% 100%,rgba(31,213,255,.12) 0%,transparent 50%),#020A0D',
};
const T={
  hero:{fontFamily:"'Anton',sans-serif",fontWeight:400,letterSpacing:'-.01em',lineHeight:.9,textTransform:'uppercase'},
  bebas:{fontFamily:"'Bebas Neue',sans-serif",letterSpacing:'.03em',textTransform:'uppercase'},
  display:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,letterSpacing:'-.4px',lineHeight:1.05},
  h1:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:700,fontSize:24,letterSpacing:'-.2px',lineHeight:1.15},
  h2:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:600,fontSize:18,lineHeight:1.2},
  h3:{fontFamily:"'Space Grotesk',sans-serif",fontWeight:600,fontSize:15,lineHeight:1.25},
  body:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:13,lineHeight:1.45},
  bodyLg:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:15,lineHeight:1.45},
  bodySm:{fontFamily:"'Inter',sans-serif",fontWeight:400,fontSize:12,lineHeight:1.4},
  caption:{fontFamily:"'Inter',sans-serif",fontWeight:500,fontSize:11,lineHeight:1.3},
  mono:{fontFamily:"'JetBrains Mono',monospace",fontFeatureSettings:"'tnum'"},
  monoSm:{fontFamily:"'JetBrains Mono',monospace",fontWeight:600,fontSize:10,letterSpacing:'1.2px',fontVariantNumeric:'tabular-nums'},
  monoMd:{fontFamily:"'JetBrains Mono',monospace",fontWeight:600,fontSize:13,letterSpacing:'.4px',fontVariantNumeric:'tabular-nums'},
  monoLg:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:22,letterSpacing:'.2px',fontVariantNumeric:'tabular-nums'},
  monoHero:{fontFamily:"'JetBrains Mono',monospace",fontWeight:700,fontSize:48,letterSpacing:'-.6px',lineHeight:1,fontVariantNumeric:'tabular-nums'},
  arabic:{fontFamily:"'IBM Plex Sans Arabic','Inter',sans-serif"},
};
const SP={1:4,2:8,3:12,4:16,5:20,6:24,7:28,8:32,10:40,12:48,16:64};
const R={xs:8,sm:12,md:16,lg:20,xl:24,xxl:32,pill:999};

/* DIVISIONS — Rookie → Icon */
const DIV={
  rookie:{label:'Rookie',color:'#78848F',grad:'linear-gradient(135deg,#78848F,#4A5460)',rank:1},
  starter:{label:'Starter',color:'#3B82F6',grad:'linear-gradient(135deg,#5BA1FF,#2563EB)',rank:2},
  captain:{label:'Captain',color:'#10B981',grad:'linear-gradient(135deg,#34D399,#059669)',rank:3},
  ultra:{label:'Ultra',color:'#A46EF0',grad:'linear-gradient(135deg,#C896FF,#7C3AED)',rank:4},
  elite:{label:'Elite',color:'#F5C518',grad:'linear-gradient(135deg,#FFD84A,#C99A0A)',rank:5},
  legend:{label:'Legend',color:'#FF4757',grad:'linear-gradient(135deg,#FF6B7A,#BE123C)',rank:6},
  icon:{label:'Icon',color:'#E5E4E2',grad:'linear-gradient(135deg,#FFFFFF,#A8A8A8)',rank:7},
};

/* i18n */
const STR={
  fr:{home:'Accueil',live:'Live',tipsters:'Tipsters',chat:'Chat',profile:'Profil',games:'Jeux',
    matchDay:'Match Day',pickWin:'Pick gagné',allCaught:'Tu es à jour',
    lockIn:'Verrouiller le pick',predict:'Prédire',followBtn:'Suivre',following:'Abonné',unfollow:'Ne plus suivre',
    coins:'Coins',streak:'Série',picks:'Picks',wins:'Victoires',rank:'Rang',winRate:'Taux',roi:'ROI',
    confirmPick:'VERROUILLER MON PICK',potential:'Gain potentiel',stake:'Mise',odds:'Cote',
    boosters:'Boosters',global:'Global',friends:'Amis',country:'Pays',weekly:'Semaine',
    yourRank:'Ton rang',addCoins:'Recharger',today:"Aujourd'hui",yesterday:'Hier',earlier:'Plus tôt',
    spin:'Tourner',spinAgain:'Rejouer',shoot:'Tirer',scratch:'Gratter',freeDaily:'Gratuit ·  1× / jour',
    penaltyTitle:'Tir au but',rouletteTitle:'Roulette du jour',scratchTitle:'Carte à gratter',
    goal:'BUT',miss:'RATÉ',saved:'ARRÊT',
    skip:'Passer',getStarted:'Commencer',signApple:'Continuer avec Apple',signGoogle:'Continuer avec Google',signPhone:'Continuer avec téléphone',
    age18:"J'ai 18 ans ou plus",
    onb:[
      {t:'Vis la rivalité',s:'Chaque match, une bataille pour le prestige.'},
      {t:'Prédis et grimpe',s:'Lock-in tes picks, gagne des coins, monte les divisions.'},
      {t:'Joue et gagne',s:'Roulette, penalty, scratch — tente ta chance chaque jour.'},
      {t:"Rejoins l'arène",s:'Compte créé en 10 secondes. Coins virtuels uniquement.'},
    ],
    enterArena:"Rejoindre l'arène",searchPh:'Rechercher tipsters, matchs…',settings:'Paramètres',
    notifs:'Notifications',darkMode:'Mode sombre',language:'Langue',sound:'Son',vibration:'Vibration',
    matchStarts:'Le match commence',pickResult:'Résultat de pick',newFollower:'Nouveau follower',
    walletBalance:'Solde',transactions:'Transactions',recharge:'Recharger',
    leaderboard:'Classement',top3:'Podium',myDivision:'Ma division',progressTo:'Progression vers',
    chatWelcome:'Tape, célèbre, provoque.',sendPh:'Tape un message…',
    aiInsight:'AI Insight',confidence:'Confiance',
    minVal:'min',htShort:'MT',ftShort:'TF',
  },
  en:{home:'Home',live:'Live',tipsters:'Tipsters',chat:'Chat',profile:'Profile',games:'Games',
    matchDay:'Match Day',pickWin:'Pick won',allCaught:'All caught up',
    lockIn:'Lock in pick',predict:'Predict',followBtn:'Follow',following:'Following',unfollow:'Unfollow',
    coins:'Coins',streak:'Streak',picks:'Picks',wins:'Wins',rank:'Rank',winRate:'Win rate',roi:'ROI',
    confirmPick:'LOCK IN MY PICK',potential:'Potential win',stake:'Stake',odds:'Odds',
    boosters:'Boosters',global:'Global',friends:'Friends',country:'Country',weekly:'Weekly',
    yourRank:'Your rank',addCoins:'Top up',today:'Today',yesterday:'Yesterday',earlier:'Earlier',
    spin:'Spin',spinAgain:'Spin again',shoot:'Shoot',scratch:'Scratch',freeDaily:'Free · 1×/day',
    penaltyTitle:'Penalty kick',rouletteTitle:'Daily roulette',scratchTitle:'Scratch card',
    goal:'GOAL',miss:'MISS',saved:'SAVED',
    skip:'Skip',getStarted:'Get started',signApple:'Continue with Apple',signGoogle:'Continue with Google',signPhone:'Continue with phone',
    age18:'I am 18 or older',
    onb:[
      {t:'Live the rivalry',s:'Every match is a battle for prestige.'},
      {t:'Predict & climb',s:'Lock in picks, earn coins, climb divisions.'},
      {t:'Play & win',s:'Roulette, penalty, scratch — try your luck daily.'},
      {t:'Enter the arena',s:'Account in 10 seconds. Virtual coins only.'},
    ],
    enterArena:'Enter the Arena',searchPh:'Search tipsters, matches…',settings:'Settings',
    notifs:'Notifications',darkMode:'Dark mode',language:'Language',sound:'Sound',vibration:'Haptics',
    matchStarts:'Match starts',pickResult:'Pick result',newFollower:'New follower',
    walletBalance:'Balance',transactions:'Transactions',recharge:'Top up',
    leaderboard:'Leaderboard',top3:'Podium',myDivision:'My division',progressTo:'Progress to',
    chatWelcome:'Tap, celebrate, taunt.',sendPh:'Type a message…',
    aiInsight:'AI Insight',confidence:'Confidence',
    minVal:'min',htShort:'HT',ftShort:'FT',
  },
  ar:{home:'الرئيسية',live:'مباشر',tipsters:'الخبراء',chat:'الدردشة',profile:'الملف',games:'الألعاب',
    matchDay:'يوم المباراة',pickWin:'فوز',allCaught:'لا جديد',
    lockIn:'سجّل التوقع',predict:'توقّع',followBtn:'متابعة',following:'متابع',unfollow:'إلغاء',
    coins:'عملات',streak:'سلسلة',picks:'توقعات',wins:'انتصارات',rank:'الترتيب',winRate:'النسبة',roi:'العائد',
    confirmPick:'تأكيد التوقع',potential:'الربح المحتمل',stake:'الرهان',odds:'الاحتمال',
    boosters:'معززات',global:'عالمي',friends:'الأصدقاء',country:'البلد',weekly:'أسبوعي',
    yourRank:'ترتيبك',addCoins:'إضافة',today:'اليوم',yesterday:'أمس',earlier:'سابقاً',
    spin:'دوّر',spinAgain:'دوّر',shoot:'اسدد',scratch:'احكّ',freeDaily:'مجاناً · مرة',
    penaltyTitle:'ضربة جزاء',rouletteTitle:'الروليت',scratchTitle:'بطاقة',
    goal:'هدف',miss:'خطأ',saved:'تصدي',
    skip:'تخطي',getStarted:'ابدأ',signApple:'متابعة بآبل',signGoogle:'متابعة بجوجل',signPhone:'بالهاتف',
    age18:'عمري 18 أو أكثر',
    onb:[
      {t:'عش المنافسة',s:'كل مباراة معركة من أجل المجد.'},
      {t:'توقّع واصعد',s:'سجّل توقعاتك واصعد الأقسام.'},
      {t:'العب واربح',s:'روليت، ضربة جزاء، بطاقات يومياً.'},
      {t:'ادخل الحلبة',s:'حساب في 10 ثوان. عملات افتراضية فقط.'},
    ],
    enterArena:'ادخل الحلبة',searchPh:'بحث…',settings:'الإعدادات',
    notifs:'الإشعارات',darkMode:'وضع داكن',language:'اللغة',sound:'الصوت',vibration:'اهتزاز',
    matchStarts:'بدأت المباراة',pickResult:'نتيجة التوقع',newFollower:'متابع جديد',
    walletBalance:'الرصيد',transactions:'العمليات',recharge:'إضافة',
    leaderboard:'الترتيب',top3:'القمة',myDivision:'قسمي',progressTo:'تقدم نحو',
    chatWelcome:'تفاعل، احتفل، تحدّ.',sendPh:'اكتب رسالة…',
    aiInsight:'تحليل ذكي',confidence:'الثقة',
    minVal:'د',htShort:'ش1',ftShort:'نت',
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
  {id:'m1',h:'PSG',a:'RMA',score:[2,1],min:68,status:'live',watching:124800,locking:18400,league:'Champions League',img:IMG.st1,xG:[1.8,1.1]},
  {id:'m2',h:'BAR',a:'MCI',score:[1,1],min:42,status:'live',watching:82040,locking:9200,league:'Champions League',img:IMG.st2,xG:[1.2,1.4]},
  {id:'m3',h:'LIV',a:'BAY',score:[0,0],min:0,status:'soon',kickoff:'21:00',watching:0,locking:4120,league:'Champions League',img:IMG.st3,xG:[0,0]},
  {id:'m4',h:'ARS',a:'JUV',score:[3,2],min:90,status:'live',watching:152300,locking:21040,league:'Europa League',img:IMG.st5,xG:[2.4,1.7]},
  {id:'m5',h:'ATL',a:'MIL',score:[0,0],min:0,status:'soon',kickoff:'22:30',watching:0,locking:880,league:'Europa League',img:IMG.st6,xG:[0,0]},
];

const TIPSTERS=[
  {id:'t1',h:'@rachid_picks',n:'Rachid B.',div:'elite',wr:78,p:2547,w:1892,streak:12,pct:1,verified:true,country:'🇲🇦',av:'https://i.pravatar.cc/150?u=rachid',roi:'+340%'},
  {id:'t2',h:'@elena_s',n:'Elena S.',div:'captain',wr:75,p:1820,w:1244,streak:9,pct:3,verified:true,country:'🇪🇸',av:'https://i.pravatar.cc/150?u=elena',roi:'+182%'},
  {id:'t3',h:'@marco_v',n:'Marco V.',div:'ultra',wr:74,p:3104,w:2050,streak:6,pct:2,verified:false,country:'🇮🇹',av:'https://i.pravatar.cc/150?u=marco',roi:'+220%'},
  {id:'t4',h:'@yasmine_k',n:'Yasmine K.',div:'legend',wr:81,p:4220,w:3018,streak:18,pct:1,verified:true,country:'🇹🇳',av:'https://i.pravatar.cc/150?u=yasmine',roi:'+520%'},
  {id:'t5',h:'@kofi_g',n:'Kofi G.',div:'starter',wr:68,p:512,w:312,streak:4,pct:8,verified:false,country:'🇬🇭',av:'https://i.pravatar.cc/150?u=kofi',roi:'+88%'},
  {id:'t6',h:'@nadia_m',n:'Nadia M.',div:'icon',wr:84,p:8204,w:6024,streak:24,pct:1,verified:true,country:'🇫🇷',av:'https://i.pravatar.cc/150?u=nadia',roi:'+780%'},
];

const CHAT_MSGS=[
  {id:1,u:'Mehdi_Captain',div:'captain',av:'https://i.pravatar.cc/80?u=mehdi',msg:'Quel but ! Mbappé encore ! 🔥',min:'68\''},
  {id:2,u:'Real_Forever',div:'ultra',av:'https://i.pravatar.cc/80?u=real',msg:'Vinicius va répondre, calmez-vous',min:'68\''},
  {id:3,u:'TipsterPro',div:'elite',av:'https://i.pravatar.cc/80?u=tip',msg:'J\'avais lock-in PSG, ça paye 🤑',min:'69\''},
  {id:4,u:'Anouar_F',div:'starter',av:'https://i.pravatar.cc/80?u=anouar',msg:'BCM corner pour Real',min:'69\''},
  {id:5,u:'Lina_RMA',div:'captain',av:'https://i.pravatar.cc/80?u=lina',msg:'Hala Madrid forever ⚪',min:'70\''},
  {id:6,u:'Pari_Sg',div:'legend',av:'https://i.pravatar.cc/80?u=pari',msg:'+1500 coins en poche tonight 💰',min:'70\''},
];

const NOTIFS=[
  {id:'n1',g:'today',type:'win',title:'Pick gagné !',body:'PSG vs Real — +850 coins',time:'12 min',icon:'🏆',color:C.ok},
  {id:'n2',g:'today',type:'follow',title:'@yasmine_k te suit',body:'Division Legend',time:'1h',icon:'⚡',color:C.gold},
  {id:'n3',g:'today',type:'streak',title:'Streak +1 jour !',body:'Tu es à 7 jours d\'affilée',time:'2h',icon:'🔥',color:C.hot},
  {id:'n4',g:'today',type:'match',title:'Liverpool vs Bayern',body:'Coup d\'envoi dans 30 min',time:'3h',icon:'⚽',color:C.cyan},
  {id:'n5',g:'yesterday',type:'reward',title:'Daily reward dispo',body:'Récupère ta roulette du jour',time:'hier',icon:'🎁',color:C.purple},
  {id:'n6',g:'yesterday',type:'loss',title:'Pick perdu',body:'Bayern vs Inter — -200 coins',time:'hier',icon:'💔',color:C.loss},
];

const TX=[
  {id:1,t:'won',label:'Pick gagné · PSG vs Real',amount:850,date:'14:32',icon:'🏆'},
  {id:2,t:'spent',label:'Pack Booster ×3',amount:-200,date:'11:08',icon:'🚀'},
  {id:3,t:'won',label:'Roulette daily',amount:120,date:'09:14',icon:'🎰'},
  {id:4,t:'won',label:'Penalty score',amount:60,date:'hier',icon:'⚽'},
  {id:5,t:'lost',label:'Pick perdu · Bayern',amount:-200,date:'hier',icon:'💔'},
  {id:6,t:'won',label:'Scratch card win',amount:340,date:'hier',icon:'🎟️'},
];

const LEADERS=[
  {pos:1,...TIPSTERS[5]},
  {pos:2,...TIPSTERS[3]},
  {pos:3,...TIPSTERS[0]},
  {pos:4,...TIPSTERS[2]},
  {pos:5,...TIPSTERS[1]},
  {pos:6,...TIPSTERS[4]},
];

window.C=C;window.T=T;window.GRAD=GRAD;window.SP=SP;window.R=R;window.DIV=DIV;
window.STR=STR;window.TEAMS=TEAMS;window.IMG=IMG;
window.MATCHES=MATCHES;window.TIPSTERS=TIPSTERS;window.CHAT_MSGS=CHAT_MSGS;
window.NOTIFS=NOTIFS;window.TX=TX;window.LEADERS=LEADERS;
