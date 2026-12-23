import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:video_player/video_player.dart';

/// The worker takes 20 seconds to 2 minutes.
const minSeconds = 20;
const maxSeconds = 120;

/// Records the intro live with the front camera. The two words stay on screen; then a look back and Send.
/// ponytail: leaving the app mid-recording loses that take. Handle the lifecycle if phones show a frozen preview.
class RecordScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  CameraController? _camera;
  String? _problem;

  /// Kept for "Record again": same words, same daily count. Dropped after a failed send, which may be late.
  ({String videoId, List<String> words})? _take;
  bool _sendFailed = false;
  String? _uploaded; // the take whose file is already on the server

  Timer? _tick;
  int _seconds = 0;
  XFile? _file;
  VideoPlayerController? _preview;
  double? _sent; // upload progress while sending

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('NoCamera', null);
      final camera = CameraController(
        cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cameras.first),
        ResolutionPreset.high, // 720p
        fps: 30,
        videoBitrate: 2500000,
      );
      try {
        await camera.initialize();
      } on Object {
        await camera.dispose();
        rethrow;
      }
      if (!mounted) return await camera.dispose();
      setState(() => _camera = camera);
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(
        () => _problem = error.code.contains('Access')
            ? 'OneLove needs your camera and microphone to record. You can allow them in your phone’s settings.'
            : 'The camera didn’t start. Close other apps that use it and try again.',
      );
    }
  }

  Future<void> _record() async {
    final messenger = ScaffoldMessenger.of(context);
    await attempt(context, () async {
      if (_sendFailed) _take = null;
      _sendFailed = false;
      try {
        _take ??= await ref.read(apiProvider).startRecording();
      } on PostgrestException catch (error) {
        if (error.code != '54000') rethrow;
        messenger.showSnackBar(
          const SnackBar(content: Text('That’s all the recordings for today. Try again tomorrow.')),
        );
        return;
      }
      await _camera!.startVideoRecording();
      setState(() => _seconds = 0);
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
        if (_seconds >= maxSeconds) unawaited(_stop());
      });
    });
  }

  Future<void> _stop() async {
    final tick = _tick;
    if (tick == null) return;
    tick.cancel();
    setState(() => _tick = null);
    await attempt(context, () async {
      final file = await _camera!.stopVideoRecording();
      final preview = VideoPlayerController.file(File(file.path));
      await preview.initialize();
      await preview.setLooping(true);
      await preview.play();
      if (!mounted) return await preview.dispose();
      setState(() {
        _file = file;
        _preview = preview;
      });
    });
  }

  Future<void> _send() async {
    final (take, file) = (_take!, _file!);
    final api = ref.read(apiProvider);
    final onboarding = ref.read(onboardingProvider.notifier);
    setState(() => _sent = 0);
    final sent = await attempt(context, () async {
      if (_uploaded != take.videoId) {
        await api.uploadRecording(
          take.videoId,
          file,
          onProgress: (done) => mounted ? setState(() => _sent = done) : null,
        );
        _uploaded = take.videoId;
      }
      await onboarding.finishRecording(take.videoId);
      return true;
    });
    if (!mounted) return;
    if (sent == null) {
      setState(() {
        _sent = null;
        _sendFailed = true;
      });
      return;
    }
    ref.invalidate(myVideosProvider);
    Navigator.pop(context);
  }

  /// The take stays on this phone only until it's sent or redone.
  void _discard() {
    unawaited(_preview?.dispose());
    _preview = null;
    final path = _file?.path;
    _file = null;
    if (path == null) return;
    try {
      File(path).deleteSync();
    } on FileSystemException {
      // Already gone; the system clears the app's cache anyway.
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    unawaited(_camera?.dispose());
    _discard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (camera, preview, words) = (_camera, _preview, _take?.words);
    final recording = _tick != null;
    final text = Theme.of(context).textTheme;

    return PopScope(
      canPop: _sent == null,
      child: Scaffold(
        appBar: AppBar(title: const Text('Your video')),
        body: SafeArea(
          child: switch (_problem) {
            final problem? => Message(title: 'No camera', text: problem),
            _ when camera == null => const Center(child: CircularProgressIndicator()),
            _ => Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                spacing: 16,
                children: [
                  if (words == null || preview != null && !recording)
                    Text(
                      words == null
                          ? 'Press Record to get your two words. Say both of them in your video.'
                          : 'Did you say both words? Then send it.',
                      textAlign: TextAlign.center,
                    ),
                  if (words != null)
                    Wrap(
                      spacing: 12,
                      alignment: WrapAlignment.center,
                      children: [for (final word in words) StickerTag(word, color: OLColors.lime, size: 28)],
                    ),
                  Expanded(
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: preview != null && !recording ? Playback(preview) : CameraPreview(camera),
                      ),
                    ),
                  ),
                  if (recording)
                    Text(
                      '${_clock(_seconds)} / ${_clock(maxSeconds)}',
                      style: text.titleLarge,
                      semanticsLabel: '$_seconds seconds recorded, up to 2 minutes',
                    ),
                  ..._controls(recording),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }

  List<Widget> _controls(bool recording) {
    if (recording) {
      final early = _seconds < minSeconds;
      return [
        StickerButton(label: early ? 'Stop in ${minSeconds - _seconds} s' : 'Stop', onPressed: early ? null : _stop),
      ];
    }
    if (_preview == null) return [StickerButton(label: 'Record', onPressed: _record)];
    if (_sent case final sent?) return [LinearProgressIndicator(value: sent), const Text('Sending…')];
    return [
      Row(
        spacing: 12,
        children: [
          Expanded(
            child: StickerButton(label: 'Record again', color: OLColors.white, onPressed: () => setState(_discard)),
          ),
          Expanded(
            child: StickerButton(label: 'Send', onPressed: _send),
          ),
        ],
      ),
    ];
  }
}

String _clock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// A looping video. Tap to pause or play.
class Playback extends StatelessWidget {
  const new(this.player, {super.key});

  final VideoPlayerController player;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Play or pause your video',
      child: GestureDetector(
        onTap: () => player.value.isPlaying ? player.pause() : player.play(),
        child: AspectRatio(aspectRatio: player.value.aspectRatio, child: VideoPlayer(player)),
      ),
    );
  }
}
