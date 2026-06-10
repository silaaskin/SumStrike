import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../constants/game_constants.dart';
import '../models/block_model.dart';
import 'leaderboard_screen.dart';
import '../engine/game_engine.dart';

//gameState'e göre _IdleView, _PlayingView veya _GameOverView seçilir
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: switch (provider.gameState) {
          GameState.idle => _IdleView(),
          GameState.playing => _PlayingView(),
          GameState.gameOver => _GameOverView(),
        },
      ),
    );
  }
}

// IDLE Ana Menü

class _IdleView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.read<GameProvider>();
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'SUM STRIKE',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Komşu blokları seç, hedefe ulaş',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 60),
          _MenuButton(
            label: 'OYUNA BAŞLA',
            color: const Color(0xFF3498DB),
            onTap: provider.startGame,
          ),
          const SizedBox(height: 16),
          _MenuButton(
            label: 'SKOR TABLOSU',
            color: const Color(0xFF2ECC71),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

//PLAYING Oyun Ekranı 

//_TopBar, _TargetBar, _GameGrid, _BottomBar ve _ActionBar dikey olarak sıralanır
class _PlayingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TopBar(),
        const SizedBox(height: 8),
        _TargetBar(),
        const SizedBox(height: 8),
        _GameGrid(),
        const SizedBox(height: 8),
        _BottomBar(),
        const SizedBox(height: 6),
        _ActionBar(),
        const SizedBox(height: 8),
      ],
    );
  }
}

//provider.totalScore, currentDropInterval ve wrongSelectionCount okunup gösterilir
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          //skor
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SKOR', style: TextStyle(color: Colors.white54, fontSize: 11)),
              Text(
                '${provider.totalScore}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          //hız göstergesi
          Column(
            children: [
              const Text('HIZ', style: TextStyle(color: Colors.white54, fontSize: 11)),
              Text(
                '${provider.currentDropInterval}s',
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
            ],
          ),
          //yanlış sayacı
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('YANLIŞ', style: TextStyle(color: Colors.white54, fontSize: 11)),
              //wrongSelectionPenaltyThreshold kadar ikon üretilir; i < wrongSelectionCount olanlar kırmızı gösterilir
              Row(
                children: List.generate(
                  GameConstants.wrongSelectionPenaltyThreshold,
                  (i) => Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.close,
                      size: 18,
                      color: i < provider.wrongSelectionCount
                          ? Colors.redAccent
                          : Colors.white24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//lastMoveResult'a göre borderColor mavi, yeşil veya kırmızıya atanır
class _TargetBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    Color borderColor = const Color(0xFF3498DB);
    if (provider.lastMoveResult == MoveResult.success) {
      borderColor = const Color(0xFF2ECC71);
    } else if (provider.lastMoveResult == MoveResult.wrongSelection) {
      borderColor = Colors.redAccent;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'HEDEF: ',
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
          Text(
            '${provider.targetNumber}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (provider.selectionCount > 0) ...[
            const SizedBox(width: 20),
            const Text('SEÇİLEN: ', style: TextStyle(color: Colors.white54, fontSize: 14)),
            Text(
              '${provider.selectionCount}/${GameConstants.maxBlockSelection}',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }
}

//_knownBlockIds önceki frame'deki blok id'lerini tutar; yeni id'ler için animasyon başlatılır
class _GameGrid extends StatefulWidget {
  static const double _spacing = 3.0;

  @override
  State<_GameGrid> createState() => _GameGridState();
}

class _GameGridState extends State<_GameGrid> {
  //null ise ilk build demektir; animasyon tetiklenmez, bloklar doğrudan yerleştirilir
  Set<int>? _knownBlockIds;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final grid = provider.grid;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            //cellW ve cellH, mevcut kısıtlamalardan her hücreye düşen boyutlar olarak hesaplanır
            final cellW = (constraints.maxWidth -
                    (GameConstants.columnCount - 1) * _GameGrid._spacing) /
                GameConstants.columnCount;
            final cellH = (constraints.maxHeight -
                    (GameConstants.rowCount - 1) * _GameGrid._spacing) /
                GameConstants.rowCount;

            final knownIds = _knownBlockIds;
            final currentBlockIds = <int>{};
            final backgroundCells = <Widget>[];
            final blockWidgets = <Widget>[];

            for (int row = 0; row < GameConstants.rowCount; row++) {
              for (int col = 0; col < GameConstants.columnCount; col++) {
                final left = col * (cellW + _GameGrid._spacing);
                final actualTop = row * (cellH + _GameGrid._spacing);

                backgroundCells.add(Positioned(
                  left: left,
                  top: actualTop,
                  width: cellW,
                  height: cellH,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F3460),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ));

                final block = grid[row][col];
                if (block != null) {
                  currentBlockIds.add(block.id);
                  //knownIds'de olmayan id isNew=true alır; AnimatedPositioned top'u -cellH'den başlar
                  final isNew = knownIds != null && !knownIds.contains(block.id);

                  blockWidgets.add(AnimatedPositioned(
                    key: ValueKey(block.id),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeIn,
                    left: left,
                    top: isNew ? -cellH : actualTop,
                    width: cellW,
                    height: cellH,
                    child: _BlockCell(row: row, col: col, block: block),
                  ));
                }
              }
            }

            //postFrameCallback'te _knownBlockIds güncellenir; yeni blok varsa setState animasyonu başlatır
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final hasNew = knownIds != null &&
                  currentBlockIds.difference(knownIds).isNotEmpty;
              _knownBlockIds = currentBlockIds;
              if (hasNew) setState(() {});
            });

            //ClipRect, top < 0 olan blokları grid dışında gizler
            return ClipRect(
              child: Stack(children: [...backgroundCells, ...blockWidgets]),
            );
          },
        ),
      ),
    );
  }
}

//block.isSelected true ise renk beyaz ve gölgeli, false ise block.color kullanılır
class _BlockCell extends StatelessWidget {
  final int row;
  final int col;
  final Block? block;

  const _BlockCell({required this.row, required this.col, this.block});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<GameProvider>();

    if (block == null) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0F3460),
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }

    return GestureDetector(
      onTap: () => provider.onBlockTap(row, col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: block!.isSelected
              ? Colors.white
              : block!.color,
          borderRadius: BorderRadius.circular(6),
          border: block!.isSelected
              ? Border.all(color: Colors.white, width: 2)
              : null,
          boxShadow: block!.isSelected
              ? [BoxShadow(color: Colors.white.withValues(alpha: 0.5), blurRadius: 8)]
              : null,
        ),
        child: Center(
          child: Text(
            '${block!.value}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: block!.isSelected ? block!.color : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

//isSelectionSubmittable false iken onPressed null'a set edilir, onayla butonu devre dışı kalır
class _BottomBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          //temizle butonu
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white30),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: provider.clearSelection,
              child: const Text(
                'TEMİZLE',
                style: TextStyle(color: Colors.white54, letterSpacing: 1),
              ),
            ),
          ),
          const SizedBox(width: 12),
          //onayla butonu
          Expanded(
            flex: 2,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: provider.isSelectionSubmittable
                    ? const Color(0xFF2ECC71)
                    : Colors.white12,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: provider.isSelectionSubmittable
                  ? provider.submitSelection
                  : null,
              child: const Text(
                'ONAYLA',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//ACTION BAR Karıştırma & Hedef Değiştirme

//freeShufflesRemaining ve freeTargetChangesRemaining okunarak her butona iletilir
class _ActionBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _ActionButton(
            icon: Icons.shuffle_rounded,
            label: 'KARIŞTIR',
            freeRemaining: provider.freeShufflesRemaining,
            penalty: provider.shufflePenalty,
            onTap: () => _handleAction(
              context: context,
              penalty: provider.shufflePenalty,
              onConfirm: provider.shuffle,
            ),
          ),
          const SizedBox(width: 10),
          _ActionButton(
            icon: Icons.swap_horiz_rounded,
            label: 'HEDEF DEĞİŞTİR',
            freeRemaining: provider.freeTargetChangesRemaining,
            penalty: provider.targetChangePenalty,
            onTap: () => _handleAction(
              context: context,
              penalty: provider.targetChangePenalty,
              onConfirm: provider.changeTarget,
            ),
          ),
        ],
      ),
    );
  }

  //penalty > 0 ise showDialog çağrılır, kullanıcı iptal ederse onConfirm tetiklenmez
  Future<void> _handleAction({
    required BuildContext context,
    required int penalty,
    required VoidCallback onConfirm,
  }) async {
    if (penalty > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF16213E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text(
            'Dikkat!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Bu işlem $penalty puan düşürecek.\nDevam etmek istiyor musun?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('İPTAL', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('DEVAM ET', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ) ?? false;
      if (!confirmed) return;
    }
    onConfirm();
  }
}

//isFree true ise accentColor mor, false ise turuncu, alt satırda kalan hak ya da ceza miktarı gösterilir
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int freeRemaining;
  final int penalty;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.freeRemaining,
    required this.penalty,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFree = freeRemaining > 0;
    final accentColor = isFree ? const Color(0xFF9B59B6) : Colors.orangeAccent;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF16213E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accentColor, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isFree ? Colors.white : Colors.orangeAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  //isFree true ise kalan ücretsiz hak, false ise ceza miktarı gösterilir
                  Text(
                    isFree ? '$freeRemaining ücretsiz' : '-$penalty puan',
                    style: TextStyle(
                      color: isFree ? Colors.white54 : Colors.orangeAccent.withValues(alpha: 0.8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//GAME OVER

class _GameOverView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'OYUN BİTTİ',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 16),
          const Text('SKORUN', style: TextStyle(color: Colors.white54)),
          Text(
            '${provider.totalScore}',
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 40),
          _MenuButton(
            label: 'YENİDEN OYNA',
            color: const Color(0xFF3498DB),
            onTap: provider.restartGame,
          ),
          const SizedBox(height: 16),
          _MenuButton(
            label: 'SKOR TABLOSU',
            color: const Color(0xFF2ECC71),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              //gameState idle'a alınır
              context.read<GameProvider>().resetToIdle();
            },
            child: const Text(
              'ANA MENÜ',
              style: TextStyle(color: Colors.white38, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }
}
