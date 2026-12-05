import 'dart:async';

import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';

class CallScreen extends StatefulWidget {
  const CallScreen(this.screen, {super.key});
  final Screen screen;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool muted = false, speaker = false, selfCamera = true;
  int elapsed = 0;
  Timer? timer;

  bool get video =>
      widget.screen == Screen.video || widget.screen == Screen.groupVideo;
  bool get group => widget.screen == Screen.groupVideo;
  bool get ringing => widget.screen == Screen.ringing;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.preview) return;
    if (ringing) {
      timer ??= Timer(const Duration(seconds: 4), () {
        if (mounted) context.session.go(Screen.audio, replace: true);
      });
    } else if (!video) {
      timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => elapsed++);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> _language() async {
    final session = context.session;
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (modal) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in [
              'English',
              'Bengali',
              'Urdu',
              'Spanish',
              'Japanese',
            ])
              ListTile(
                title: Text(option),
                onTap: () => Navigator.pop(modal, option),
              ),
          ],
        ),
      ),
    );
    if (mounted && result != null) {
      session.update(() => session.language = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final who = session.contact;
    final minutes = (elapsed ~/ 60).toString().padLeft(2, '0');
    final seconds = (elapsed % 60).toString().padLeft(2, '0');
    const mist = Color(0x37ffffff);
    return ColoredBox(
      color: ink,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (group)
                Column(
                  children: [
                    Expanded(
                      flex: 373,
                      child: SizedBox.expand(
                        child: DesignImage('video-top.jpg'),
                      ),
                    ),
                    Expanded(
                      flex: 439,
                      child: SizedBox.expand(
                        child: DesignImage(
                          'video-bottom-right.jpg',
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                  ],
                )
              else
                DesignImage(
                  video
                      ? 'video-main.jpg'
                      : ringing
                      ? 'ringing.jpg'
                      : 'audio.jpg',
                  alignment: video
                      ? Alignment(.2, 0)
                      : ringing
                      ? Alignment(.1, 0)
                      : const Alignment(.02, .85),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x9a1d1d35),
                      Color(0x001d1d35),
                      Color(0xed1d1d35),
                    ],
                    stops: [0, .38, 1],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    const StatusSpace(color: Colors.white),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          glyph(
                            Icons.chevron_left,
                            'Back',
                            session.back,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 14),
                          InkWell(
                            onTap: _language,
                            child: Row(
                              children: [
                                label(
                                  'To ${session.language}',
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.expand_more,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (!ringing)
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: glyph(
                                Icons.person_add_alt_1_rounded,
                                'Add to demo call',
                                () => group
                                    ? session.back()
                                    : session.go(Screen.groupVideo),
                                color: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!video)
                Positioned(
                  top: height * .398,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: .27),
                          ),
                        ),
                        child: Avatar(
                          who,
                          size: 100,
                          photo: context.preview ? 'call-avatar.png' : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      label(
                        who.name,
                        size: 18,
                        weight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 7),
                      label(
                        ringing
                            ? 'Ringing'
                            : context.preview
                            ? '35:00'
                            : '$minutes:$seconds',
                        size: 15,
                        color: const Color(0xffd0d0da),
                      ),
                    ],
                  ),
                ),
              if (video && selfCamera)
                Positioned(
                  right: 24,
                  bottom: height * .158,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: DesignImage(
                      'video-self.jpg',
                      width: width * .256,
                      height: height * .148,
                    ),
                  ),
                ),
              Positioned(
                left: 10,
                right: 10,
                bottom: height * .059,
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RoundAction(
                        video
                            ? Icons.photo_camera_rounded
                            : speaker
                            ? Icons.volume_up_rounded
                            : Icons.volume_down_rounded,
                        video ? 'Take demo snapshot' : 'Speaker',
                        () {
                          if (video) {
                            context.notice('Demo snapshot captured');
                          } else {
                            setState(() => speaker = !speaker);
                          }
                        },
                        color: mist,
                        size: 56,
                      ),
                      const SizedBox(width: 16),
                      RoundAction(
                        muted ||
                                context.preview && widget.screen == Screen.audio
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        'Mute microphone',
                        () => setState(() => muted = !muted),
                        color: mist,
                        size: 56,
                      ),
                      const SizedBox(width: 16),
                      RoundAction(
                        video && selfCamera
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        'Toggle video',
                        () {
                          if (video) {
                            setState(() => selfCamera = !selfCamera);
                          } else {
                            session.go(Screen.video);
                          }
                        },
                        color: mist,
                        size: 56,
                      ),
                      const SizedBox(width: 16),
                      RoundAction(
                        Icons.call_end_rounded,
                        'End call',
                        () {
                          while (session.screen.isCall && session.canBack) {
                            session.back();
                          }
                          if (session.screen.isCall) {
                            session.go(Screen.calls, reset: true);
                          }
                        },
                        color: const Color(0xfff62f36),
                        size: 56,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
