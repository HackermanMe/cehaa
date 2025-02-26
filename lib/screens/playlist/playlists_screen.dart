import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/playlist_service.dart';
import '../../services/audio_service.dart';
import '../../services/search_service.dart';
import '../../models/track.dart';
import '../search/search_screen.dart';
import '../player/player_screen.dart';

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistService>(
      builder: (context, playlistService, child) {
        final playlists = playlistService.playlists;

        if (playlists.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.queue_music,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Aucune playlist',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _showCreatePlaylistDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Créer une playlist'),
                ),
              ],
            ),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              title: const Text('Vos playlists'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => _showCreatePlaylistDialog(context),
                ),
              ],
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final playlistName = playlists.keys.elementAt(index);
                  final tracks = playlists[playlistName]!;
                  final totalDuration = tracks.fold<Duration>(
                    Duration.zero,
                    (total, track) => total + (track.duration as Duration),
                  );

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: _PlaylistCard(
                      name: playlistName,
                      trackCount: tracks.length,
                      duration: totalDuration,
                      thumbnails: tracks.take(4).map((t) => t.albumArt).toList(),
                      onTap: () => _openPlaylist(context, playlistName, tracks),
                      onDelete: () => _deletePlaylist(context, playlistService, playlistName),
                    ),
                  );
                },
                childCount: playlists.length,
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final playlistService = Provider.of<PlaylistService>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Créer une nouvelle playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nom de la playlist',
            prefixIcon: Icon(Icons.playlist_play),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                playlistService.createPlaylist(name);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playlist "$name" créée avec succès'),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                );
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _deletePlaylist(BuildContext context, PlaylistService service, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la playlist'),
        content: Text('Voulez-vous vraiment supprimer "$name" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              service.deletePlaylist(name);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _openPlaylist(BuildContext context, String name, List<Track> tracks) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlaylistDetailScreen(
          playlistName: name,
        ),
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  final String name;
  final int trackCount;
  final Duration duration;
  final List<String> thumbnails;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PlaylistCard({
    required this.name,
    required this.trackCount,
    required this.duration,
    required this.thumbnails,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 120,
              child: Row(
                children: [
                  if (thumbnails.isEmpty)
                    Container(
                      width: 120,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      child: const Icon(Icons.queue_music, size: 48),
                    )
                  else
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        physics: const NeverScrollableScrollPhysics(),
                        children: thumbnails.map((url) {
                          return Image.network(
                            url,
                            fit: BoxFit.cover,
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$trackCount titres • ${duration.inMinutes} min',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistName;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistName,
  });

  Future<void> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: playlistName);
    final playlistService = context.read<PlaylistService>();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renommer la playlist'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nouveau nom',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != playlistName) {
                await playlistService.renamePlaylist(playlistName, newName);
                if (context.mounted) {
                  Navigator.pop(context);
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Renommer'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final playlistService = context.read<PlaylistService>();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la playlist'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette playlist ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await playlistService.deletePlaylist(playlistName);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTracksDialog(BuildContext context) async {
    final searchService = context.read<SearchService>();
    final playlistService = context.read<PlaylistService>();
    String searchQuery = '';

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter des morceaux'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Rechercher',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  searchQuery = value;
                  if (value.isNotEmpty) {
                    searchService.search(value);
                  }
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 300,
                child: Consumer<SearchService>(
                  builder: (context, searchService, child) {
                    if (searchService.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (searchService.error.isNotEmpty) {
                      return Center(child: Text(searchService.error));
                    }
                    if (searchService.searchResults.isEmpty) {
                      return const Center(
                        child: Text('Aucun résultat trouvé'),
                      );
                    }
                    return ListView.builder(
                      itemCount: searchService.searchResults.length,
                      itemBuilder: (context, index) {
                        final track = searchService.searchResults[index];
                        if (track.type != SearchResultType.track) {
                          return const SizedBox.shrink();
                        }
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundImage: NetworkImage(track.albumArt),
                          ),
                          title: Text(track.title),
                          subtitle: Text(track.artist),
                          trailing: IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              playlistService.addTrackToPlaylist(playlistName, track);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${track.title} ajouté à la playlist'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlaylistService>(
      builder: (context, playlistService, child) {
        final tracks = playlistService.getPlaylistTracks(playlistName);
        final audioService = context.read<AudioService>();

        return Scaffold(
          appBar: AppBar(
            title: Text(playlistName),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showRenameDialog(context),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _showDeleteDialog(context),
              ),
            ],
          ),
          body: tracks.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.playlist_add, size: 64),
                    const SizedBox(height: 16),
                    const Text('Cette playlist est vide'),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter des morceaux'),
                      onPressed: () => _showAddTracksDialog(context),
                    ),
                  ],
                ),
              )
            : ReorderableListView.builder(
                itemCount: tracks.length,
                onReorder: (oldIndex, newIndex) {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  playlistService.reorderPlaylist(playlistName, oldIndex, newIndex);
                },
                itemBuilder: (context, index) {
                  final track = tracks[index];
                  return Dismissible(
                    key: Key(track.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Theme.of(context).colorScheme.error,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (direction) {
                      playlistService.removeTrackFromPlaylist(playlistName, track);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${track.title} supprimé'),
                          action: SnackBarAction(
                            label: 'Annuler',
                            onPressed: () {
                              playlistService.addTrackToPlaylist(playlistName, track);
                            },
                          ),
                        ),
                      );
                    },
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(track.albumArt),
                      ),
                      title: Text(track.title),
                      subtitle: Text(track.artist),
                      trailing: const Icon(Icons.drag_handle),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PlayerScreen(track: track),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
          floatingActionButton: tracks.isNotEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton(
                    heroTag: 'add_tracks',
                    onPressed: () => _showAddTracksDialog(context),
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 16),
                  FloatingActionButton(
                    heroTag: 'play_all',
                    onPressed: () {
                      audioService.playAlbum(tracks);
                    },
                    child: const Icon(Icons.play_arrow),
                  ),
                ],
              )
            : null,
        );
      },
    );
  }
} 