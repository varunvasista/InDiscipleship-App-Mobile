import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Reusable Video Player widget to play a YouTube video.
class IntroVideoPlayer extends ConsumerStatefulWidget {
  final String videoId;
  final VoidCallback? onVideoFinished;
  final bool autoPlay;

  const IntroVideoPlayer({
    super.key,
    required this.videoId,
    this.onVideoFinished,
    this.autoPlay = false,
  });

  @override
  ConsumerState<IntroVideoPlayer> createState() => _IntroVideoPlayerState();
}

class _IntroVideoPlayerState extends ConsumerState<IntroVideoPlayer> {
  YoutubePlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.videoId.isNotEmpty) {
      _initController();
    }
  }

  void _initController() {
    debugPrint('Original YouTube link: ${widget.videoId}');

    final parsedVideoId = _extractVideoId(widget.videoId);

    debugPrint('Extracted YouTube ID: $parsedVideoId');

    if (parsedVideoId.isEmpty) {
      debugPrint('ERROR: Invalid YouTube video ID');
      return;
    }
    if (parsedVideoId.isEmpty) return;

    _controller = YoutubePlayerController.fromVideoId(
      videoId: parsedVideoId,
      autoPlay: widget.autoPlay,
      params: const YoutubePlayerParams(
        showControls: false,
        mute: false,
        showFullscreenButton: false,
        loop: false,
        showVideoAnnotations: false,
        strictRelatedVideos: true,
        privacyEnhancedMode: true,
      ),
    );

    _controller!.listen((event) {
      if (event.playerState == PlayerState.ended) {
        widget.onVideoFinished?.call();
      }
    });

    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller?.playVideo();
        }
      });
    }
  }

  String _extractVideoId(String value) {
    final input = value.trim();

    if (input.isEmpty) return '';

    // If database contains only the YouTube video ID.
    if (!input.contains('://') &&
        !input.contains('/') &&
        !input.contains('?')) {
      return input;
    }

    final uri = Uri.tryParse(
      input.startsWith('www.') ? 'https://$input' : input,
    );

    if (uri == null) return '';

    final host = uri.host.toLowerCase();

    // Short YouTube URL: https://youtu.be/VIDEO_ID
    if (host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
    }

    // Standard YouTube URL.
    if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
      if (uri.pathSegments.contains('shorts')) {
        return uri.pathSegments[uri.pathSegments.indexOf('shorts') + 1];
      }

      if (uri.pathSegments.contains('embed')) {
        return uri.pathSegments[uri.pathSegments.indexOf('embed') + 1];
      }

      if (uri.pathSegments.contains('live')) {
        return uri.pathSegments[uri.pathSegments.indexOf('live') + 1];
      }

      return uri.queryParameters['v'] ?? '';
    }

    return '';
  }

  @override
  void didUpdateWidget(covariant IntroVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _controller?.close();
      _controller = null;
      if (widget.videoId.isNotEmpty) {
        _initController();
      }
    }
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = _controller;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: controller != null
            ? Stack(
                children: [
                  Positioned.fill(
                    child: YoutubePlayer(controller: controller),
                  ),

                  // // Block interaction with YouTube's link icon.
                  // Positioned(
                  //   left: 0,
                  //   bottom: 0,
                  //   width: 75,
                  //   height: 65,
                  //   child: IgnorePointer(
                  //     ignoring: true,
                  //     child: Container(
                  //       color: Colors.black,
                  //     ),
                  //   ),
                  // ),

                  // Keep your custom controls interactive.
                  // _buildPlayerControls(controller),
                ],
              )
            : const Center(
                child: Text(
                  'Video Unavailable',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
      ),
    );
  }

  // Widget _buildPlayerControls(YoutubePlayerController controller) {
  //   return Positioned(
  //     left: 0,
  //     right: 0,
  //     bottom: 0,
  //     child: ColoredBox(
  //       color: Colors.black.withValues(alpha: 0.7),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           StreamBuilder<YoutubeVideoState>(
  //             stream: controller.videoStateStream,
  //             initialData: const YoutubeVideoState(),
  //             builder: (context, snapshot) {
  //               final duration = controller.metadata.duration;
  //               final maxMilliseconds = duration.inMilliseconds.toDouble();
  //               final currentMilliseconds =
  //                   snapshot.data?.position.inMilliseconds.toDouble() ?? 0;
  //               final position = maxMilliseconds == 0
  //                   ? 0.0
  //                   : currentMilliseconds
  //                       .clamp(0.0, maxMilliseconds)
  //                       .toDouble();

  //               return Slider(
  //                 value: position,
  //                 min: 0,
  //                 max: maxMilliseconds > 0 ? maxMilliseconds : 1,
  //                 onChanged: maxMilliseconds == 0
  //                     ? null
  //                     : (value) => controller.seekTo(
  //                           seconds: value / 1000,
  //                           allowSeekAhead: true,
  //                         ),
  //               );
  //             },
  //           ),
  //           Row(
  //             children: [
  //               YoutubeValueBuilder(
  //                 controller: controller,
  //                 buildWhen: (previous, current) =>
  //                     previous.playerState != current.playerState,
  //                 builder: (context, value) {
  //                   final isPlaying = value.playerState == PlayerState.playing;
  //                   return IconButton(
  //                     tooltip: isPlaying ? 'Pause' : 'Play',
  //                     color: Colors.white,
  //                     onPressed: isPlaying
  //                         ? controller.pauseVideo
  //                         : controller.playVideo,
  //                     icon: Icon(
  //                       isPlaying ? Icons.pause : Icons.play_arrow,
  //                     ),
  //                   );
  //                 },
  //               ),
  //               StreamBuilder<YoutubeVideoState>(
  //                 stream: controller.videoStateStream,
  //                 initialData: const YoutubeVideoState(),
  //                 builder: (context, snapshot) {
  //                   final position = snapshot.data?.position ?? Duration.zero;
  //                   final duration = controller.metadata.duration;
  //                   return Text(
  //                     '${_formatDuration(position)} / ${_formatDuration(duration)}',
  //                     style: const TextStyle(color: Colors.white, fontSize: 12),
  //                   );
  //                 },
  //               ),
  //               const Spacer(),
  //               IconButton(
  //                 tooltip: 'Fullscreen',
  //                 color: Colors.white,
  //                 onPressed: controller.toggleFullScreen,
  //                 icon: const Icon(Icons.fullscreen),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // String _formatDuration(Duration duration) {
  //   final minutes = duration.inMinutes;
  //   final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  //   return '$minutes:$seconds';
  // }
}
