enum GamePlayState { idle, playing, paused, win, lose }

extension GamePlayStateStatus on GamePlayState {
  bool get isTerminal =>
      this == GamePlayState.win || this == GamePlayState.lose;

  bool get canAcceptMoves => this == GamePlayState.playing;
}
