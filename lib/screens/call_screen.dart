import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models.dart';
import '../services/api.dart';
import '../services/real_api.dart';
import '../state.dart';
import '../theme.dart';

class CallScreen extends ConsumerStatefulWidget {
  final CallArgs args;
  const CallScreen({super.key, required this.args});
  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  RtcEngine? _engine;
  Timer? _tick, _hb;
  int sec = 0;
  int? remoteUid, liveCoins;
  bool muted = false, speaker = false, joined = false, finishing = false;
  String status = 'Connecting…';
  String channel = '';
  String lastAgoraErr = '';

  CallArgs get a => widget.args;
  bool get mock => a.callId == 'mock';
  RealApi get api => ref.read(apiProvider) as RealApi;

  @override
  void initState() {
    super.initState();
    speaker = a.video;
    if (mock) {
      status = 'Demo call';
      _startTimer();
    } else {
      _boot();
    }
  }

  void _startTimer() {
    if (_tick?.isActive ?? false) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => sec++);
    });
  }

  Future<void> _boot() async {
    try {
      final perms = await [Permission.microphone, if (a.video) Permission.camera].request();
      if (perms.values.any((s) => !s.isGranted)) throw ApiError('Microphone and camera permission is needed for calls.');
      if (!a.asHost) {
        if (mounted) setState(() => status = 'Ringing…');
        while (true) {
          await Future.delayed(const Duration(seconds: 2));
          if (!mounted || finishing) return;
          final s = await api.callStatus(a.callId);
          if (s['status'] == 'active') break;
          if (s['status'] != 'ringing') {
            throw ApiError(s['status'] == 'declined' ? 'The host declined the call.' : 'No answer. Try again later.');
          }
        }
      }
      final info = await api.callToken(a.callId);
      await _join(info);
    } catch (e) {
      var m = e is ApiError ? e.message : 'Could not start the call: $e';
      if (m == 'Call is not active') m = 'The other person could not connect. Please try again.';
      _finish(m);
    }
  }

  Future<RtcEngine> _makeEngine(String appId) async {
    for (var i = 0; i < 3; i++) {
      final e = createAgoraRtcEngine();
      try {
        await e.initialize(RtcEngineContext(appId: appId, channelProfile: ChannelProfileType.channelProfileCommunication));
        await Future.delayed(const Duration(milliseconds: 400));
        await e.getVersion(); // throws if the native engine did not start
        return e;
      } catch (_) {
        try { await e.release(); } catch (_) {}
        await Future.delayed(const Duration(milliseconds: 600));
      }
    }
    throw ApiError('Voice engine could not start. Close the app fully, open it again and retry.');
  }

  Future<void> _join(Map<String, dynamic> info) async {
    var stage = 'create engine';
    try {
      channel = info['channel'] as String;
      try { await _engine?.release(); } catch (_) {}
      _engine = null;
      final appId = (info['appId'] as String).trim();
      final token = (info['token'] as String).trim();
      if (appId.length != 32) {
        throw ApiError('The Agora App ID saved on the server looks wrong (${appId.length} characters, it must be 32). Fix AGORA_APP_ID in Render.');
      }
      stage = 'initialize';
      final e = await _makeEngine(appId);
      _engine = e;
      stage = 'event handler';
      e.registerEventHandler(RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection c, int elapsed) {
          if (mounted) setState(() { joined = true; status = 'Waiting for the other person…'; });
          // Speaker route can only be set after the join is complete.
          () async {
            try { await e.setEnableSpeakerphone(a.video); } catch (_) {}
          }();
        },
        onUserJoined: (RtcConnection c, int uid, int elapsed) {
          if (mounted) setState(() { remoteUid = uid; status = 'Connected'; });
          _startTimer();
        },
        onUserOffline: (RtcConnection c, int uid, UserOfflineReasonType reason) {
          _finish('Call ended');
        },
        onError: (ErrorCodeType err, String msg) {
          lastAgoraErr = '${err.name} $msg';
          debugPrint('Agora error $err $msg');
        },
        onConnectionStateChanged: (RtcConnection c, ConnectionStateType st, ConnectionChangedReasonType reason) {
          if (st == ConnectionStateType.connectionStateFailed) {
            _finish('Agora connection failed: ${reason.name}');
          }
        },
      ));
      stage = 'enable audio';
      try { await e.enableAudio(); } catch (_) {}
      if (a.video) {
        stage = 'enable video';
        await e.enableVideo();
        try { await e.startPreview(); } catch (_) {}
      }
      stage = 'join channel';
      await e.joinChannel(
        token: token,
        channelId: channel,
        uid: info['uid'] as int,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishMicrophoneTrack: true,
          publishCameraTrack: a.video,
          autoSubscribeAudio: true,
          autoSubscribeVideo: a.video,
        ),
      );
      _hb = Timer.periodic(const Duration(seconds: 8), (_) => _beat());
    } catch (err) {
      if (err is ApiError) rethrow;
      final extra = lastAgoraErr.isEmpty ? '' : ' | $lastAgoraErr';
      final idInfo = ' | appId ${(info['appId'] as String).trim().length} chars';
      throw ApiError('Call setup failed at "$stage": $err$extra$idInfo');
    }
  }

  Future<void> _beat() async {
    try {
      final r = await api.heartbeat(a.callId);
      if (r['coins'] != null && mounted) setState(() => liveCoins = (r['coins'] as num).toInt());
      if (r['status'] != 'active') _finish(r['endReason'] == 'low_balance' ? 'You ran out of coins. Call ended.' : 'Call ended');
    } catch (_) {}
  }

  Future<void> _finish(String msg) async {
    if (finishing) return;
    finishing = true;
    _tick?.cancel();
    _hb?.cancel();
    if (mock) {
      final x = ref.read(apiProvider);
      if (x is MockApi) x.finishMock(a, sec);
    } else {
      try { await api.endCall(a.callId); } catch (_) {}
      try {
        await _engine?.leaveChannel();
        await _engine?.release();
      } catch (_) {}
      _engine = null;
    }
    if (!mounted) return;
    if (msg.isNotEmpty) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    context.pop();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _hb?.cancel();
    if (!finishing) {
      _engine?.leaveChannel();
      _engine?.release();
    }
    super.dispose();
  }

  String get clock => '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final e = _engine;
    final showVideo = a.video && e != null && joined && remoteUid != null;
    Widget ctl(IconData i, bool on, VoidCallback f) =>
        RoundBtn(icon: i, bg: on ? Colors.white : Colors.white.withOpacity(.16), fg: on ? C.navy : Colors.white, size: 60, onTap: f);
    final controls = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      ctl(muted ? Icons.mic_off_rounded : Icons.mic_rounded, muted, () {
        setState(() => muted = !muted);
        _engine?.muteLocalAudioStream(muted);
      }),
      const SizedBox(width: 20),
      RoundBtn(icon: Icons.call_end_rounded, bg: C.red, fg: Colors.white, size: 72, onTap: () => _finish('')),
      const SizedBox(width: 20),
      ctl(Icons.volume_up_rounded, speaker, () {
        setState(() => speaker = !speaker);
        _engine?.setEnableSpeakerphone(speaker);
      }),
      if (a.video) ...[
        const SizedBox(width: 20),
        ctl(Icons.cameraswitch_rounded, false, () => _engine?.switchCamera()),
      ],
    ]);
    final info = Column(mainAxisSize: MainAxisSize.min, children: [
      Text(a.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(remoteUid == null ? status : clock, style: const TextStyle(color: Color(0xFFBFD0FF))),
      if (!a.asHost && liveCoins != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text('$liveCoins coins left', style: const TextStyle(color: Color(0xFFFDE68A), fontWeight: FontWeight.w600, fontSize: 12)),
        ),
    ]);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: showVideo
            ? Stack(children: [
                Positioned.fill(
                  child: AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: e!,
                      canvas: VideoCanvas(uid: remoteUid),
                      connection: RtcConnection(channelId: channel),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 16,
                  width: 100,
                  height: 140,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AgoraVideoView(controller: VideoViewController(rtcEngine: e!, canvas: VideoCanvas(uid: 0))),
                  ),
                ),
                Positioned(top: 54, left: 16, child: info),
                Positioned(bottom: 40, left: 0, right: 0, child: controls),
              ])
            : Container(
                decoration: const BoxDecoration(gradient: RadialGradient(center: Alignment(0, -.4), radius: 1, colors: [C.blue, C.navy])),
                child: SafeArea(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    PulseAvatar(name: a.name),
                    const SizedBox(height: 14),
                    info,
                    const SizedBox(height: 46),
                    controls,
                  ]),
                ),
              ),
      ),
    );
  }
}
