import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../intro/presentation/widgets/intro_video_player.dart';

class LevelHeroCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String duration;
  final String videoUrl;

  // Kept optional for compatibility with existing LevelScreen.
  final VoidCallback? onPlayPressed;

  const LevelHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.videoUrl = '',
    this.onPlayPressed,
  });

  @override
  State<LevelHeroCard> createState() => _LevelHeroCardState();
}

class _LevelHeroCardState extends State<LevelHeroCard> {
  bool _isPlaying = false;

  String _extractVideoId(String url) {
    final input = url.trim();

    if (input.isEmpty) return '';

    // Database may contain only the video ID.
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

    if (host == 'youtu.be') {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
    }

    if (host == 'youtube.com' ||
        host == 'www.youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'youtube-nocookie.com' ||
        host == 'www.youtube-nocookie.com') {
      if (uri.pathSegments.contains('shorts')) {
        final index = uri.pathSegments.indexOf('shorts');

        return index + 1 < uri.pathSegments.length
            ? uri.pathSegments[index + 1]
            : '';
      }

      if (uri.pathSegments.contains('embed')) {
        final index = uri.pathSegments.indexOf('embed');

        return index + 1 < uri.pathSegments.length
            ? uri.pathSegments[index + 1]
            : '';
      }

      if (uri.pathSegments.contains('live')) {
        final index = uri.pathSegments.indexOf('live');

        return index + 1 < uri.pathSegments.length
            ? uri.pathSegments[index + 1]
            : '';
      }

      return uri.queryParameters['v'] ?? '';
    }

    return '';
  }

  bool get _hasVideo => _extractVideoId(widget.videoUrl).isNotEmpty;

  void _playVideo() {
    if (!_hasVideo || _isPlaying) return;

    setState(() {
      _isPlaying = true;
    });

    // Do not call onPlayPressed here.
    // The video plays inside this card.
  }

  void _resetVideo() {
    setState(() {
      _isPlaying = false;
    });
  }

  @override
  void didUpdateWidget(covariant LevelHeroCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.videoUrl != widget.videoUrl) {
      _isPlaying = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final videoId = _extractVideoId(widget.videoUrl);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // VIDEO PLAYER / THUMBNAIL
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: _isPlaying && _hasVideo
                  ? Stack(
                      children: [
                        Positioned.fill(
                          child: IntroVideoPlayer(
                            key: ValueKey(videoId),
                            videoId: videoId,
                            autoPlay: true,
                          ),
                        ),

                        // Close / reset button
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.black54,
                            shape: const CircleBorder(),
                            child: IconButton(
                              onPressed: _resetVideo,
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                              ),
                              tooltip: 'Close video',
                            ),
                          ),
                        ),
                      ],
                    )
                  : GestureDetector(
                      onTap: _playVideo,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_hasVideo)
                            Image.network(
                              'https://img.youtube.com/vi/$videoId/hqdefault.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return Container(
                                  color: Colors.black,
                                  child: const Icon(
                                    Icons.video_library,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                );
                              },
                            )
                          else
                            Container(
                              color: Colors.black,
                              child: const Icon(
                                Icons.videocam_off_outlined,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          if (_hasVideo) ...[
                            Container(
                              color: Colors.black.withValues(
                                alpha: 0.25,
                              ),
                            ),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(
                                    alpha: 0.65,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 48,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),

          // TEXT CONTENT
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
