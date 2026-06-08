import 'package:flutter/material.dart';

import '../../core/analytics/analytics_service.dart';
import '../../core/audio/audio_service.dart';
import '../../core/engine/game_play_state.dart';
import '../../core/economy/wallet.dart';
import '../../core/economy/wallet_service.dart';
import '../../core/gameplay/level_manager.dart';
import '../../core/reward/level_reward_calculator.dart';
import '../../core/reward/reward_service.dart';
import '../../core/storage/local_storage.dart';
import '../../core/storage/progress_storage.dart';
import '../../core/ui/level_result_dialog.dart';
import '../../games/demo/demo_game_controller.dart';
import '../../games/demo/demo_move.dart';
import '../../games/demo/demo_state.dart';

class HomePage extends StatefulWidget {
  final AnalyticsService analytics;
  final AudioService audio;
  final LocalStorage storage;
  final WalletService walletService;
  final RewardService rewardService;
  final LevelRewardCalculator levelRewardCalculator;

  const HomePage({
    super.key,
    required this.analytics,
    required this.audio,
    required this.storage,
    required this.walletService,
    required this.rewardService,
    required this.levelRewardCalculator,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final ProgressStorage _progressStorage;
  late final LevelManager _levelManager;
  DemoGameController _controller = DemoGameController();
  Wallet _wallet = const Wallet();
  DemoState? _state;
  String _status = 'Ready';

  @override
  void initState() {
    super.initState();
    _progressStorage = ProgressStorage(widget.storage);
    _levelManager = LevelManager(
      levels: DemoGameController.levels,
      progressStorage: _progressStorage,
    );
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    await _levelManager.load();
    final wallet = await widget.walletService.readWallet();
    if (!mounted) {
      return;
    }
    setState(() {
      _controller = DemoGameController(level: _levelManager.currentLevel);
      _wallet = wallet;
    });
  }

  Future<void> _playDemo() async {
    await _ensureProgressLoaded();
    _startCurrentLevel();
    await widget.audio.playSfx('tap');
  }

  void _startCurrentLevel() {
    _controller = DemoGameController(level: _levelManager.currentLevel);
    final state = _controller.start();
    widget.analytics.logEvent('level_start', {
      'gameId': 'demo',
      'level': _levelManager.currentLevelNumber,
    });
    setState(() {
      _state = state;
      _status = 'Playing';
    });
  }

  Future<void> _addPoint() async {
    final result = _controller.handleMove(const DemoMove.add(1));
    await widget.audio.playSfx(result.isWin ? 'win' : 'tap');
    if (result.isWin) {
      widget.analytics.logEvent('level_complete', {
        'gameId': 'demo',
        'level': _levelManager.currentLevelNumber,
      });
      final rewards = widget.levelRewardCalculator.calculate(
        _levelManager.currentLevel,
      );
      await widget.rewardService.grantAll(rewards);
      await _levelManager.completeCurrentLevel();
      _wallet = await widget.walletService.readWallet();
    }
    setState(() {
      _state = result.state;
      _status = result.isWin ? 'Win' : 'Playing';
    });

    if (result.isWin && mounted) {
      await _showResultDialog(GamePlayState.win, result.score);
    }
  }

  void _restart() {
    setState(() {
      _state = _controller.restart();
      _status = 'Playing';
    });
  }

  void _togglePause() {
    setState(() {
      if (_controller.playState == GamePlayState.paused) {
        _controller.resume();
        _status = 'Playing';
      } else if (_controller.playState == GamePlayState.playing) {
        _controller.pause();
        _status = 'Paused';
      }
    });
  }

  Future<void> _ensureProgressLoaded() async {
    if (!_levelManager.isLoaded) {
      await _levelManager.load();
    }
  }

  Future<void> _showResultDialog(GamePlayState result, int score) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return LevelResultDialog(
          result: result,
          score: score,
          onNext: () {
            Navigator.of(dialogContext).pop();
            _prepareNextLevel();
          },
          onRestart: () {
            Navigator.of(dialogContext).pop();
            _restart();
          },
        );
      },
    );
  }

  void _prepareNextLevel() {
    _startCurrentLevel();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final canPauseOrResume =
        state != null &&
        (_controller.playState == GamePlayState.playing ||
            _controller.playState == GamePlayState.paused);
    final pauseLabel = _controller.playState == GamePlayState.paused
        ? 'Resume'
        : 'Pause';

    return Scaffold(
      appBar: AppBar(title: const Text('Core Game')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Reusable Game Core',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              Text('Status: $_status', textAlign: TextAlign.center),
              Text('Coins: ${_wallet.coin}', textAlign: TextAlign.center),
              Text(
                'Level: ${_levelManager.isLoaded ? _levelManager.currentLevelNumber : 1}',
                textAlign: TextAlign.center,
              ),
              if (state != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Score: ${state.score}/${state.targetScore} | Moves: ${state.moves}',
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _playDemo,
                child: const Text('Play Demo'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: state == null || !_controller.isPlaying
                    ? null
                    : _addPoint,
                child: const Text('+1 Point'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: canPauseOrResume ? _togglePause : null,
                child: Text(pauseLabel),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: state == null ? null : _restart,
                child: const Text('Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
