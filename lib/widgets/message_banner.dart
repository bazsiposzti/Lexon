import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../theme/app_theme.dart';

class MessageBanner extends StatelessWidget {
  final String message;
  final GameStatus status;

  const MessageBanner({
    super.key,
    required this.message,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();

    Color bg;
    Color border;
    switch (status) {
      case GameStatus.won:
        bg     = AppColors.correct.withOpacity(0.15);
        border = AppColors.correct;
        break;
      case GameStatus.lost:
        bg     = AppColors.absent;
        border = AppColors.borderFilled;
        break;
      default:
        bg     = AppColors.present.withOpacity(0.12);
        border = AppColors.present;
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: message.isEmpty ? 0 : 1,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color:      AppColors.textPrimary,
            fontSize:   14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}