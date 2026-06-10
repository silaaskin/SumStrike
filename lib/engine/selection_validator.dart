import '../constants/game_constants.dart';

class SelectionValidator {
  SelectionValidator._();

  static bool canAddToSelection({
    required List<({int row, int col})> currentSelection,
    required ({int row, int col}) candidate,
  }) {
    // Kural 1: Maksimum blok sayısı
    if (currentSelection.length >= GameConstants.maxBlockSelection) return false;

    // Kural 2: Aynı blok tekrar seçilemesin
    if (currentSelection.any(
      (p) => p.row == candidate.row && p.col == candidate.col,
    )) {
      return false;
    }

    //İlk blok: her zaman geçerli
    if (currentSelection.isEmpty) return true;

    //Yeni adımın yönünü belirle
    final last = currentSelection.last;
    final newDir = _direction(last, candidate);
    //Komşuluk sağlanmıyorsa null döner ve seçim reddedilir
    if (newDir == null) return false;

    //İkinci blok: yön serbestçe seçilir
    if (currentSelection.length == 1) return true;

    //Üçüncü - dördüncü blok: kurulu yönle eşleşmeli
    final chainDir = _direction(currentSelection[0], currentSelection[1]);
    return newDir == chainDir;
  }

  //İki pozisyon arasındaki adımın yönünü döner.
  //Yatay - 'h', Dikey - 'v', Çapraz - 'd', Komşu değil - null.
  static String? _direction(
    ({int row, int col}) a,
    ({int row, int col}) b,
  ) {
    final dr = (a.row - b.row).abs();
    final dc = (a.col - b.col).abs();
    //Satır farkı ve sütun farkına göre yön belirlenir
    if (dr == 0 && dc == 1) return 'h';
    if (dr == 1 && dc == 0) return 'v';
    if (dr == 1 && dc == 1) return 'd';
    return null;
  }

  //Seçimin onaylanmaya hazır olup olmadığını kontrol eder
  static bool isSelectionSubmittable(List<({int row, int col})> selection) {
    return selection.length >= GameConstants.minBlockSelection;
  }

  // Seçimi sıfırlamak için boş liste döner
  static List<({int row, int col})> emptySelection() => [];
}
