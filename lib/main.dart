 import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const AstroDashApp());
}

const Map<String, Map<String, String>> appStrings = {
  'en': {'title': 'ASTRO DASH', 'solo': 'PLAY SOLO', 'multi': '4-PLAYER ROOM', 'garage': 'TOY GARAGE', 'board': 'LEADERBOARD', 'score': 'Score', 'stars': 'Stars', 'best': 'Best', 'over': 'MISSION OVER!', 'retry': 'PLAY AGAIN', 'home': 'HOME', 'create': 'CREATE ROOM', 'join': 'JOIN ROOM', 'code': 'Room Code', 'unlock': 'UNLOCK', 'equipped': 'EQUIPPED', 'select': 'SELECT'},
  'hi': {'title': 'एस्ट्रो डैश', 'solo': 'सोलो खेलें', 'multi': '4-खिलाड़ी रूम', 'garage': 'टॉय गैराज', 'board': 'लीडरबोर्ड', 'score': 'स्कोर', 'stars': 'स्टार्स', 'best': 'सर्वश्रेष्ठ', 'over': 'मिशन समाप्त!', 'retry': 'फिर से खेलें', 'home': 'होम', 'create': 'रूम बनाएं', 'join': 'रूम जुड़ें', 'code': 'रूम कोड', 'unlock': 'अनलॉक', 'equipped': 'चुना हुआ', 'select': 'चुनें'},
  'bn': {'title': 'অ্যাস্ট্রো ড্যাশ', 'solo': 'সোলো খেলুন', 'multi': '৪-প্লেয়ার রুম', 'garage': 'টয় গ্যারেজ', 'board': 'লিডারবোর্ড', 'score': 'স্কোর', 'stars': 'স্টার', 'best': 'সেরা', 'over': 'মিশন শেষ!', 'retry': 'আবার খেলুন', 'home': 'হোম', 'create': 'রুম তৈরি করুন', 'join': 'রুমে যোগ দিন', 'code': 'রুম কোড', 'unlock': 'আনলক', 'equipped': 'নির্বাচিত', 'select': 'বাছুন'},
  'es': {'title': 'ASTRO DASH', 'solo': 'JUGAR SOLO', 'multi': 'SALA 4 JUGADORES', 'garage': 'GARAJE TOY', 'board': 'CLASIFICACIÓN', 'score': 'Puntos', 'stars': 'Estrellas', 'best': 'Mejor', 'over': '¡FIN DE MISIÓN!', 'retry': 'REINTENTAR', 'home': 'INICIO', 'create': 'CREAR SALA', 'join': 'UNIRSE', 'code': 'Código', 'unlock': 'DESBLOQUEAR', 'equipped': 'EQUIPADO', 'select': 'ELEGIR'},
  'fr': {'title': 'ASTRO DASH', 'solo': 'MODE SOLO', 'multi': 'SALON 4 JOUEURS', 'garage': 'GARAGE JOUETS', 'board': 'CLASSEMENT', 'score': 'Score', 'stars': 'Étoiles', 'best': 'Record', 'over': 'MISSION TERMINÉE!', 'retry': 'REJOUER', 'home': 'ACCUEIL', 'create': 'CRÉER SALON', 'join': 'REJOINDRE', 'code': 'Code', 'unlock': 'DÉBLOQUEAR', 'equipped': 'ÉQUIPÉ', 'select': 'CHOISIR'},
  'de': {'title': 'ASTRO DASH', 'solo': 'SOLO-LAUF', 'multi': '4-SPIELER-RAUM', 'garage': 'SPIELZEUG-GARAGE', 'board': 'BESTENLISTE', 'score': 'Punkte', 'stars': 'Sterne', 'best': 'Rekord', 'over': 'MISSION VORBEI!', 'retry': 'NOCHMAL', 'home': 'START', 'create': 'RAUM ERSTELLEN', 'join': 'BEITRETEN', 'code': 'Raumcode', 'unlock': 'FREISCHALTEN', 'equipped': 'AUSGEWÄHLT', 'select': 'WÄHLEN'},
  'ja': {'title': 'アストロダッシュ', 'solo': 'ソロプレイ', 'multi': '4人対戦ルーム', 'garage': 'トイガレージ', 'board': 'ランキング', 'score': 'スコア', 'stars': 'スター', 'best': 'ベスト', 'over': 'ミッション終了！', 'retry': 'もう一度', 'home': 'ホーム', 'create': 'ルーム作成', 'join': '参加する', 'code': 'ルームコード', 'unlock': '解放する', 'equipped': '装備中', 'select': '選択'},
  'ko': {'title': '아스트로 대시', 'solo': '솔로 플레이', 'multi': '4인 멀티룸', 'garage': '토이 차고', 'board': '리더보드', 'score': '점수', 'stars': '스타', 'best': '최고', 'over': '미션 종료!', 'retry': '다시 하기', 'home': '홈', 'create': '방 만들기', 'join': '참여하기', 'code': '방 코드', 'unlock': '잠금 해제', 'equipped': '장착됨', 'select': '선택'},
  'ar': {'title': 'أسترو داش', 'solo': 'لعب فردي', 'multi': 'غرفة 4 لاعبين', 'garage': 'مرآب الألعاب', 'board': 'لوحة الصدارة', 'score': 'النتيجة', 'stars': 'النجوم', 'best': 'الأفضل', 'over': 'انتهت المهمة!', 'retry': 'العب مجدداً', 'home': 'الرئيسية', 'create': 'إنشاء غرفة', 'join': 'انضمام', 'code': 'رمز الغرفة', 'unlock': 'فتح', 'equipped': 'مجهز', 'select': 'اختر'},
  'pt': {'title': 'ASTRO DASH', 'solo': 'MODO SOLO', 'multi': 'SALA 4 JUGADORES', 'garage': 'GARAGEM TOY', 'board': 'RANKING', 'score': 'Pontos', 'stars': 'Estrelas', 'best': 'Recorde', 'over': 'FIM DA MISSÃO!', 'retry': 'JOGAR DE NOVO', 'home': 'INÍCIO', 'create': 'CRIAR SALA', 'join': 'ENTRAR', 'code': 'Código', 'unlock': 'DESBLOQUEAR', 'equipped': 'EQUIPADO', 'select': 'ESCOLHER'},
};

const Map<String, String> langNames = {
  'en': 'English', 'hi': 'हिन्दी', 'bn': 'বাংলা', 'es': 'Español', 'fr': 'Français',
  'de': 'Deutsch', 'ja': '日本語', 'ko': '한국어', 'ar': 'العربية', 'pt': 'Português',
};

class ShipSkin {
  final String id;
  final String name;
  final int cost;
  final List<Color> colors;
  final IconData icon;
  const ShipSkin(this.id, this.name, this.cost, this.colors, this.icon);
}

const List<ShipSkin> shipSkins = [
  ShipSkin('rocket', 'Astro Rocket', 0, [Color(0xFF00F5D4), Color(0xFF00BBF9)], Icons.rocket_launch_rounded),
  ShipSkin('ufo', 'Candy UFO', 50, [Color(0xFFFF007F), Color(0xFF9B5DE5)], Icons.airplanemode_active_rounded),
  ShipSkin('dragon', 'Solar Phoenix', 150, [Color(0xFFFFBE0B), Color(0xFFFB5607)], Icons.local_fire_department_rounded),
  ShipSkin('royal', 'Galaxy Crown', 300, [Color(0xFFFFD166), Color(0xFFEF476F)], Icons.auto_awesome_rounded),
];

class AstroDashApp extends StatelessWidget {
  const AstroDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Astro Dash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0726),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String lang = 'en';
  int bestScore = 0;
  int totalStars = 0;
  String selectedShip = 'rocket';
  String playerName = 'AstroCadet';
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _loadPrefs();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lang = prefs.getString('lang') ?? 'en';
      bestScore = prefs.getInt('bestScore') ?? 0;
      totalStars = prefs.getInt('totalStars') ?? 0;
      selectedShip = prefs.getString('selectedShip') ?? 'rocket';
      playerName = prefs.getString('playerName') ?? 'Cadet_${Random().nextInt(900) + 100}';
    });
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
    } catch (_) {}
  }

  String t(String key) => appStrings[lang]?[key] ?? appStrings['en']![key]!;

  @override
  Widget build(BuildContext context) {
    final currentSkin = shipSkins.firstWhere((s) => s.id == selectedShip, orElse: () => shipSkins.first);
    return Scaffold(
      body: Stack(
        children: [
          const StarfieldBackdrop(speedFactor: 0.3),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _pillBadge(Icons.emoji_events_rounded, '$bestScore', const Color(0xFFFFBE0B)),
                          const SizedBox(width: 8),
                          _pillBadge(Icons.star_rounded, '$totalStars', const Color(0xFFFF007F)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: DropdownButton<String>(
                          value: lang,
                          dropdownColor: const Color(0xFF1F1654),
                          underline: const SizedBox(),
                          items: langNames.entries
                              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold))))
                              .toList(),
                          onChanged: (val) async {
                            if (val != null) {
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setString('lang', val);
                              setState(() => lang = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.94, end: 1.06).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut)),
                    child: SizedBox(
                      width: 150,
                      height: 150,
                      child: CustomPaint(
                        painter: ToyRocketPainter(colors: currentSkin.colors, hasShield: true, flameTick: 1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFFFBE0B), Color(0xFFFF007F), Color(0xFF00F5D4)],
                    ).createShader(bounds),
                    child: Text(
                      t('title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.white),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(20)),
                    child: Text('🚀 $playerName • ${currentSkin.name}', style: const TextStyle(color: Color(0xFF00F5D4), fontWeight: FontWeight.bold)),
                  ),
                  const Spacer(),
                  _glossy3DButton(t('solo'), Icons.play_arrow_rounded, const [Color(0xFF00F5D4), Color(0xFF00BBF9)], () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(lang: lang, playerName: playerName, skin: currentSkin)));
                    _loadPrefs();
                  }),
                  const SizedBox(height: 14),
                  _glossy3DButton(t('multi'), Icons.groups_rounded, const [Color(0xFFFF9F1C), Color(0xFFFF007F)], () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MultiplayerLobby(lang: lang, playerName: playerName, skin: currentSkin)));
                  }),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _glossy3DButton(t('garage'), Icons.rocket_rounded, const [Color(0xFF9B5DE5), Color(0xFF6A4C93)], () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => GarageScreen(lang: lang)));
                          _loadPrefs();
                        }),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _glossy3DButton(t('board'), Icons.leaderboard_rounded, const [Color(0xFFEF476F), Color(0xFFD90429)], () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen(lang: lang)));
                        }),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _glossy3DButton(String label, IconData icon, List<Color> gradient, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white38, width: 2),
          boxShadow: [
            BoxShadow(color: gradient.last.withOpacity(0.55), offset: const Offset(0, 7), blurRadius: 14),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final String lang;
  final String playerName;
  final ShipSkin skin;
  final String? roomCode;
  const GameScreen({super.key, required this.lang, required this.playerName, required this.skin, this.roomCode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int playerLane = 1;
  int score = 0;
  int starsEarned = 0;
  int combo = 1;
  bool hasShield = false;
  int magnetTicks = 0;
  bool isGameOver = false;
  int tick = 0;
  Timer? gameTimer;

  final List> items = [];
  final List> particles = [];
  final Random rng = Random();

  String t(String key) => appStrings[widget.lang]?[key] ?? appStrings['en']![key]!;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _spawnExplosion(double x, double y, Color color) {
    for (int i = 0; i < 14; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final speed = 3 + rng.nextDouble() * 7;
      particles.add({
        'x': x,
        'y': y,
        'vx': cos(angle) * speed,
        'vy': sin(angle) * speed,
        'color': color,
        'life': 16,
      });
    }
  }

  void _startGame() {
    playerLane = 1;
    score = 0;
    starsEarned = 0;
    combo = 1;
    hasShield = true;
    magnetTicks = 0;
    isGameOver = false;
    tick = 0;
    items.clear();
    particles.clear();
    gameTimer?.cancel();

    gameTimer = Timer.periodic(const Duration(milliseconds: 35), (timer) {
      if (!mounted) return;
      final w = MediaQuery.of(context).size.width;
      final h = MediaQuery.of(context).size.height;
      double laneCenterX(int lane) => (w / 3) * lane + (w / 6);

      setState(() {
        tick++;
        score += combo;
        if (magnetTicks > 0) magnetTicks--;

        if (tick % 16 == 0) {
          final roll = rng.nextInt(100);
          String type = 'planet';
          if (roll < 32) {
            type = 'star';
          } else if (roll < 38) {
            type = 'shield';
          } else if (roll < 44) {
            type = 'magnet';
          }
          items.add({
            'lane': rng.nextInt(3),
            'y': -0.08,
            'type': type,
            'planetStyle': rng.nextInt(3),
          });
        }

        for (var it in items) {
          it['y'] += 0.024 + (score / 45000);
          if (magnetTicks > 0 && it['type'] == 'star' && it['y'] > 0.35) {
            it['lane'] = playerLane;
          }
        }

        for (var p in particles) {
          p['x'] += p['vx'];
          p['y'] += p['vy'];
          p['life'] -= 1;
        }
        particles.removeWhere((p) => p['life'] <= 0);

        items.removeWhere((it) {
          if (it['y'] > 0.76 && it['y'] < 0.89 && it['lane'] == playerLane) {
            final px = laneCenterX(playerLane);
            final py = h * 0.82;
            final type = it['type'];
            if (type == 'star') {
              HapticFeedback.selectionClick();
              starsEarned++;
              combo = min(5, combo + 1);
              score += 50 * combo;
              _spawnExplosion(px, py, const Color(0xFFFFBE0B));
              return true;
            } else if (type == 'shield') {
              HapticFeedback.mediumImpact();
              hasShield = true;
              _spawnExplosion(px, py, const Color(0xFF00F5D4));
              return true;
            } else if (type == 'magnet') {
              HapticFeedback.mediumImpact();
              magnetTicks = 180;
              _spawnExplosion(px, py, const Color(0xFFFF007F));
              return true;
            } else {
              if (hasShield) {
                HapticFeedback.heavyImpact();
                hasShield = false;
                combo = 1;
                _spawnExplosion(px, py, const Color(0xFFFF5400));
                return true;
              } else {
                HapticFeedback.vibrate();
                _spawnExplosion(px, py, Colors.redAccent);
                _endGame();
                return false;
              }
            }
          }
          if (it['y'] > 1.05 && it['type'] == 'star') {
            combo = 1;
          }
          return it['y'] > 1.1;
        });
      });

      if (widget.roomCode != null && tick % 20 == 0) {
        try {
          FirebaseDatabase.instance.ref('rooms/${widget.roomCode}/players/${widget.playerName}').set(score);
        } catch (_) {}
      }
    });
  }

  Future<void> _endGame() async {
    gameTimer?.cancel();
    setState(() => isGameOver = true);
    final prefs = await SharedPreferences.getInstance();
    final oldBest = prefs.getInt('bestScore') ?? 0;
    final oldStars = prefs.getInt('totalStars') ?? 0;
    if (score > oldBest) await prefs.setInt('bestScore', score);
    await prefs.setInt('totalStars', oldStars + starsEarned);
    try {
      await FirebaseFirestore.instance.collection('leaderboard').add({
        'name': widget.playerName,
        'score': score,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    double laneX(int lane) => (w / 3) * lane + (w / 6) - 34;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (isGameOver) return;
        if ((details.primaryVelocity ?? 0) < 0 && playerLane > 0) {
          HapticFeedback.selectionClick();
          setState(() => playerLane--);
        } else if ((details.primaryVelocity ?? 0) > 0 && playerLane < 2) {
          HapticFeedback.selectionClick();
          setState(() => playerLane++);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            const StarfieldBackdrop(speedFactor: 1.6),
            Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          (i == 1 ? const Color(0xFF9B5DE5) : const Color(0xFF00BBF9)).withOpacity(0.12),
                        ],
                      ),
                      border: const Border.symmetric(vertical: BorderSide(color: Colors.white12, width: 1.5)),
                    ),
                  ),
                ),
              ),
            ),
            ...items.map((it) {
              final type = it['type'];
              return Positioned(
                left: laneX(it['lane']),
                top: h * it['y'],
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: type == 'planet'
                      ? CustomPaint(painter: ToyPlanetPainter(style: it['planetStyle']))
                      : _powerItemWidget(type),
                ),
              );
            }),
            ...particles.map((p) => Positioned(
                  left: p['x'],
                  top: p['y'],
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: p['color'],
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: p['color'], blurRadius: 8)],
                    ),
                  ),
                )),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOutBack,
              left: laneX(playerLane) - 4,
              top: h * 0.78,
              child: SizedBox(
                width: 76,
                height: 86,
                child: CustomPaint(
                  painter: ToyRocketPainter(
                    colors: widget.skin.colors,
                    hasShield: hasShield,
                    flameTick: tick,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$score', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFFFBE0B), size: 20),
                            Text(' +$starsEarned  ', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFBE0B))),
                            if (combo > 1)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xFFFF007F), borderRadius: BorderRadius.circular(12)),
                                child: Text('${combo}x COMBO!', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (magnetTicks > 0)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: CircleAvatar(backgroundColor: Color(0xFFFF007F), radius: 16, child: Icon(Icons.bolt_rounded, color: Colors.white, size: 20)),
                          ),
                        if (hasShield)
                          const CircleAvatar(backgroundColor: Color(0xFF00F5D4), radius: 16, child: Icon(Icons.shield_rounded, color: Colors.black, size: 18)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isGameOver)
              Container(
                color: Colors.black87,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF241B6B), Color(0xFF120C3A)]),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFFFBE0B), width: 3),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t('over'), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFFFFBE0B))),
                        const SizedBox(height: 16),
                        Text('${t('score')}:$score', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text('⭐ +$starsEarned${t('stars')}', style: const TextStyle(fontSize: 20, color: Color(0xFF00F5D4), fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _startGame,
                          icon: const Icon(Icons.replay_rounded),
                          label: Text(t('retry'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00F5D4),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton(onPressed: () => Navigator.pop(context), child: Text(t('home'), style: const TextStyle(color: Colors.white70, fontSize: 16))),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _powerItemWidget(String type) {
    Color c = const Color(0xFFFFBE0B);
    IconData ic = Icons.star_rounded;
    if (type == 'shield') {
      c = const Color(0xFF00F5D4);
      ic = Icons.shield_rounded;
    } else if (type == 'magnet') {
      c = const Color(0xFFFF007F);
      ic = Icons.bolt_rounded;
    }
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Colors.white, c]),
        boxShadow: [BoxShadow(color: c.withOpacity(0.85), blurRadius: 18, spreadRadius: 3)],
      ),
      child: Icon(ic, color: Colors.white, size: 40),
    );
  }
}

class StarfieldBackdrop extends StatefulWidget {
  final double speedFactor;
  const StarfieldBackdrop({super.key, required this.speedFactor});

  @override
  State<StarfieldBackdrop> createState() => _StarfieldBackdropState();
}

class _StarfieldBackdropState extends State<StarfieldBackdrop> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<Offset> _stars = List.generate(45, (i) => Offset((i * 73 % 100) / 100, (i * 41 % 100) / 100));

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        size: Size.infinite,
        painter: _SpaceBgPainter(_stars, _ctrl.value * widget.speedFactor),
      ),
    );
  }
}

class _SpaceBgPainter extends CustomPainter {
  final List<Offset> stars;
  final double shift;
  _SpaceBgPainter(this.stars, this.shift);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1D1160), Color
