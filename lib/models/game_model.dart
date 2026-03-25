import 'dart:math';
import '../data/word_list.dart';
import '../data/valid_words.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum LetterState {
  /// Üres cella
  empty,
  /// Betű beírva, de még nem megerősített sor
  filled,
  /// Nincs a szóban
  absent,
  /// Benne van, de rossz helyen
  present,
  /// Helyes pozícióban
  correct,
}

enum GameStatus { playing, won, lost }

// ─── Tile model ───────────────────────────────────────────────────────────────

class Tile {
  final String letter;
  final LetterState state;
  const Tile({required this.letter, required this.state});

  Tile copyWith({String? letter, LetterState? state}) =>
      Tile(letter: letter ?? this.letter, state: state ?? this.state);
}

// ─── Game state ───────────────────────────────────────────────────────────────

class GameState {
  static const int maxAttempts = 6;
  static const int wordLength   = 5;

  final String targetWord;

  /// Lezárt sorok (már értékelt tippek)
  final List<List<Tile>> submittedRows;

  /// Aktuális sor betűi (még nem leadott)
  final List<String> currentInput;

  /// Billentyűzet állapotok
  final Map<String, LetterState> keyStates;

  final GameStatus status;
  final String message;

  const GameState({
    required this.targetWord,
    required this.submittedRows,
    required this.currentInput,
    required this.keyStates,
    required this.status,
    this.message = '',
  });

  factory GameState.initial() {
    final word = wordList[Random().nextInt(wordList.length)];
    return GameState(
      targetWord: word,
      submittedRows: [],
      currentInput: [],
      keyStates: {},
      status: GameStatus.playing,
    );
  }

  int get attemptCount => submittedRows.length;
  bool get isGameOver  => status != GameStatus.playing;

  // ─── Input mutations ────────────────────────────────────────────────────────

  GameState addLetter(String letter) {
    if (isGameOver || currentInput.length >= wordLength) return this;
    return _copy(currentInput: [...currentInput, letter], message: '');
  }

  GameState deleteLetter() {
    if (currentInput.isEmpty) return this;
    return _copy(
      currentInput: currentInput.sublist(0, currentInput.length - 1),
      message: '',
    );
  }

  /// Visszaadja az új állapotot tipp leadás után.
  /// Ha [tooShort] igaz, az üzenet jelzi a hiányzó betűt.
  GameState submitGuess() {
    if (currentInput.length < wordLength) {
      return _copy(
        message: '⚠  Még ${wordLength - currentInput.length} betű hiányzik',
      );
    }

    final guess = currentInput.join();

    if (!validWords.contains(guess) && !wordList.contains(guess)) {
      return _copy(message: '⚠  Nem ismert szó: $guess');
    }
    final tiles = _evaluate(guess);

    // Frissített billentyűzet állapot
    final newKeyStates = Map<String, LetterState>.from(keyStates);
    for (int i = 0; i < wordLength; i++) {
      final letter = currentInput[i];
      final s      = tiles[i].state;
      final prev   = newKeyStates[letter] ?? LetterState.empty;
      if (s == LetterState.correct) {
        newKeyStates[letter] = LetterState.correct;
      } else if (s == LetterState.present && prev != LetterState.correct) {
        newKeyStates[letter] = LetterState.present;
      } else if (s == LetterState.absent &&
          prev != LetterState.correct &&
          prev != LetterState.present) {
        newKeyStates[letter] = LetterState.absent;
      }
    }

    final newRows = [...submittedRows, tiles];
    final won     = guess == targetWord;
    final lost    = !won && newRows.length >= maxAttempts;
    final status  = won
        ? GameStatus.won
        : lost
            ? GameStatus.lost
            : GameStatus.playing;

    return GameState(
      targetWord:    targetWord,
      submittedRows: newRows,
      currentInput:  [],
      keyStates:     newKeyStates,
      status:        status,
      message: won
          ? '✦  Zseniális! A szó: $targetWord'
          : lost
              ? '✖  A szó: $targetWord'
              : '',
    );
  }

  // ─── Private helpers ────────────────────────────────────────────────────────

  List<Tile> _evaluate(String guess) {
    final states   = List.filled(wordLength, LetterState.absent);
    final target   = targetWord.split('');
    final guessArr = guess.split('');

    // 1. pass – pontos egyezések
    for (int i = 0; i < wordLength; i++) {
      if (guessArr[i] == target[i]) {
        states[i]   = LetterState.correct;
        target[i]   = '\x00';
        guessArr[i] = '\x01';
      }
    }

    // 2. pass – megvan, de rossz pozícióban
    for (int i = 0; i < wordLength; i++) {
      if (guessArr[i] == '\x01') continue;
      final idx = target.indexOf(guessArr[i]);
      if (idx != -1) {
        states[i]   = LetterState.present;
        target[idx] = '\x00';
      }
    }

    return List.generate(
      wordLength,
      (i) => Tile(letter: guess[i], state: states[i]),
    );
  }

  GameState _copy({
    List<List<Tile>>?       submittedRows,
    List<String>?           currentInput,
    Map<String, LetterState>? keyStates,
    GameStatus?             status,
    String?                 message,
  }) =>
      GameState(
        targetWord:    targetWord,
        submittedRows: submittedRows ?? this.submittedRows,
        currentInput:  currentInput  ?? this.currentInput,
        keyStates:     keyStates     ?? this.keyStates,
        status:        status        ?? this.status,
        message:       message       ?? this.message,
      );
}