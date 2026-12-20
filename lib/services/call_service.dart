// LiveKit wiring. The server issues a short-lived token from POST /calls/{id}/accept.
// import 'package:livekit_client/livekit_client.dart';

class CallService {
  // Room? _room;

  Future<void> join({required String url, required String token, required bool video}) async {
    // _room = Room();
    // await _room!.connect(url, token);
    // await _room!.localParticipant?.setMicrophoneEnabled(true);
    // await _room!.localParticipant?.setCameraEnabled(video);
  }

  Future<void> setMuted(bool muted) async {
    // await _room?.localParticipant?.setMicrophoneEnabled(!muted);
  }

  Future<void> leave() async {
    // await _room?.disconnect();
  }
}
