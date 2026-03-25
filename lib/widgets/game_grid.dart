import 'package:flutter/material.dart';
import '../models/game_model.dart';
import 'grid_cell.dart';

class GameGrid extends StatelessWidget {
  final GameState gameState;

  /// Melyik sor éppen animálódjon (flip).
  final int? animatingRow;

  const GameGrid({
    super.key,
    required this.gameState,
    this.animatingRow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(GameState.maxAttempts, _buildRow),
    );
  }

  Widget _buildRow(int row) {
    final submitted    = row < gameState.attemptCount;
    final isCurrentRow = row == gameState.attemptCount && !gameState.isGameOver;
    final shouldAnim   = submitted && row == animatingRow;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(GameState.wordLength, (col) {
        return _buildCell(
          row:        row,
          col:        col,
          submitted:  submitted,
          isCurrent:  isCurrentRow,
          animate:    shouldAnim,
        );
      }),
    );
  }

  Widget _buildCell({
    required int  row,
    required int  col,
    required bool submitted,
    required bool isCurrent,
    required bool animate,
  }) {
    if (submitted) {
      final tile = gameState.submittedRows[row][col];
      return GridCell(
        key:      ValueKey('cell-$row-$col-${tile.state}'),
        letter:   tile.letter,
        state:    tile.state,
        animate:  animate,
        colIndex: col,
      );
    }

    if (isCurrent && col < gameState.currentInput.length) {
      return GridCell(
        key:    ValueKey('cur-$row-$col'),
        letter: gameState.currentInput[col],
        state:  LetterState.filled,
      );
    }

    return const GridCell(letter: '', state: LetterState.empty);
  }
}