import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    // Ekran açılınca güncel skorları yükle
    context.read<GameProvider>().loadLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    final scores = context.watch<GameProvider>().leaderboard;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          'SKOR TABLOSU',
          style: TextStyle(letterSpacing: 2, fontSize: 18),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: scores.isEmpty
          ? const Center(
              child: Text(
                'Henüz skor yok.\nOyunu oyna ve ilk sırayı al!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: scores.length,
              itemBuilder: (context, index) {
                final score = scores[index];
                final isTop3 = index < 3;

                final medals = ['🥇', '🥈', '🥉'];
                final medal = index < 3 ? medals[index] : '${index + 1}.';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isTop3
                        ? const Color(0xFF16213E)
                        : const Color(0xFF0F3460),
                    borderRadius: BorderRadius.circular(12),
                    border: isTop3
                        ? Border.all(
                            color: _medalColor(index),
                            width: 1.5,
                          )
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        medal,
                        style: TextStyle(
                          fontSize: isTop3 ? 22 : 16,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '$score',
                        style: TextStyle(
                          fontSize: isTop3 ? 26 : 20,
                          fontWeight: FontWeight.bold,
                          color: isTop3 ? Colors.white : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Color _medalColor(int index) {
    return switch (index) {
      0 => const Color(0xFFFFD700),
      1 => const Color(0xFFC0C0C0),
      2 => const Color(0xFFCD7F32),
      _ => Colors.white24,
    };
  }
}