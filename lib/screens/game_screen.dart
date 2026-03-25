import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';
import '../widgets/game_grid.dart';
import '../widgets/keyboard_widget.dart';
import '../widgets/message_banner.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameState _state;
  int? _animatingRow;

  // Shake for invalid input
  late AnimationController _shakeCtrl;
  late Animation<double>   _shakeAnim;

  @override
  void initState() {
    super.initState();
    _state = GameState.initial();

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  // ─── Input handling ─────────────────────────────────────────────────────────

  void _onKey(String key) {
    if (_state.isGameOver) return;
    setState(() {
      switch (key) {
        case 'ENT':
          _handleSubmit();
          break;
        case '⌫':
          _state = _state.deleteLetter();
          break;
        default:
          _state = _state.addLetter(key);
      }
    });
  }

  void _handleSubmit() {
    final before = _state.attemptCount;
    final next   = _state.submitGuess();

    if (next.message.startsWith('⚠')) {
      // Invalid – too short → shake
      _state = next;
      _shakeCtrl.forward(from: 0);
      return;
    }

    // Valid guess
    _animatingRow = before;
    _state = next;

    // Clear animating row flag after animation
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _animatingRow = null);
    });
  }

  void _newGame() {
    setState(() {
      _state        = GameState.initial();
      _animatingRow = null;
    });
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildDivider(),
            const SizedBox(height: 12),

            // Progress indicator (e.g. "3 / 6")
            _buildAttemptPips(),
            const SizedBox(height: 16),

            // Grid with shake on bad input
            Expanded(
              child: Center(
                child: AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (_, child) {
                    final dx = sin(_shakeAnim.value * pi * 6) * 9;
                    return Transform.translate(
                      offset: Offset(dx, 0),
                      child: child,
                    );
                  },
                  child: GameGrid(
                    gameState:    _state,
                    animatingRow: _animatingRow,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Message banner
            MessageBanner(
              message: _state.message,
              status:  _state.status,
            ),

            // New-game button when game over
            if (_state.isGameOver) _buildNewGameButton(),

            const SizedBox(height: 8),

            // Keyboard
            KeyboardWidget(
              keyStates: _state.keyStates,
              onKey:     _onKey,
              disabled:  _state.isGameOver,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ─── Sub-widgets ─────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          // Left: attempt counter text
          SizedBox(
            width: 60,
            child: Text(
              '${_state.attemptCount}/${GameState.maxAttempts}',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                letterSpacing: 1,
              ),
            ),
          ),

          // Center: title
          Expanded(
            child: Center(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppColors.correct, AppColors.accentBright],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: const Text(
                  'L E X O N',
                  style: TextStyle(
                    fontSize:      26,
                    fontWeight:    FontWeight.w900,
                    letterSpacing: 8,
                    fontFamily:    'monospace',
                  ),
                ),
              ),
            ),
          ),

          // Right: refresh button
          SizedBox(
            width: 60,
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Új játék',
                icon: const Icon(Icons.autorenew_rounded,
                    color: AppColors.accentBright, size: 24),
                onPressed: _newGame,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              AppColors.borderFilled.withOpacity(0.5),
              AppColors.accentBright.withOpacity(0.4),
              AppColors.borderFilled.withOpacity(0.5),
              Colors.transparent,
            ],
          ),
        ),
      );

  Widget _buildAttemptPips() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(GameState.maxAttempts, (i) {
        Color color;
        if (i < _state.attemptCount) {
          color = AppColors.accentBright;
        } else if (i == _state.attemptCount) {
          color = AppColors.borderFilled;
        } else {
          color = AppColors.borderEmpty;
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width:  i == _state.attemptCount ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            color:        color,
            borderRadius: BorderRadius.circular(4),
            boxShadow: color == AppColors.accentBright
                ? [
                    BoxShadow(
                      color:      AppColors.accentBright.withOpacity(0.4),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildNewGameButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: GestureDetector(
        onTap: _newGame,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.correct, AppColors.accentBright],
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color:      AppColors.correctGlow,
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '▶  ÚJ JÁTÉK',
              style: TextStyle(
                color:         AppColors.textOnNeon,
                fontSize:      15,
                fontWeight:    FontWeight.w900,
                letterSpacing: 3,
                fontFamily:    'monospace',
              ),
            ),
          ),
        ),
      ),
    );
  }
}