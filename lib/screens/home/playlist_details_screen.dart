import 'package:flutter/material.dart';
import '../../models/playlist.dart';
import '../../widgets/song_list.dart';
import '../../services/audio_service.dart';

class PlaylistDetailsScreen extends StatelessWidget {
  final Playlist playlist;
  final AudioService audioService;

  const PlaylistDetailsScreen({
    super.key,
    required this.playlist,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // En-tête avec image de couverture
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    playlist.coverUrl ?? 'https://picsum.photos/400',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              title: Text(playlist.name),
            ),
          ),

          // Informations de la playlist
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (playlist.description != null) ...[
                    Text(
                      playlist.description!,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    '${playlist.songs.length} chansons • ${_formatDuration(playlist.totalDuration)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            // TODO: Implémenter la lecture aléatoire
                          },
                          icon: const Icon(Icons.shuffle),
                          label: const Text('Lecture aléatoire'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            if (playlist.songs.isNotEmpty) {
                              _playSong(playlist.songs.first);
                            }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Tout lire'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Liste des chansons
          SliverToBoxAdapter(
            child: SongList(
              songs: playlist.songs,
              onSongTap: _playSong,
              onAddToPlaylist: (song) {
                // TODO: Implémenter l'ajout à une playlist
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '$hours h ${minutes.toString().padLeft(2, '0')} min';
    } else {
      return '$minutes min ${seconds.toString().padLeft(2, '0')} s';
    }
  }

  void _playSong(Song song) {
    audioService.loadAndPlay(
      song.url,
      title: song.title,
      artist: song.artist,
    );
  }
} 