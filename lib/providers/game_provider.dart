import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants/game_constants.dart';
import '../engine/game_engine.dart';
import '../models/block_model.dart';
import '../services/score_service.dart';

enum GameState { idle, playing, gameOver }

class GameProvider extends ChangeNotifier {
  //Bağımlılıklar
  final GameEngine _engine = GameEngine();
  final ScoreService _scoreService = ScoreService.instance;

  //State
  GameState _gameState = GameState.idle;
  int _totalScore = 0;
  int _wrongSelectionCount = 0;
  List<({int row, int col})> _currentSelection = [];
  List<int> _leaderboard = [];
  Timer? _dropTimer; //her n saniyede yeni blok düşer 
  Timer? _stepTimer;  //blok aşağı kaydırma 
  static const int _fallingStepMs = 250;
  int _currentDropInterval = GameConstants.initialDropIntervalSec;

  //_lastMoveResult 1500ms sonra null'a alınır
  MoveResult? _lastMoveResult;

  //_shuffleUseCount ve _targetChangeUseCount her startGame'de sıfırlanır
  int _shuffleUseCount = 0;
  int _targetChangeUseCount = 0;

  //Getter'lar
  GameState get gameState => _gameState;
  int get totalScore => _totalScore;
  int get wrongSelectionCount => _wrongSelectionCount;
  int get targetNumber => _engine.targetNumber;
  List<int> get leaderboard => List.unmodifiable(_leaderboard);
  MoveResult? get lastMoveResult => _lastMoveResult;
  int get currentDropInterval => _currentDropInterval;

  //_currentSelection ile işaretlenmiş grid kopyası döner
  List<List<Block?>> get grid =>
      _engine.gridWithSelection(_currentSelection);

  int get selectionCount => _currentSelection.length;

  //seçim sayısı minBlockSelection'a ulaştığında true olur
  bool get isSelectionSubmittable =>
      _currentSelection.length >= GameConstants.minBlockSelection;


  //Karıştırma Getter'ları

  //freeShuffleCount'tan _shuffleUseCount çıkarılarak kalan ücretsiz hak hesaplanır
  int get freeShufflesRemaining =>
      (GameConstants.freeShuffleCount - _shuffleUseCount)
          .clamp(0, GameConstants.freeShuffleCount);

  //ücretsiz hak bittiyse ücretli kullanım sırasına göre artan ceza döner, kalmışsa 0 döner
  int get shufflePenalty {
    if (_shuffleUseCount < GameConstants.freeShuffleCount) return 0;
    final paidUseNumber = _shuffleUseCount - GameConstants.freeShuffleCount + 1;
    return GameConstants.shufflePenaltyBase +
        (paidUseNumber - 1) * GameConstants.shufflePenaltyIncrement;
  }

  //Hedef Değiştirme Getter'ları

  //freeTargetChangeCount'tan _targetChangeUseCount çıkarılarak kalan ücretsiz hak hesaplanır
  int get freeTargetChangesRemaining =>
      (GameConstants.freeTargetChangeCount - _targetChangeUseCount)
          .clamp(0, GameConstants.freeTargetChangeCount);

  //ücretsiz hak bittiyse ücretli kullanım sırasına göre artan ceza döner, kalmışsa 0 döner
  int get targetChangePenalty {
    if (_targetChangeUseCount < GameConstants.freeTargetChangeCount) return 0;
    final paidUseNumber =
        _targetChangeUseCount - GameConstants.freeTargetChangeCount + 1;
    return GameConstants.targetChangePenaltyBase +
        (paidUseNumber - 1) * GameConstants.targetChangePenaltyIncrement;
  }

  //Oyun Kontrolü

  //varsa önceki timer'lar iptal edilir, engine ve tüm sayaçlar başlangıç değerlerine sıfırlanır
  Future<void> startGame() async {
    _dropTimer?.cancel();//önce süre kurulmuşsa iptal eder
    _stepTimer?.cancel();
    _engine.reset();//ayarlar sıfırlanıp grid başlatılır
    _totalScore = 0;
    _wrongSelectionCount = 0;
    _currentSelection = [];
    _lastMoveResult = null;
    _gameState = GameState.playing;
    _currentDropInterval = GameConstants.initialDropIntervalSec;
    _shuffleUseCount = 0;
    _targetChangeUseCount = 0;
    _startDropTimer();

    await _loadLeaderboard();
    notifyListeners();
  }

  Future<void> restartGame() => startGame();

  //Blok Seçimi

  //engine.trySelectBlock null dönerse geçersiz seçim, _currentSelection güncellenmez
  void onBlockTap(int row, int col) {
    if (_gameState != GameState.playing) return;

    final updated = _engine.trySelectBlock(
      row: row,
      col: col,
      currentSelection: _currentSelection,
    );

    if (updated != null) {
      _currentSelection = updated;
      notifyListeners();
    }
  }

  void clearSelection() {
    _currentSelection = [];
    notifyListeners();
  }

  //Hamle Onaylama

  //engine'den gelen result'a göre _totalScore ya artar ya da _wrongSelectionCount artar
  Future<void> submitSelection() async {
    if (_gameState != GameState.playing) return;
    if (!isSelectionSubmittable) return;

    final result = _engine.submitSelection(_currentSelection);
    _lastMoveResult = result.result;

    if (result.result == MoveResult.success) {
      _currentSelection = []; //seçim yalnızca başarılı hamlede temizlenir
      _totalScore += result.pointsEarned;
      //_totalScore değiştiyse yeni interval hesaplanır ve gerekirse timer yeniden kurulur
      _updateDropSpeed();
    } else if (result.result == MoveResult.wrongSelection) {
      _currentSelection = [];
      _wrongSelectionCount++;
      //sayaç eşik değerine ulaşınca her sütuna bir blok eklenir ve sayaç sıfırlanır
      if (_wrongSelectionCount >= GameConstants.wrongSelectionPenaltyThreshold) {
        _applyPenalty(); //eşik değerine ulaşınca çağırılır
      }
    }

    if (_engine.isGameOver()) {
      await _endGame();
    } else {
      notifyListeners();
    }

    //1500ms sonra _lastMoveResult null'a alınır ve UI rengi varsayılana döner
    Future.delayed(const Duration(milliseconds: 1500), () {
      _lastMoveResult = null;
      notifyListeners();
    });
  }

  //Karıştırma

  //ücretsiz hak kalmamışsa _totalScore'dan ceza düşülür, _shuffleUseCount bir artırılır
  void shuffle() {
    if (_gameState != GameState.playing) return;
    final penalty = shufflePenalty;
    _engine.shuffleGrid();
    _currentSelection = [];//seçimi sıfırla
    _shuffleUseCount++;  //kaç hak kullanıldığı
    if (penalty > 0) {
      _totalScore -= penalty;
    }
    notifyListeners();  //uıa değişikliği haber et
  }

  //Hedef Sayı Değiştirme

  //ücretsiz hak kalmamışsa _totalScore'dan ceza düşülür, _targetChangeUseCount bir artırılır
  void changeTarget() {
    if (_gameState != GameState.playing) return;
    final penalty = targetChangePenalty;
    _engine.changeTargetNumber();
    _currentSelection = [];
    _targetChangeUseCount++;
    if (penalty > 0) {
      _totalScore -= penalty;
    }
    notifyListeners();
  }

  //Ceza Mekaniği

  //engine.applyPenalty çağrılır, ardından _wrongSelectionCount sıfırlanır
  void _applyPenalty() {
    _engine.applyPenalty();
    _wrongSelectionCount = 0;
  }

  //Timer

  //_dropTimer her _currentDropInterval saniyede _onTimerTick'i tetikler
  void _startDropTimer() {
    _dropTimer?.cancel(); //eski timer varsa durdur (hız değişirse yeniden kurulur)
    _dropTimer = Timer.periodic(
      Duration(seconds: _currentDropInterval),
      (_) => _onTimerTick(),
    );
  }

  //önceki blok hala düşüyorsa yeni blok başlatılmaz
  void _onTimerTick() {
    if (_gameState != GameState.playing) return;
    if (_engine.isFallingBlockActive) return;

    final canDrop = _engine.startFallingBlock();
    if (!canDrop) {
      _endGame();
      return;
    }
    _startStepTimer();//adım adım düşür
    notifyListeners();//ekranı güncelle
  }

  //_stepTimer her _fallingStepMs milisaniyede _onStepTick'i tetikler
  void _startStepTimer() {
    _stepTimer?.cancel();//eski timer varsa durdur 
    _stepTimer = Timer.periodic(
      const Duration(milliseconds: _fallingStepMs),
      (_) => _onStepTick(),
    );
  }

  //stillFalling false olunca _stepTimer iptal edilir, grid doluysa oyun bitirilir
  void _onStepTick() {
    if (_gameState != GameState.playing) {
      _stepTimer?.cancel();
      return;
    }

    final stillFalling = _engine.stepFallingBlock();
    notifyListeners();

    if (!stillFalling) {
      _stepTimer?.cancel();
      if (_engine.isGameOver()) {
        _endGame();
      }
    }
  }

  //score ~/ speedIncreaseStep ile reduction hesaplanır, initialDropIntervalSec'den çıkarılır
  void _updateDropSpeed() {
    final newInterval = _calculateDropInterval(_totalScore);
    if (newInterval != _currentDropInterval) {
      _currentDropInterval = newInterval;
      _startDropTimer(); //interval değişti, timer yeniden kurulur
    }
  }

  int _calculateDropInterval(int score) {
    final reduction = score ~/ GameConstants.speedIncreaseStep; // süre azalmayı hesaplar
    final interval = GameConstants.initialDropIntervalSec - reduction;  //başlangıçtan hesaplanan azalma çıkarılıyor
    //Clamp, bir sayının belirlenen alt ve üst sınırlar dışına çıkmasını
    // engelleyerek o sayıyı güvenli bir aralıkta sabitler
    return interval.clamp( //değeri min ve max değer arası tutar
      GameConstants.minDropIntervalSec,
      GameConstants.initialDropIntervalSec,
    );
  }

  //Oyun Sonu

  //_dropTimer ve _stepTimer durdurulur, skor kaydedilir ve gameState gameOver'a alınır
  Future<void> _endGame() async {
    _dropTimer?.cancel();// timer durdur
    _stepTimer?.cancel();// timer durdur
    _gameState = GameState.gameOver;
    await _scoreService.saveScore(_totalScore); // önce kaydet
    await _loadLeaderboard(); // sonra yükle
    notifyListeners(); // ekranı güncelle
  }

  //Leaderboard

  Future<void> _loadLeaderboard() async {
    _leaderboard = await _scoreService.getLeaderboard();
  }

  Future<void> loadLeaderboard() async {
    await _loadLeaderboard();
    notifyListeners();
  }

  void resetToIdle() {
    _dropTimer?.cancel();
    _stepTimer?.cancel();
    _gameState = GameState.idle;
    notifyListeners();
  }

  //Temizlik

  @override
  void dispose() {
    _dropTimer?.cancel();
    _stepTimer?.cancel();
    super.dispose();
  }
}
