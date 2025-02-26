import 'package:flutter/material.dart';
import '../models/playlist.dart';

class SongList extends StatelessWidget {
  final List<Song> songs;
  final void Function(Song) onSongTap;
  final void Function(Song) onAddToPlaylist;

  const SongList({
    super.key,
    required this.songs,
    required this.onSongTap,
    required this.onAddToPlaylist,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              song.coverUrl ?? 'https://picsum.photos/100',
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            song.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (song.duration != null)
                Text(
                  _formatDuration(song.duration!),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'add_to_playlist') {
                    onAddToPlaylist(song);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'add_to_playlist',
                    child: Text('Ajouter à une playlist'),
                  ),
                ],
              ),
            ],
          ),
          onTap: () => onSongTap(song),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
} 