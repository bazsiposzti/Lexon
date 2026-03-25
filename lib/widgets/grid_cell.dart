import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';

class GridCell extends StatefulWidget {
  final String letter;
  final LetterState state;

  /// Ha true, a cella a flip animációt játssza le (tipp leadás után).
  final bool animate;

  /// Oszlop index – az animáció eltolásához.
  final int colIndex;

  const GridCell({
    super.key,
    required this.letter,
    required this.state,
    this.animate = false,
    this.colIndex = 0,
  });

  @override
  State<GridCell> createState() => _GridCellState();
}

class _GridCellState extends State<GridCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _flipAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _flipAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);

    if (widget.animate) {
      final delay = Duration(milliseconds: widget.colIndex * 90);
      Future.delayed(delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ─── Color helpers ──────────────────────────────────────────────────────────

  Color _bgColor(LetterState s) {
    switch (s) {
      case LetterState.correct: return AppColors.correct;
      case LetterState.present: return AppColors.present;
      case LetterState.absent:  return AppColors.absent;
      default:                  return Colors.transparent;
    }
  }

  Color _borderColor(LetterState s, String letter) {
    switch (s) {
      case LetterState.correct: return AppColors.correct;
      case LetterState.present: return AppColors.present;
      case LetterState.absent:  return AppColors.borderEmpty;
      case LetterState.filled:  return AppColors.borderFilled;
      default:                  return AppColors.borderEmpty;
    }
  }

  Color _glowColor(LetterState s) {
    switch (s) {
      case LetterState.correct: return AppColors.correctGlow;
      case LetterState.present: return AppColors.presentGlow;
      default:                  return Colors.transparent;
    }
  }

  Color _textColor(LetterState s) {
    if (s == LetterState.correct || s == LetterState.present) {
      return AppColors.textOnNeon;
    }
    return AppColors.textPrimary;
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return _staticCell(widget.state, widget.letter);
    }

    return AnimatedBuilder(
      animation: _flipAnim,
      builder: (_, __) {
        final angle     = _flipAnim.value * pi;
        final showBack  = angle > pi / 2;
        final scaleY    = cos(angle).abs().clamp(0.0, 1.0);
        final dispState = showBack ? widget.state : LetterState.filled;
        final dispLet   = widget.letter;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..scale(1.0, scaleY),
          child: _staticCell(dispState, dispLet),
        );
      },
    );
  }

  Widget _staticCell(LetterState s, String letter) {
    final glow = _glowColor(s);
    return Container(
      width: 56,
      height: 56,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _bgColor(s),
        border: Border.all(
          color: _borderColor(s, letter),
          width: 2,
        ),
        boxShadow: glow != Colors.transparent
            ? [
                BoxShadow(
                  color: glow,
                  blurRadius: 14,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            color: _textColor(s),
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}