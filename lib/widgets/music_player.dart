import 'package:flutter/material.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import '../services/audio_service.dart';

class MusicPlayer extends StatefulWidget {
  final AudioService audioService;
  final String? lyrics;

  const MusicPlayer({
    super.key,
    required this.audioService,
    this.lyrics,
  });

  @override
  State<MusicPlayer> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {
  bool _showLyrics = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Contrôles de lecture et barre de progression
          StreamBuilder<Duration>(
            stream: widget.audioService.position,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              final duration = widget.audioService.duration ?? Duration.zero;

              return Column(
                children: [
                  ProgressBar(
                    progress: position,
                    total: duration as Duration,
                    onSeek: widget.audioService.seek,
                    barHeight: 3,
                    baseBarColor: 
                        Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    progressBarColor: Theme.of(context).colorScheme.primary,
                    thumbColor: Theme.of(context).colorScheme.primary,
                    timeLabelTextStyle: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shuffle_rounded),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded),
                        iconSize: 32,
                        onPressed: () {},
                      ),
                      StreamBuilder<bool>(
                        stream: widget.audioService.isPlaying,
                        builder: (context, snapshot) {
                          final isPlaying = snapshot.data ?? false;
                          return IconButton(
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded,
                            ),
                            iconSize: 64,
                            onPressed: () {
                              if (isPlaying) {
                                widget.audioService.pause();
                              } else {
                                widget.audioService.play();
                              }
                            },
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded),
                        iconSize: 32,
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(Icons.repeat_rounded),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          // Bouton pour afficher/masquer les paroles
          if (widget.lyrics != null) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              icon: Icon(
                _showLyrics ? Icons.expand_less : Icons.expand_more,
              ),
              label: Text(_showLyrics ? 'Masquer les paroles' : 'Afficher les paroles'),
              onPressed: () {
                setState(() {
                  _showLyrics = !_showLyrics;
                });
              },
            ),
          ],

          // Paroles synchronisées
          if (_showLyrics && widget.lyrics != null) ...[
            const SizedBox(height: 16),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: Text(
                  widget.lyrics!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
} 