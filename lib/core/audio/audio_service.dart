abstract class AudioService {
  Future<void> playSfx(String id);
  Future<void> playBgm(String id);
  Future<void> stopBgm();
}

class MemoryAudioService implements AudioService {
  final List<String> playedSfx = <String>[];
  String? currentBgm;

  @override
  Future<void> playSfx(String id) async {
    playedSfx.add(id);
  }

  @override
  Future<void> playBgm(String id) async {
    currentBgm = id;
  }

  @override
  Future<void> stopBgm() async {
    currentBgm = null;
  }
}
