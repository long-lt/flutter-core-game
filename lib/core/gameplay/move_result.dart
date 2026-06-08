class MoveResult<TState> {
  final bool accepted;
  final TState state;
  final int score;
  final bool isWin;
  final bool isLose;
  final String? reason;

  const MoveResult({
    required this.accepted,
    required this.state,
    required this.score,
    required this.isWin,
    required this.isLose,
    this.reason,
  });
}
