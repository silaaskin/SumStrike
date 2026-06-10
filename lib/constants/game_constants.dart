import 'package:flutter/material.dart';

class GameConstants {
  GameConstants._(); // Bu sınıftan nesne üretilemesin

  //Grid boyutları
  static const int columnCount = 8;
  static const int rowCount = 10;

  //Başlangıç ayarları
  static const int initialFilledRows = 3;
  //Drop interval saniye cinsinden
  static const int initialDropIntervalSec = 5;
  static const int minDropIntervalSec = 1;

  static const int speedIncreaseStep = 100;

  //Seçim kuralları
  static const int minBlockSelection = 2;
  static const int maxBlockSelection = 4;

  //3 yanlış seçimde ceza uygulanır
  static const int wrongSelectionPenaltyThreshold = 3;

  //Hedef sayı aralığı
  //Hedef sayı, tek blok değerinden büyük olmalı ki
  //oyuncu en az 2 blok seçmek zorunda kalsın.
  //Max: 4 blok * 9 değer = 36
  static const int targetMin = 3;   // 1+2 minimum iki blok
  static const int targetMax = 36;  // her zaman 36'ten küçük

  //Sayı - Renk eşleştirmesi
  static const Map<int, Color> numberColors = {
    1: Color(0xFFE74C3C),
    2: Color(0xFFE67E22),
    3: Color(0xFFF1C40F),
    4: Color(0xFF2ECC71),
    5: Color(0xFF1ABC9C),
    6: Color(0xFF3498DB),
    7: Color(0xFF9B59B6),
    8: Color(0xFFE91E63),
    9: Color(0xFF795548),
  };

  //Score hesabı için her sayı değerine karşılık gelen puan
  static const Map<int, int> numberPoints = {
    1: 1,
    2: 2,
    3: 3,
    4: 5,
    5: 7,
    6: 9,
    7: 12,
    8: 15,
    9: 20,
  };

  //Leaderboard'da saklanacak maksimum skor sayısı
  static const int leaderboardMaxEntries = 10;

  //Cihazın yerel deposunda skor listesinin hangi isimle saklanacağını belirleyen sabit anahtar
  static const String leaderboardKey = 'leaderboard_scores';

  //Karıştırma mekaniği
  static const int freeShuffleCount = 3;     
  static const int shufflePenaltyBase = 10;    
  static const int shufflePenaltyIncrement = 5;

  //Hedef sayı değiştirme mekaniği
  static const int freeTargetChangeCount = 1;    
  static const int targetChangePenaltyBase = 15; 
  static const int targetChangePenaltyIncrement = 5;
}
