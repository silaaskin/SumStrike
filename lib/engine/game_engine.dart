import 'dart:math';
import '../constants/game_constants.dart';
import '../models/block_model.dart';
import 'selection_validator.dart';

//Bir hamlenin alabileceği 3 olası sonucu tanımlar
enum MoveResult { success, wrongSelection, selectionError }

//Hamle sonucunu taşıyan paket sınıfı
class SubmitResult {
  final MoveResult result;
  final int pointsEarned;

  const SubmitResult({required this.result, this.pointsEarned = 0});
}

class GameEngine {

  //Oyun tahtası bir matrix olarak tutulur
  late List<List<Block?>> _grid;

  int _targetNumber = 0;
  final Random _random = Random();
  int _nextBlockId = 0; //her yeni blok benzersiz id alır

  //Düşen blok yere inene kadar bağımsız tutulur
  Block? _fallingBlock;
  int _fallingCol = -1; //bloğun henüz düşmediğini gösterir
  int _fallingRow = -1;

  //Getter'lar
  List<List<Block?>> get grid => List.unmodifiable(_grid); //Grid'in değiştirilemez kopyası
  int get targetNumber => _targetNumber;
  bool get isFallingBlockActive => _fallingBlock != null;

  //Başlatma
  GameEngine() {
    _initGrid();
  }

  //Matrixi sıfırdan oluşturur ve başlangıç bloklarını alt satırlara yerleştirir
void _initGrid() {
  // List.generate ile rowCount satırlık, her satırı columnCount uzunluğunda null dolu bir 2D liste oluşturur
  _grid = List.generate(
    GameConstants.rowCount,
    (_) => List.filled(GameConstants.columnCount, null),
  );

  // rowCount'tan initialFilledRows çıkarılarak doldurulmaya başlanacak satır indeksi bulunur
  final startRow = GameConstants.rowCount - GameConstants.initialFilledRows;
  // startRow'dan son satıra kadar iç içe döngüyle her hücreye _randomBlock() atanır
  for (int row = startRow; row < GameConstants.rowCount; row++) {
    for (int col = 0; col < GameConstants.columnCount; col++) {
      _grid[row][col] = _randomBlock();
    }
  }

  // Grid hazır olduktan sonra ilk hedef sayıyı üretmek için _generateTargetNumber() çağrılır
  _generateTargetNumber();
}

  //Oyunu başa döndürmek için tüm state temizlenir ve grid yeniden oluşturulur
  void reset() {
    _fallingBlock = null;
    _fallingCol = -1;
    _fallingRow = -1;
    _initGrid();
  }

  //Hedef Sayı

  //targetMin ile targetMax arasında rastgele bir sayı üretilip _targetNumber'a atanır
  void _generateTargetNumber() {
    _targetNumber = GameConstants.targetMin +
        _random.nextInt(GameConstants.targetMax - GameConstants.targetMin + 1);
  }

  //Blok Üretimi

  //1–9 arasında rastgele benzersiz id'li yeni bir blok döner
  Block _randomBlock() {
    final value = 1 + _random.nextInt(9);
    return Block(id: _nextBlockId++, value: value);
  }

  //Seçim İşlemleri
 //Oyuncunun dokunduğu bloğu seçime eklemeyi ya da çıkarmayı dener, başarısızsa null döner
  List<({int row, int col})>? trySelectBlock({
    required int row,
    required int col,
    required List<({int row, int col})> currentSelection,
  }) {
    if (_grid[row][col] == null) return null;

    //indexWhere ile bloğun currentSelection içinde olup olmadığı aranır
    final alreadyIndex = currentSelection.indexWhere(
      (p) => p.row == row && p.col == col,
    );
    if (alreadyIndex != -1) {
      // Sadece listenin son elemanıysa sublist ile çıkarılır, ortadakiler çıkarılamaz
      if (alreadyIndex == currentSelection.length - 1) {
        return currentSelection.sublist(0, currentSelection.length - 1);
      }
      return null;
    }

    final candidate = (row: row, col: col);
    //SelectionValidator.canAddToSelection() ile candidate'in mevcut seçime eklenip eklenemeyeceği bool olarak döner
    final canAdd = SelectionValidator.canAddToSelection(
      currentSelection: currentSelection,
      candidate: candidate,
    );

    if (!canAdd) return null;

    //Spread operatörüyle mevcut listenin kopyasına candidate eklenerek yeni liste döner
    return [...currentSelection, candidate];
  }

SubmitResult submitSelection(List<({int row, int col})> selection) {
  // minimum blok sayısı kontrolü yapılır
  if (!SelectionValidator.isSelectionSubmittable(selection)) {
    return const SubmitResult(result: MoveResult.selectionError);
  }

  // seçili blokların value toplamını döner
  final sum = _sumOfSelection(selection);

  if (sum == _targetNumber) {
    // seçili blokların puan toplamını döner
    final earned = _pointsOfSelection(selection);
    // seçili hücreleri null yapar
    _removeBlocks(selection);
    // boşlukları kapatır, yeni hedef üretir
    _applyGravity();
    _generateTargetNumber();
    return SubmitResult(result: MoveResult.success, pointsEarned: earned);
  } else {
    return const SubmitResult(result: MoveResult.wrongSelection);
  }
}

  //selection'daki her blokun value'su fold ile toplanır
  int _sumOfSelection(List<({int row, int col})> selection) {
    //fold parametreleri: başlangıç (birikim, eleman)
    return selection.fold(0, (sum, pos) {
      final block = _grid[pos.row][pos.col];
      return sum + (block?.value ?? 0);
    });
  }

  //selection'daki her blokun points değeri fold ile toplanır
  int _pointsOfSelection(List<({int row, int col})> selection) {
      //fold parametreleri: başlangıç (birikim, eleman)
    return selection.fold(0, (sum, pos) {
      final block = _grid[pos.row][pos.col];
      return sum + (block?.points ?? 0);
    });
  }

  //Blok Silme ve Yerçekimi

  //verilen pozisyonlardaki hücreler null atanarak grid'den kaldırılır
void _removeBlocks(List<({int row, int col})> positions) {
  // her pozisyondaki hücreye null atanarak blok grid'den kaldırılır
  for (final pos in positions) {
    _grid[pos.row][pos.col] = null;
  }
}

void _applyGravity() {
  for (int col = 0; col < GameConstants.columnCount; col++) {
    // sütundaki null olmayan bloklar yukarıdan aşağıya sırayla toplanır
    final blocks = <Block>[];
    for (int row = 0; row < GameConstants.rowCount; row++) {
      if (_grid[row][col] != null) {
        blocks.add(_grid[row][col]!);
      }
    }

    //sütunun tüm hücreleri temizlenir
    for (int row = 0; row < GameConstants.rowCount; row++) {
      _grid[row][col] = null;
    }

    // emptyRows ile üstte kaç boş satır kalacağı hesaplanıp bloklar alta hizalanır
    final emptyRows = GameConstants.rowCount - blocks.length;
    for (int i = 0; i < blocks.length; i++) {
      _grid[emptyRows + i][col] = blocks[i];
    }
  }
}

  //Periyodik Blok Düşürme

  //timer tetiklendiğinde çağrılır; rastgele bir sütun seçilir, row 0 doluysa false döner
  bool startFallingBlock() {
    final col = _random.nextInt(GameConstants.columnCount);
    if (_grid[0][col] != null) return false; //seçilen sütun tamamen doluysa oyun biter
    _fallingBlock = _randomBlock();
    _fallingCol = col;
    _fallingRow = 0;
    return true;
  }

  //her adımda _fallingRow bir artırılır, zemine ya da dolu hücreye çarparsa grid'e yerleştirilir
  bool stepFallingBlock() {
    if (_fallingBlock == null) return false;
    final nextRow = _fallingRow + 1;
    //bir sonraki satır grid sınırını aşıyorsa veya o hücre doluysa blok yere inmiş demektir
    if (nextRow >= GameConstants.rowCount || _grid[nextRow][_fallingCol] != null) {
      //blok mevcut konumuna yerleştirilir, falling değişkenleri sıfırlanır
      _grid[_fallingRow][_fallingCol] = _fallingBlock;
      _fallingBlock = null;
      _fallingCol = -1;
      _fallingRow = -1;
      return false;
    }
    //henüz engel yoksa blok bir satır aşağı kaydırılır
    _fallingRow = nextRow;
    return true;
}

  //Ceza Mekaniği

  //her sütunda mevcut yığının bir üstündeki satıra yeni blok eklenir
  void applyPenalty() {
    for (int col = 0; col < GameConstants.columnCount; col++) {
      int insertRow = GameConstants.rowCount - 1; //sütun boşsa en alta ekle
      for (int row = 0; row < GameConstants.rowCount; row++) {
        if (_grid[row][col] != null) {
          insertRow = row - 1; //ilk dolu hücrenin bir üstü hedef satır
          break;
        }
      }
      if (insertRow >= 0) {
        _grid[insertRow][col] = _randomBlock();
      }
    }
  }

  //Oyun Sonu Kontrolü

  //row 0'da dolu bir hücre varsa true döner
  bool isGameOver() {
    for (int col = 0; col < GameConstants.columnCount; col++) {
      if (_grid[0][col] != null) return true;
    }
    return false;
  }

  //Grid Snapshot

  //orijinal _grid'in kopyası oluşturulur, seçili bloklar isSelected=true olarak işaretlenir
  List<List<Block?>> gridWithSelection(
    List<({int row, int col})> selection,
  ) {
    final snapshot = List.generate(
      GameConstants.rowCount,
      (row) => List.generate(
        GameConstants.columnCount,
        (col) => _grid[row][col],
      ),
    );

    //düşen blok grid'e henüz eklenmemiştir, yalnızca snapshot'a yerleştirilir
    if (_fallingBlock != null) {
      snapshot[_fallingRow][_fallingCol] = _fallingBlock;
    }

    //seçili konumlardaki bloklar copyWith ile isSelected=true kopyası oluşturulur
    for (final pos in selection) {
      final block = snapshot[pos.row][pos.col];
      if (block != null) {
        snapshot[pos.row][pos.col] = block.copyWith(isSelected: true);
      }
    }
    return snapshot;
  }

  //Karıştırma

  //grid'deki null olmayan tüm bloklar allBlocks listesine kopyalanır
  void shuffleGrid() {
    final allBlocks = <Block>[];
    for (int row = 0; row < GameConstants.rowCount; row++) {
      for (int col = 0; col < GameConstants.columnCount; col++) {
        if (_grid[row][col] != null) allBlocks.add(_grid[row][col]!);//dolu hücreleri al
      }
    }

    if (allBlocks.isEmpty) return;
    allBlocks.shuffle(_random);//liste içindeki bloklar rastgele sıraya sokulur


    //tüm hücrelere null atanarak grid sıfırlanır
    for (int row = 0; row < GameConstants.rowCount; row++) {
      for (int col = 0; col < GameConstants.columnCount; col++) {
        _grid[row][col] = null;
      }
    }

    //her sütuna düşen blok sayısı hesaplanır, kalan bloklar ilk sütunlara birer fazla verilir
    final total = allBlocks.length;
    final base = total ~/ GameConstants.columnCount;//her sütuna minimum
    final extra = total % GameConstants.columnCount;//artanlar

    int idx = 0;
    for (int col = 0; col < GameConstants.columnCount; col++) {
      final count = base + (col < extra ? 1 : 0);
      //bloklar sütunun altından yukarıya doğru yerleştirilir
      for (int i = 0; i < count; i++) {
        final row = GameConstants.rowCount - 1 - i;
        _grid[row][col] = allBlocks[idx++];
      }
    }
  }

  //Hedef Sayı Değiştirme

  //_targetNumber, mevcut grid'den hesaplanan ulaşılabilir değerler arasından güncellenir
  void changeTargetNumber() {
    _targetNumber = _generateReachableTarget(_targetNumber);
  }

  //komşu çiftlerden elde edilen toplamlar sıralanır, ilk ve son %20 elenerek ortadan seçim yapılır
  int _generateReachableTarget(int currentTarget) {
    final achievableSums = _findAchievablePairSums();
    achievableSums.remove(currentTarget); //mevcut hedefle aynı olmaması için çıkarılır

    if (achievableSums.isEmpty) {
      //ulaşılabilir toplam yoksa standart aralıktan farklı bir değer üretilir
      int newTarget;
      do {
        newTarget = GameConstants.targetMin +
            _random.nextInt(GameConstants.targetMax - GameConstants.targetMin + 1);
      } while (newTarget == currentTarget);
      return newTarget;
    }

    final sorted = achievableSums.toList()..sort();
    

    //sorted.length ~/ 5 ile ilk ve son %20 çok küçük ve çok büyük olmaması için indeks olarak hesaplanıp sublist'le çıkarılır
    List<int> candidates;
    if (sorted.length >= 5) {
      final startIdx = sorted.length ~/ 5;
      final endIdx = sorted.length - sorted.length ~/ 5;
      candidates = sorted.sublist(startIdx, endIdx);
    } else {
      candidates = sorted;
    }

    return candidates[_random.nextInt(candidates.length)];
  }

  //her hücre için 8 yönlü komşu taranır; ikisi de doluysa değerlerin toplamı sums'a eklenir
  Set<int> _findAchievablePairSums() {
    final sums = <int>{};
    for (int row = 0; row < GameConstants.rowCount; row++) {
      for (int col = 0; col < GameConstants.columnCount; col++) {
        if (_grid[row][col] == null) continue;//boşsa atla
        final v1 = _grid[row][col]!.value;//bloğun değeri
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue; //kendisi atlanır
            final nr = row + dr;
            final nc = col + dc;
            if (nr >= 0 && nr < GameConstants.rowCount &&
                nc >= 0 && nc < GameConstants.columnCount &&
                _grid[nr][nc] != null) {
              sums.add(v1 + _grid[nr][nc]!.value);
            }
          }
        }
      }
    }
    return sums;
  }

  //Debug Yardımcısı

  void printGrid() {
    for (int row = 0; row < GameConstants.rowCount; row++) {
      final rowStr = _grid[row].map((b) => b?.value.toString() ?? '.').join(' ');
      // ignore: avoid_print
      print('Row $row: $rowStr');
    }
  }
}
