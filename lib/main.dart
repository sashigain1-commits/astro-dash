import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_data.dart';
import 'world_painters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const BrainyWorldApp());
}

class BrainyWorldApp extends StatelessWidget {
  const BrainyWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brainy World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF161B33),
      ),
      home: const TownHomeScreen(),
    );
  }
}

class TownHomeScreen extends StatefulWidget {
  const TownHomeScreen({super.key});

  @override
  State<TownHomeScreen> createState() => _TownHomeScreenState();
}

class _TownHomeScreenState extends State<TownHomeScreen> {
  String lang = 'en';
  int totalStars = 0;
  int totalIQ = 100;
  String outfitId = 'casual';
  String playerName = 'Explorer';
  final TextEditingController _nameCtrl = TextEditingController(text: 'Explorer');

  String t(String key) => worldStrings[lang]?[key] ?? worldStrings['en']![key]!;

  AvatarOutfit get currentOutfit => avatarOutfits.firstWhere(
        (o) => o.id == outfitId,
        orElse: () => avatarOutfits.first,
      );

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      lang = prefs.getString('lang') ?? 'en';
      totalStars = prefs.getInt('totalStars') ?? 0;
      totalIQ = prefs.getInt('totalIQ') ?? 100;
      outfitId = prefs.getString('outfitId') ?? 'casual';
      playerName = prefs.getString('playerName') ?? 'Explorer';
      _nameCtrl.text = playerName;
    });
  }

  Future<void> _saveName(String val) async {
    final clean = val.trim().isEmpty ? 'Explorer' : val.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('playerName', clean);
    setState(() => playerName = clean);
  }

  Future<void> _setLang(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', code);
    setState(() => lang = code);
  }

  Future<void> _openRoom(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1D2D50), Color(0xFF133B5C), Color(0xFF1E5F74)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Top Bar: Language + IQ + Stars
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PopupMenuButton<String>(
                      onSelected: _setLang,
                      color: const Color(0xFF1D2D50),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.language, color: Color(0xFF4CC9F0), size: 18),
                            const SizedBox(width: 6),
                            Text(langNames[lang] ?? 'English', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      itemBuilder: (_) => langNames.entries
                          .map((e) => PopupMenuItem(value: e.key, child: Text(e.value)))
                          .toList(),
                    ),
                    Row(
                      children: [
                        _statChip('🧠 $totalIQ ${t('iq')}', const Color(0xFF4CC9F0)),
                        const SizedBox(width: 8),
                        _statChip('⭐ $totalStars', const Color(0xFFFFBE0B)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Title
                Text(
                  t('title'),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Color(0xFFFFBE0B),
                  ),
                ),
                Text(t('subtitle'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 12),

                // Toca Character Avatar + Player Name
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 86,
                        height: 100,
                        child: CustomPaint(painter: TocaCharacterPainter(outfit: currentOutfit)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _nameCtrl,
                              onChanged: _saveName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              decoration: InputDecoration(
                                isDense: true,
                                filled: true,
                                fillColor: Colors.black26,
                                prefixIcon: const Icon(Icons.edit, size: 16, color: Color(0xFFFFBE0B)),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              onPressed: () => _openRoom(WardrobeScreen(lang: lang)),
                              icon: const Icon(Icons.checkroom, size: 18),
                              label: Text(t('wardrobe'), style: const TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF007F),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4 Interactive Toca-Style World Buildings
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: [
                    _buildingCard(
                      emoji: '🧪',
                      title: t('lab'),
                      color: const Color(0xFF7209B7),
                      onTap: () => _openRoom(InteractiveWorldRoom(roomType: 'lab', lang: lang, playerName: playerName)),
                    ),
                    _buildingCard(
                      emoji: '⚖️',
                      title: t('logic'),
                      color: const Color(0xFF3A86FF),
                      onTap: () => _openRoom(InteractiveWorldRoom(roomType: 'logic', lang: lang, playerName: playerName)),
                    ),
                    _buildingCard(
                      emoji: '🌱',
                      title: t('garden'),
                      color: const Color(0xFF06D6A0),
                      onTap: () => _openRoom(InteractiveWorldRoom(roomType: 'garden', lang: lang, playerName: playerName)),
                    ),
                    _buildingCard(
                      emoji: '🎹',
                      title: t('music'),
                      color: const Color(0xFFFF9F1C),
                      onTap: () => _openRoom(InteractiveWorldRoom(roomType: 'music', lang: lang, playerName: playerName)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Multiplayer & IQ Leaderboard Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openRoom(MultiplayerStudyScreen(lang: lang, playerName: playerName)),
                        icon: const Icon(Icons.groups),
                        label: Text(t('multi'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: const Color(0xFF4CC9F0),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openRoom(IQLeaderboardScreen(lang: lang)),
                        icon: const Icon(Icons.emoji_events),
                        label: Text(t('board'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: const Color(0xFFFFBE0B),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _buildingCard({
    required String emoji,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withOpacity(0.65)],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: color.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 5))],
          border: Border.all(color: Colors.white30, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// INTERACTIVE TOCA-STYLE ROOMS + MIND PUZZLES
// ============================================================================
class InteractiveWorldRoom extends StatefulWidget {
  final String roomType; // 'lab', 'logic', 'garden', 'music'
  final String lang;
  final String playerName;

  const InteractiveWorldRoom({
    super.key,
    required this.roomType,
    required this.lang,
    required this.playerName,
  });

  @override
  State<InteractiveWorldRoom> createState() => _InteractiveWorldRoomState();
}

class _InteractiveWorldRoomState extends State<InteractiveWorldRoom> {
  String outfitId = 'casual';
  Offset charPos = const Offset(130, 190);
  String? heldItem;
  String statusBanner = '';

  // Science Lab state
  final List<String> cauldronItems = [];
  PotionRecipe? discoveredPotion;

  // Logic Scale state
  int targetWeight = 7;
  final List<int> leftPan = [];
  final List<int> rightPan = [];

  // Eco Garden state
  int plantStage = 0; // 0: empty, 1: seed, 2: sprout, 3: fruit
  String smoothieResult = '';

  // Music Memory state
  final List<int> melodySeq = [];
  final List<int> userSeq = [];
  int activePad = -1;
  final Random rng = Random();

  String t(String key) => worldStrings[widget.lang]?[key] ?? worldStrings['en']![key]!;

  AvatarOutfit get currentOutfit => avatarOutfits.firstWhere(
        (o) => o.id == outfitId,
        orElse: () => avatarOutfits.first,
      );

  @override
  void initState() {
    super.initState();
    _loadOutfit();
    statusBanner = t('hint_${widget.roomType}');
    if (widget.roomType == 'logic') {
      targetWeight = 5 + rng.nextInt(6);
      rightPan.add(targetWeight);
    } else if (widget.roomType == 'music') {
      _nextMelodyRound();
    }
  }

  Future<void> _loadOutfit() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => outfitId = prefs.getString('outfitId') ?? 'casual');
  }

  Future<void> _rewardPlayer(String message) async {
    final prefs = await SharedPreferences.getInstance();
    final newStars = (prefs.getInt('totalStars') ?? 0) + 15;
    final newIQ = (prefs.getInt('totalIQ') ?? 100) + 50;
    await prefs.setInt('totalStars', newStars);
    await prefs.setInt('totalIQ', newIQ);

    setState(() => statusBanner = '🎉 $message (${t('solved')})');

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      await FirebaseFirestore.instance.collection('leaderboard').doc(widget.playerName).set({
        'name': widget.playerName,
        'score': newIQ,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  void _handleLabDrop(String elem) {
    setState(() {
      if (cauldronItems.length >= 2) cauldronItems.clear();
      cauldronItems.add(elem);
      if (cauldronItems.length == 2) {
        final a = cauldronItems[0];
        final b = cauldronItems[1];
        PotionRecipe? match;
        for (final r in labRecipes) {
          if ((r.a == a && r.b == b) || (r.a == b && r.b == a)) {
            match = r;
            break;
          }
        }
        if (match != null) {
          discoveredPotion = match;
          heldItem = match.emoji;
          _rewardPlayer('${match.resultName}: ${match.formula}');
        } else {
          discoveredPotion = null;
          statusBanner = '💨 $a + $b = Safe Fizz! Try H2 + O2 or Na + Cl!';
        }
      }
    });
  }

  void _handleWeightDrop(int w, bool isLeft) {
    setState(() {
      if (isLeft) {
        leftPan.add(w);
      } else {
        rightPan.add(w);
      }
      final lSum = leftPan.fold(0, (a, b) => a + b);
      final rSum = rightPan.fold(0, (a, b) => a + b);
      if (lSum == rSum && lSum > 0) {
        _rewardPlayer('Balanced at $lSum kg!');
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() {
            leftPan.clear();
            rightPan.clear();
            targetWeight = 4 + rng.nextInt(8);
            rightPan.add(targetWeight);
          });
        });
      }
    });
  }

  void _handleGardenDrop(String tool) {
    setState(() {
      if (tool == '🌱' && plantStage == 0) {
        plantStage = 1;
        statusBanner = '🌱 Seed planted! Now drag 💧 Watering Can!';
      } else if (tool == '💧' && plantStage == 1) {
        plantStage = 2;
        statusBanner = '🌿 Sprout growing! Drag ☀️ Sunlight!';
      } else if (tool == '☀️' && plantStage == 2) {
        plantStage = 3;
        heldItem = '🍎';
        smoothieResult = 'Vitamin Smoothie Ready!';
        _rewardPlayer('Photosynthesis Complete!');
      } else if (tool == '🔄') {
        plantStage = 0;
        heldItem = null;
        smoothieResult = '';
        statusBanner = t('hint_garden');
      }
    });
  }

  Future<void> _nextMelodyRound() async {
    userSeq.clear();
    melodySeq.add(rng.nextInt(4));
    for (final pad in melodySeq) {
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => activePad = pad);
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() => activePad = -1);
    }
  }

  void _tapMusicPad(int idx) {
    if (melodySeq.isEmpty) return;
    setState(() => activePad = idx);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => activePad = -1);
    });

    userSeq.add(idx);
    final step = userSeq.length - 1;
    if (userSeq[step] != melodySeq[step]) {
      setState(() {
        melodySeq.clear();
        statusBanner = '🎵 Oops! Watch carefully and try again!';
      });
      Future.delayed(const Duration(seconds: 1), _nextMelodyRound);
      return;
    }

    if (userSeq.length == melodySeq.length) {
      heldItem = '🎵';
      _rewardPlayer('Memory Level ${melodySeq.length} Cleared!');
      Future.delayed(const Duration(seconds: 1), _nextMelodyRound);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColors = {
      'lab': [const Color(0xFF240046), const Color(0xFF5A189A)],
      'logic': [const Color(0xFF1D3557), const Color(0xFF457B9D)],
      'garden': [const Color(0xFF1B4332), const Color(0xFF40916C)],
      'music': [const Color(0xFF590D22), const Color(0xFFA4133C)],
    }[widget.roomType]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(t(widget.roomType), style: const TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: bgColors.first,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: bgColors),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  statusBanner,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 85,
              left: 16,
              right: 16,
              bottom: 120,
              child: _buildRoomWorkspace(),
            ),
            Positioned(
              left: charPos.dx,
              top: charPos.dy,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    charPos = Offset(
                      (charPos.dx + details.delta.dx).clamp(0.0, MediaQuery.of(context).size.width - 100),
                      (charPos.dy + details.delta.dy).clamp(70.0, MediaQuery.of(context).size.height - 240),
                    );
                  });
                },
                child: Column(
                  children: [
                    if (heldItem != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Text(heldItem!, style: const TextStyle(fontSize: 20)),
                      ),
                    SizedBox(
                      width: 95,
                      height: 115,
                      child: CustomPaint(
                        painter: TocaCharacterPainter(outfit: currentOutfit, heldEmoji: heldItem),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 14,
              child: Container(
                height: 92,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF5C3A21),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFFFBE0B), width: 2),
                ),
                child: _buildBottomShelf(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomWorkspace() {
    if (widget.roomType == 'lab') {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DragTarget<String>(
            onAcceptWithDetails: (d) => _handleLabDrop(d.data),
            builder: (context, candidates, _) {
              return Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: discoveredPotion?.color.withOpacity(0.35) ?? Colors.black38,
                  border: Border.all(
                    color: candidates.isNotEmpty ? const Color(0xFFFFBE0B) : Colors.white54,
                    width: 4,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(discoveredPotion?.emoji ?? '⚗️', style: const TextStyle(fontSize: 54)),
                    const SizedBox(height: 6),
                    Text(
                      cauldronItems.isEmpty ? 'Drop Elements Here' : cauldronItems.join(' + '),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      );
    } else if (widget.roomType == 'logic') {
      final lSum = leftPan.fold(0, (a, b) => a + b);
      final rSum = rightPan.fold(0, (a, b) => a + b);
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              DragTarget<int>(
                onAcceptWithDetails: (d) => _handleWeightDrop(d.data, true),
                builder: (_, __, ___) => _panBox('Left: $lSum kg', leftPan),
              ),
              DragTarget<int>(
                onAcceptWithDetails: (d) => _handleWeightDrop(d.data, false),
                builder: (_, __, ___) => _panBox('Right: $rSum kg', rightPan),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 280,
            height: 170,
            child: CustomPaint(painter: BalanceScalePainter(leftWeight: lSum, rightWeight: rSum)),
          ),
        ],
      );
    } else if (widget.roomType == 'garden') {
      final stages = ['🪴 Empty Pot', '🌱 Tiny Seed', '🌿 Green Sprout', '🍎 Juicy Apple Tree'];
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DragTarget<String>(
            onAcceptWithDetails: (d) => _handleGardenDrop(d.data),
            builder: (_, __, ___) {
              return Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFF06D6A0), width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(stages[plantStage].split(' ').first, style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    Text(stages[plantStage], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    if (smoothieResult.isNotEmpty)
                      Text('🥤 $smoothieResult', style: const TextStyle(color: Color(0xFFFFBE0B), fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            },
          ),
        ],
      );
    } else {
      final padColors = [const Color(0xFFFF595E), const Color(0xFFFFCA3A), const Color(0xFF8AC926), const Color(0xFF1982C4)];
      final notes = ['DO 🎵', 'RE 🎶', 'MI 🎼', 'FA 🎹'];
      return Center(
        child: GridView.count(
          shrinkWrap: true,
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          children: List.generate(4, (i) {
            final isLit = activePad == i;
            return GestureDetector(
              onTap: () => _tapMusicPad(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: isLit ? Colors.white : padColors[i],
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isLit ? [BoxShadow(color: padColors[i], blurRadius: 20, spreadRadius: 4)] : [],
                ),
                child: Center(
                  child: Text(
                    notes[i],
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: isLit ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      );
    }
  }

  Widget _panBox(String label, List<int> weights) {
    return Container(
      width: 130,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white38),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(weights.map((e) => '${e}kg').join(', '), style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildBottomShelf() {
    if (widget.roomType == 'lab') {
      const elements = ['H2', 'O2', 'Na', 'Cl', 'C', 'Sun', 'Leaf'];
      return ListView(
        scrollDirection: Axis.horizontal,
        children: elements.map((el) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Draggable<String>(
              data: el,
              feedback: _shelfToken(el, const Color(0xFFFF007F)),
              child: _shelfToken(el, const Color(0xFF7209B7)),
            ),
          );
        }).toList(),
      );
    } else if (widget.roomType == 'logic') {
      const weights = [1, 2, 3, 4, 5];
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: weights.map((w) {
          return Draggable<int>(
            data: w,
            feedback: _shelfToken('${w}kg', const Color(0xFFFFBE0B)),
            child: _shelfToken('${w}kg', const Color(0xFF3A86FF)),
          );
        }).toList(),
      );
    } else if (widget.roomType == 'garden') {
      const tools = ['🌱', '💧', '☀️', '🔄'];
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: tools.map((tool) {
          return Draggable<String>(
            data: tool,
            feedback: _shelfToken(tool, const Color(0xFF06D6A0)),
            child: _shelfToken(tool, const Color(0xFF2D6A4F)),
          );
        }).toList(),
      );
    } else {
      return Center(
        child: ElevatedButton.icon(
          onPressed: () {
            melodySeq.clear();
            _nextMelodyRound();
          },
          icon: const Icon(Icons.replay),
          label: const Text('Replay Melody', style: TextStyle(fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFBE0B), foregroundColor: Colors.black),
        ),
      );
    }
  }

  Widget _shelfToken(String text, Color color) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.white)),
        ),
      ),
    );
  }
}

class WardrobeScreen extends StatefulWidget {
  final String lang;
  const WardrobeScreen({super.key, required this.lang});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  int totalStars = 0;
  String equipped = 'casual';
  List<String> unlocked = ['casual'];

  String t(String key) => worldStrings[widget.lang]?[key] ?? worldStrings['en']![key]!;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      totalStars = prefs.getInt('totalStars') ?? 0;
      equipped = prefs.getString('outfitId') ?? 'casual';
      unlocked = prefs.getStringList('unlockedOutfits') ?? ['casual'];
    });
  }

  Future<void> _selectOrBuy(AvatarOutfit item) async {
    final prefs = await SharedPreferences.getInstance();
    if (unlocked.contains(item.id)) {
      await prefs.setString('outfitId', item.id);
      setState(() => equipped = item.id);
    } else if (totalStars >= item.cost) {
      totalStars -= item.cost;
      unlocked.add(item.id);
      await prefs.setInt('totalStars', totalStars);
      await prefs.setStringList('unlockedOutfits', unlocked);
      await prefs.setString('outfitId', item.id);
      setState(() => equipped = item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t('wardrobe')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('⭐ $totalStars', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.78,
        ),
        itemCount: avatarOutfits.length,
        itemBuilder: (_, i) {
          final item = avatarOutfits[i];
          final isOwned = unlocked.contains(item.id);
          final isEquipped = equipped == item.id;
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isEquipped ? const Color(0xFF06D6A0) : Colors.white24, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 90,
                  height: 110,
                  child: CustomPaint(painter: TocaCharacterPainter(outfit: item)),
                ),
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                ElevatedButton(
                  onPressed: () => _selectOrBuy(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isEquipped ? const Color(0xFF06D6A0) : (isOwned ? const Color(0xFF4CC9F0) : const Color(0xFFFFBE0B)),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    isEquipped ? t('equipped') : (isOwned ? t('select') : '⭐ ${item.cost}'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class MultiplayerStudyScreen extends StatefulWidget {
  final String lang;
  final String playerName;
  const MultiplayerStudyScreen({super.key, required this.lang, required this.playerName});

  @override
  State<MultiplayerStudyScreen> createState() => _MultiplayerStudyScreenState();
}

class _MultiplayerStudyScreenState extends State<MultiplayerStudyScreen> {
  final TextEditingController _codeCtrl = TextEditingController();
  String? activeRoom;
  int totalIQ = 100;

  String t(String key) => worldStrings[widget.lang]?[key] ?? worldStrings['en']![key]!;

  @override
  void initState() {
    super.initState();
    _loadIQ();
  }

  Future<void> _loadIQ() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => totalIQ = prefs.getInt('totalIQ') ?? 100);
  }

  Future<void> _joinOrCreate(String code) async {
    if (code.trim().isEmpty) return;
    final cleanCode = code.trim().toUpperCase();
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      await FirebaseDatabase.instance.ref('study_rooms/$cleanCode/${widget.playerName}').set({
        'name': widget.playerName,
        'iq': totalIQ,
      });
    } catch (_) {}
    setState(() => activeRoom = cleanCode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('multi')), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: activeRoom == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      final code = (1000 + Random().nextInt(9000)).toString();
                      _joinOrCreate(code);
                    },
                    icon: const Icon(Icons.add_circle),
                    label: Text(t('create'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54),
                      backgroundColor: const Color(0xFF06D6A0),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _codeCtrl,
                    decoration: InputDecoration(
                      labelText: t('code'),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _joinOrCreate(_codeCtrl.text),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: const Color(0xFF4CC9F0),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: Text(t('join'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            : Column(
                children: [
                  Text('${t('code')}: $activeRoom', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFFFFBE0B))),
                  const SizedBox(height: 16),
                  Expanded(
                    child: StreamBuilder<DatabaseEvent>(
                      stream: FirebaseDatabase.instance.ref('study_rooms/$activeRoom').onValue,
                      builder: (_, snap) {
                        if (!snap.hasData || snap.data!.snapshot.value == null) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final raw = snap.data!.snapshot.value as Map;
                        final players = raw.values.toList();
                        return ListView.builder(
                          itemCount: players.length,
                          itemBuilder: (_, i) {
                            final p = players[i] as Map;
                            return Card(
                              color: Colors.white10,
                              child: ListTile(
                                leading: const CircleAvatar(child: Text('🧠')),
                                title: Text('${p['name'] ?? 'Player'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                trailing: Text('${p['iq'] ?? 100} IQ', style: const TextStyle(color: Color(0xFF06D6A0), fontWeight: FontWeight.bold, fontSize: 18)),
                                                         ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class IQLeaderboardScreen extends StatelessWidget {
  final String lang;
  const IQLeaderboardScreen({super.key, required this.lang});

  String t(String key) => worldStrings[lang]?[key] ?? worldStrings['en']![key]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t('board')), backgroundColor: Colors.transparent, elevation: 0),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('leaderboard').orderBy('score', descending: true).limit(30).snapshots(),
        builder: (_, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF06D6A0)));
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('Solve puzzles in any room to set your IQ record!'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final data = docs[i].data() as Map;
              return Card(
                color: Colors.white10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: i == 0 ? const Color(0xFFFFBE0B) : Colors.white24,
                    foregroundColor: i == 0 ? Colors.black : Colors.white,
                    child: Text('#${i + 1}', style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  title: Text('${data['name'] ?? 'Explorer'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text('${data['score'] ?? 100} IQ', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF06D6A0))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
