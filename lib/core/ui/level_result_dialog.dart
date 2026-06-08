import 'package:flutter/material.dart';

import '../engine/game_play_state.dart';

class LevelResultDialog extends StatelessWidget {
  final GamePlayState result;
  final int score;
  final VoidCallback onNext;
  final VoidCallback onRestart;

  const LevelResultDialog({
    super.key,
    required this.result,
    required this.score,
    required this.onNext,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final isWin = result == GamePlayState.win;

    return AlertDialog(
      title: Text(isWin ? 'Level Complete' : 'Level Failed'),
      content: Text('Score: $score'),
      actions: [
        TextButton(onPressed: onRestart, child: const Text('Restart')),
        FilledButton(onPressed: onNext, child: Text(isWin ? 'Next' : 'Close')),
      ],
    );
  }
}
