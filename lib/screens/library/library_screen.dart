import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/playlist_service.dart';
import '../../models/track.dart';
import '../../services/home_service.dart';
import '../../services/audio_service.dart';
import '../../screens/library/playlist_detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: DefaultTabController(
          length: 3,
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                title: const Text('Bibliothèque'),
                floating: true,
                pinned: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _showCreatePlaylistDialog(context),
                  ),
                ],
                bottom: TabBar(
                  tabs: const [
                    Tab(text: 'Playlists'),
                    Tab(text: 'Albums'),
                    Tab(text: 'Artistes'),
                  ],
                  labelColor: Theme.of(context).colorScheme.primary,
                  unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
            body: TabBarView(
              children: [
                _buildPlaylistsTab(context),
                _buildAlbumsTab(context),
                _buildArtistsTab(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylistsTab(BuildContext context) {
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
                  style: Theme.of(context).textTheme.titleLarge,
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

        return ListView.builder(
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final name = playlists.keys.elementAt(index);
            final tracks = playlists[name]!;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.queue_music,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(name),
                subtitle: Text('${tracks.length} titres'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlaylistDetailScreen(
                        playlistName: name,
                      ),
                    ),
                  );
                },
              ),
            );
          },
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
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                playlistService.createPlaylist(name);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playlist "$name" créée avec succès'),
                    behavior: SnackBarBehavior.floating,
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

  Widget _buildAlbumsTab(BuildContext context) {
    return Consumer<HomeService>(
      builder: (context, homeService, child) {
        if (homeService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (homeService.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(homeService.error),
                ElevatedButton(
                  onPressed: () => homeService.loadHomeData(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        final albums = homeService.jamendoTracks;
        if (albums.isEmpty) {
          return const Center(child: Text('Aucun album'));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: albums.length,
          itemBuilder: (context, index) {
            final album = albums[index];
            return GestureDetector(
              onTap: () {
                final audioService = context.read<AudioService>();
                audioService.playAlbum([album]);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        album.albumArt,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    album.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    album.artist,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildArtistsTab(BuildContext context) {
    return Consumer<HomeService>(
      builder: (context, homeService, child) {
        if (homeService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final artists = homeService.topTracks;
        if (artists.isEmpty) {
          return const Center(child: Text('Aucun artiste'));
        }

        return ListView.builder(
          itemCount: artists.length,
          itemBuilder: (context, index) {
            final artist = artists[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(artist.albumArt),
              ),
              title: Text(artist.artist),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Ouvrir la page de l'artiste
              },
            );
          },
        );
      },
    );
  }
} 