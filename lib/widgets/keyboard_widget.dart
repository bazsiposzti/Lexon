import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';

class KeyboardWidget extends StatelessWidget {
  final Map<String, LetterState> keyStates;
  final void Function(String) onKey;
  final bool disabled;

  const KeyboardWidget({
    super.key,
    required this.keyStates,
    required this.onKey,
    this.disabled = false,
  });

  static const List<List<String>> _rows = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['ENT', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '⌫'],
  ];

  Color _keyBg(String key) {
    if (key == 'ENT' || key == '⌫') return AppColors.accent;
    final s = keyStates[key] ?? LetterState.empty;
    switch (s) {
      case LetterState.correct: return AppColors.keyCorrect;
      case LetterState.present: return AppColors.keyPresent;
      case LetterState.absent:  return AppColors.keyAbsent;
      default:                  return AppColors.keyDefault;
    }
  }

  Color _keyGlow(String key) {
    final s = keyStates[key] ?? LetterState.empty;
    if (s == LetterState.correct) return AppColors.correctGlow;
    if (s == LetterState.present) return AppColors.presentGlow;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _rows.map(_buildRow).toList(),
      ),
    );
  }

  Widget _buildRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: keys.map(_buildKey).toList(),
      ),
    );
  }

  Widget _buildKey(String key) {
    final isWide   = key.length > 1;
    final glow     = _keyGlow(key);
    final bg       = _keyBg(key);
    final isAbsent = !isWide &&
        (keyStates[key] ?? LetterState.empty) == LetterState.absent;

    return GestureDetector(
      onTap: disabled ? null : () => onKey(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width:  isWide ? 52 : 36,
        height: 50,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isAbsent
                ? AppColors.borderEmpty.withOpacity(0.3)
                : glow != Colors.transparent
                    ? glow.withOpacity(0.7)
                    : AppColors.borderEmpty,
            width: 1.5,
          ),
          boxShadow: glow != Colors.transparent
              ? [BoxShadow(color: glow, blurRadius: 10, spreadRadius: 1)]
              : null,
        ),
        child: Center(
          child: Text(
            key,
            style: TextStyle(
              color: isAbsent
                  ? AppColors.textMuted.withOpacity(0.35)
                  : AppColors.textPrimary,
              fontSize:   isWide ? 11 : 15,
              fontWeight: isAbsent ? FontWeight.w400 : FontWeight.bold,
              letterSpacing: isWide ? 0 : 1,
              decoration: isAbsent ? TextDecoration.lineThrough : null,
              decorationColor: AppColors.textMuted.withOpacity(0.4),
              decorationThickness: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}