import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/game_constants.dart';

//tek bir ScoreService instance'ı uygulama boyunca kullanılır
class ScoreService {
  ScoreService._(); // dışarıdan nesne üretilemesin
  static final ScoreService instance = ScoreService._(); // tek nesne burada oluşturulur, hep bu kullanılır

  //Mevcut skorları büyükten küçüğe sıralı döner
  //Future: arka planda çalışır, uygulama akmaya devam eder
  Future<List<int>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance(); //telefon belleğine bağlan
    final raw = prefs.getString(GameConstants.leaderboardKey); //'leaderboard_scores' anahtarıyla oku, string veya null döner
    if (raw == null) return []; //hiç kayıt yoksa boş liste dön

    try {
      final list = (jsonDecode(raw) as List).cast<int>(); //string'i listeye çevir, elemanları int olarak işaretle
      list.sort((a, b) => b.compareTo(a)); // büyükten küçüğe
      return list;
    } catch (_) {
      // Bozuk JSON verisi tespit edilirse leaderboard sıfırlanır
      await prefs.remove(GameConstants.leaderboardKey); //bozuk veriyi sil
      return []; //boş liste dön, uygulama çökmez
    }
  }

  //Yeni skoru ekler. Maksimum kayıt sayısını aşarsa en düşük skorlar silinir
  Future<void> saveScore(int score) async {
    final prefs = await SharedPreferences.getInstance(); //telefon belleğine bağlan
    final current = await getLeaderboard(); //mevcut listeyi al

    current.add(score); //yeni skoru listeye ekle
    current.sort((a, b) => b.compareTo(a)); // büyükten küçüğe

    // Maksimum kayıt sınırı aşılırsa liste kırpılır
    final trimmed = current.take(GameConstants.leaderboardMaxEntries).toList(); //ilk 10 skoru al, gerisini at

    await prefs.setString(GameConstants.leaderboardKey, jsonEncode(trimmed)); //listeyi string'e çevir, telefona yaz
  }

  //Tüm skorları siler (test/debug için)
  Future<void> clearLeaderboard() async {
    final prefs = await SharedPreferences.getInstance(); //telefon belleğine bağlan
    await prefs.remove(GameConstants.leaderboardKey); //'leaderboard_scores' anahtarını sil
  }

  //Oyuncunun en yüksek skoru.
  Future<int> getHighScore() async {
    final scores = await getLeaderboard(); //sıralı listeyi al
    return scores.isEmpty ? 0 : scores.first; //boşsa 0, doluysa ilk eleman en yüksek skordur
  }
}