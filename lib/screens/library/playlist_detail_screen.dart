import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/playlist_service.dart';
import '../../services/search_service.dart';
import '../../services/audio_service.dart';
import '../../models/track.dart';
import '../player/player_screen.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistName;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistName,
  });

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
                onPressed: () => _showRenameDialog(context, playlistService),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _showDeleteDialog(context, playlistService),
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
            : FloatingActionButton(
                onPressed: () => _showAddTracksDialog(context),
                child: const Icon(Icons.add),
              ),
        );
      },
    );
  }

  Future<void> _showRenameDialog(BuildContext context, PlaylistService playlistService) async {
    final controller = TextEditingController(text: playlistName);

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

  Future<void> _showDeleteDialog(BuildContext context, PlaylistService playlistService) async {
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
} 