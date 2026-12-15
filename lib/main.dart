import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const AstroDashApp());
}

const Map<String, Map<String, String>> appStrings = {
  'en': {'title': 'ASTRO DASH', 'solo': 'SOLO DASH', 'multi': '4-PLAYER ROOM', 'board': 'LEADERBOARD', 'login': 'Google Sign-In', 'guest': 'Guest Play', 'score': 'Score', 'best': 'Best', 'over': 'MISSION OVER!', 'retry': 'PLAY AGAIN', 'home': 'HOME', 'create': 'CREATE ROOM', 'join': 'JOIN ROOM', 'code': 'Room Code'},
  'hi': {'title': 'एस्ट्रो डैश', 'solo': 'सोलो खेलें', 'multi': '4-खिलाड़ी रूम', 'board': 'लीडरबोर्ड', 'login': 'गूगल लॉगिन', 'guest': 'गेस्ट खेलें', 'score': 'स्कोर', 'best': 'सर्वश्रेष्ठ', 'over': 'मिशन समाप्त!', 'retry': 'फिर से खेलें', 'home': 'होम', 'create': 'रूम बनाएं', 'join': 'रूम जुड़ें', 'code': 'रूम कोड'},
  'bn': {'title': 'অ্যাস্ট্রো ড্যাশ', 'solo': 'সোলো ড্যাশ', 'multi': '৪-প্লেয়ার রুম', 'board': 'লিডারবোর্ড', 'login': 'গুগল লগইন', 'guest': 'গেস্ট প্লে', 'score': 'স্কোর', 'best': 'সেরা', 'over': 'মিশন শেষ!', 'retry': 'আবার খেলুন', 'home': 'হোম', 'create': 'রুম তৈরি করুন', 'join': 'রুমে যোগ দিন', 'code': 'রুম কোড'},
  'es': {'title': 'ASTRO DASH', 'solo': 'JUGAR SOLO', 'multi': 'SALA 4 JUGADORES', 'board': 'CLASIFICACIÓN', 'login': 'Entrar con Google', 'guest': 'Invitado', 'score': 'Puntos', 'best': 'Mejor', 'over': '¡FIN DE MISIÓN!', 'retry': 'REINTENTAR', 'home': 'INICIO', 'create': 'CREAR SALA', 'join': 'UNIRSE', 'code': 'Código'},
  'fr': {'title': 'ASTRO DASH', 'solo': 'MODE SOLO', 'multi': 'SALON 4 JOUEURS', 'board': 'CLASSEMENT', 'login': 'Connexion Google', 'guest': 'Invité', 'score': 'Score', 'best': 'Record', 'over': 'MISSION TERMINÉE!', 'retry': 'REJOUER', 'home': 'ACCUEIL', 'create': 'CRÉER SALON', 'join': 'REJOINDRE', 'code': 'Code'},
  'de': {'title': 'ASTRO DASH', 'solo': 'SOLO-LAUF', 'multi': '4-SPIELER-RAUM', 'board': 'BESTENLISTE', 'login': 'Google-Login', 'guest': 'Gastspiel', 'score': 'Punkte', 'best': 'Rekord', 'over': 'MISSION VORBEI!', 'retry': 'NOCHMAL', 'home': 'START', 'create': 'RAUM ERSTELLEN', 'join': 'BEITRETEN', 'code': 'Raumcode'},
  'ja': {'title': 'アストロダッシュ', 'solo': 'ソロダッシュ', 'multi': '4人対戦ルーム', 'board': 'ランキング', 'login': 'Googleログイン', 'guest': 'ゲストプレイ', 'score': 'スコア', 'best': 'ベスト', 'over': 'ミッション終了！', 'retry': 'もう一度', 'home': 'ホーム', 'create': 'ルーム作成', 'join': '参加する', 'code': 'ルームコード'},
  'ko': {'title': '아스트로 대시', 'solo': '솔로 대시', 'multi': '4인 멀티룸', 'board': '리더보드', 'login': '구글 로그인', 'guest': '게스트 플레이', 'score': '점수', 'best': '최고', 'over': '미션 종료!', 'retry': '다시 하기', 'home': '홈', 'create': '방 만들기', 'join': '참여하기', 'code': '방 코드'},
  'ar': {'title': 'أسترو داش', 'solo': 'لعب فردي', 'multi': 'غرفة 4 لاعبين', 'board': 'لوحة الصدارة', 'login': 'دخول جوجل', 'guest': 'لعب كضيف', 'score': 'النتيجة', 'best': 'الأفضل', 'over': 'انتهت المهمة!', 'retry': 'العب مجدداً', 'home': 'الرئيسية', 'create': 'إنشاء غرفة', 'join': 'انضمام', 'code': 'رمز الغرفة'},
  'pt': {'title': 'ASTRO DASH', 'solo': 'MODO SOLO', 'multi': 'SALA 4 JOGADORES', 'board': 'RANKING', 'login': 'Entrar com Google', 'guest': 'Convidado', 'score': 'Pontos', 'best': 'Recorde', 'over': 'FIM DA MISSÃO!', 'retry': 'JOGAR DE NOVO', 'home': 'INÍCIO', 'create': 'CRIAR SALA', 'join': 'ENTRAR', 'code': 'Código'},
};

const Map<String, String> langNames = {
  'en': 'English', 'hi': 'हिन्दी', 'bn': 'বাংলা', 'es': 'Español', 'fr': 'Français',
  'de': 'Deutsch', 'ja': '日本語', 'ko': '한국어', 'ar': 'العربية', 'pt': 'Português',
};

class AstroDashApp extends StatelessWidget {
  const AstroDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Astro Dash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0B26),
        colorScheme: const ColorScheme.dark(primary: Color(0xFFFF9F1C), secondary: Color(0xFF2EC4B6)),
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

class _HomeScreenState extends State<HomeScreen> {
  String lang = 'en';
  int bestScore = 0;
  String playerName = 'AstroCadet';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lang = prefs.getString('lang') ?? 'en';
      bestScore = prefs.getInt('bestScore') ?? 0;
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1446), Color(0xFF0B091E)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
                          const SizedBox(width: 6),
                          Text('${t('best')}: $bestScore', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    DropdownButton<String>(
                      value: lang,
                      dropdownColor: const Color(0xFF1E1952),
                      underline: const SizedBox(),
                      items: langNames.entries
                          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                          .toList(),
                      onChanged: (val) async {
                        if (val != null) {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('lang', val);
                          setState(() => lang = val);
                        }
                      },
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(colors: [Color(0xFFFFBF69), Color(0xFFFF9F1C)]),
                    boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
                  ),
                  child: const Icon(Icons.rocket_launch_rounded, size: 64, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  t('title'),
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.white),
                ),
                Text(playerName, style: const TextStyle(color: Colors.cyanAccent, fontSize: 14)),
                const Spacer(),
                _toyButton(t('solo'), Icons.play_arrow_rounded, const Color(0xFF2EC4B6), () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(lang: lang, playerName: playerName)));
                  _loadPrefs();
                }),
                const SizedBox(height: 14),
                _toyButton(t('multi'), Icons.groups_rounded, const Color(0xFFFF9F1C), () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => MultiplayerLobby(lang: lang, playerName: playerName)));
                }),
                const SizedBox(height: 14),
                _toyButton(t('board'), Icons.leaderboard_rounded, const Color(0xFFE71D36), () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen(lang: lang)));
                }),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _toyButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: color.withOpacity(0.45), offset: const Offset(0, 6), blurRadius: 12)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final String lang;
  final String playerName;
  final String? roomCode;
  const GameScreen({super.key, required this.lang, required this.playerName, this.roomCode});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int playerLane = 1;
  int score = 0;
  bool isGameOver = false;
  Timer? gameTimer;
  final List> obstacles = [];
  final Random rng = Random();

  String t(String key) => appStrings[widget.lang]?[key] ?? appStrings['en']![key]!;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    playerLane = 1;
    score = 0;
    isGameOver = false;
    obstacles.clear();
    gameTimer?.cancel();
    int tick = 0;
    gameTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted) return;
      setState(() {
        tick++;
        score++;
        if (tick % 18 == 0) {
          obstacles.add({
            'lane': rng.nextInt(3),
            'y': -0.1,
            'isStar': rng.nextInt(4) == 0,
          });
        }
        for (var obs in obstacles) {
          obs['y'] += 0.025 + (score / 40000);
        }
        obstacles.removeWhere((obs) {
          if (obs['y'] > 0.78 && obs['y'] < 0.90 && obs['lane'] == playerLane) {
            if (obs['isStar'] == true) {
              score += 50;
              return true;
            } else {
              _endGame();
              return false;
            }
          }
          return obs['y'] > 1.1;
        });
      });
      if (widget.roomCode != null && tick % 15 == 0) {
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
    if (score > oldBest) {
      await prefs.setInt('bestScore', score);
    }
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
    double laneX(int lane) => (w / 3) * lane + (w / 6) - 28;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (isGameOver) return;
        if ((details.primaryVelocity ?? 0) < 0 && playerLane > 0) {
          setState(() => playerLane--);
        } else if ((details.primaryVelocity ?? 0) > 0 && playerLane < 2) {
          setState(() => playerLane++);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: i.isEven ? const Color(0xFF141136) : const Color(0xFF1A1647),
                      border: const Border.symmetric(vertical: BorderSide(color: Colors.white10)),
                    ),
                  ),
                ),
              ),
            ),
            ...obstacles.map((obs) => Positioned(
                  left: laneX(obs['lane']),
                  top: h * obs['y'],
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: obs['isStar'] ? Colors.amber : const Color(0xFFE71D36),
                      boxShadow: [
                        BoxShadow(
                          color: (obs['isStar'] ? Colors.amber : Colors.redAccent).withOpacity(0.6),
                          blurRadius: 12,
                        )
                      ],
                    ),
                    child: Icon(
                      obs['isStar'] ? Icons.star_rounded : Icons.public_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                )),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 110),
              left: laneX(playerLane),
              top: h * 0.80,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF2EC4B6), Color(0xFF00A896)]),
                  boxShadow: [BoxShadow(color: Colors.tealAccent.withOpacity(0.6), blurRadius: 16)],
                ),
                child: const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 32),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${t('score')}: $score', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    if (widget.roomCode != null)
                      Chip(label: Text('${t('code')}: ${widget.roomCode}'), backgroundColor: Colors.deepPurple),
                  ],
                ),
              ),
            ),
            if (isGameOver)
              Container(
                color: Colors.black87,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(t('over'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.amber)),
                      const SizedBox(height: 12),
                      Text('${t('score')}: $score', style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 24),
                      ElevatedButton(onPressed: _startGame, child: Text(t('retry'))),
                      TextButton(onPressed: () => Navigator.pop(context), child: Text(t('home'))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MultiplayerLobby extends StatefulWidget {
  final String lang;
  final String playerName;
  const MultiplayerLobby({super.key, required this.lang, required this.playerName});

  @override
  State<MultiplayerLobby> createState() => _MultiplayerLobbyState();
}

class _MultiplayerLobbyState extends State<MultiplayerLobby> {
  final TextEditingController _codeCtrl = TextEditingController();
  String t(String key) => appStrings[widget.lang]?[key] ?? appStrings['en']![key]!;

  void _createRoom() {
    final code = (1000 + Random().nextInt(9000)).toString();
    try {
      FirebaseDatabase.instance.ref('rooms/$code/players/${widget.playerName}').set(0);
    } catch (_) {}
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(lang: widget.lang, playerName: widget.playerName, roomCode: code)),
    );
  }

  void _joinRoom() {
    final code = _codeCtrl.text.trim();
    if (code.length == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => GameScreen(lang: widget.lang, playerName: widget.playerName, roomCode: code)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('multi')), backgroundColor: Colors.transparent),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _createRoom,
              icon: const Icon(Icons.add_circle_outline),
              label: Text(t('create')),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 54)),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(labelText: t('code'), border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _joinRoom,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 54)),
              child: Text(t('join')),
            ),
          ],
        ),
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  final String lang;
  const LeaderboardScreen({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final title = appStrings[lang]?['board'] ?? 'LEADERBOARD';
    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.transparent),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('leaderboard').orderBy('score', descending: true).limit(20).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return ListTile(
                leading: CircleAvatar(backgroundColor: Colors.amber, child: Text('#${i + 1}', style: const TextStyle(color: Colors.black))),
                title: Text(data['
