import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../services/music_service.dart';
import '../../services/audio_service.dart';
import '../../services/favorites_service.dart';
import '../../services/playlist_service.dart';
import '../../models/track.dart';
import 'dart:ui';

class AlbumScreen extends StatefulWidget {
  final int albumId;
  final String albumTitle;
  final String albumImage;
  final String artistName;

  const AlbumScreen({
    super.key,
    required this.albumId,
    required this.albumTitle,
    required this.albumImage,
    required this.artistName,
  });

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> with SingleTickerProviderStateMixin {
  final _musicService = MusicService();
  List<Track> _tracks = [];
  bool _isLoading = true;
  String _error = '';
  final _scrollController = ScrollController();
  bool _showAppBarBackground = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _scrollController.addListener(_onScroll);
    _loadAlbumTracks();
    _animationController.forward();
  }

  void _onScroll() {
    final showBackground = _scrollController.position.pixels > 180;
    if (showBackground != _showAppBarBackground) {
      setState(() {
        _showAppBarBackground = showBackground;
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAlbumTracks() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      final albumData = await _musicService.getAlbum(widget.albumId);
      if (albumData['tracks'] != null && albumData['tracks']['data'] != null) {
        _tracks = (albumData['tracks']['data'] as List)
            .map((track) => Track.fromJson(track))
            .toList();
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors du chargement des pistes';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.15),
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.4],
          ),
        ),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildAppBar(),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error.isNotEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error,
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _loadAlbumTracks,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              _buildAlbumInfo(),
              _buildTracksList(),
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: _showAppBarBackground 
        ? Theme.of(context).colorScheme.surface.withOpacity(0.95)
        : Colors.transparent,
      elevation: _showAppBarBackground ? 4 : 0,
      flexibleSpace: FlexibleSpaceBar(
        title: AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: _showAppBarBackground ? 1.0 : 0.0,
          child: Text(
            widget.albumTitle,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'album_${widget.albumId}',
              child: CachedNetworkImage(
                imageUrl: widget.albumImage,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Theme.of(context).colorScheme.error.withOpacity(0.1),
                  child: const Icon(Icons.album),
                ),
              ),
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
            Positioned(
              left: 16,
              right: 16,
              bottom: 60,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.albumTitle,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.artistName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white.withOpacity(0.8),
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

  Widget _buildAlbumInfo() {
    return Consumer<AudioService>(
      builder: (context, audioService, child) {
        final isCurrentAlbum = _tracks.isNotEmpty && 
            audioService.currentTrack != null &&
            _tracks.any((track) => track.id == audioService.currentTrack!.id);

        return StreamBuilder<bool>(
          stream: audioService.isPlaying,
          builder: (context, snapshot) {
            _isPlaying = isCurrentAlbum && (snapshot.data ?? false);

            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildActionButton(
                          icon: _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                          label: _isPlaying ? 'Pause' : 'Lire',
                          onPressed: () {
                            if (_tracks.isEmpty) return;
                            
                            if (isCurrentAlbum) {
                              if (_isPlaying) {
                                audioService.pause();
                              } else {
                                audioService.play();
                              }
                            } else {
                              audioService.playAlbum(_tracks);
                            }
                          },
                          isPrimary: true,
                        ),
                        _buildActionButton(
                          icon: Icons.shuffle_rounded,
                          label: 'Aléatoire',
                          onPressed: () {
                            if (_tracks.isNotEmpty) {
                              final shuffledTracks = List<Track>.from(_tracks)..shuffle();
                              audioService.playAlbum(shuffledTracks);
                            }
                          },
                        ),
                        Consumer<FavoritesService>(
                          builder: (context, favoritesService, child) {
                            final isFavorite = _tracks.isNotEmpty && 
                                favoritesService.favorites.any((track) => track.id == _tracks[0].id);
                            
                            return _buildActionButton(
                              icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              label: 'Favoris',
                              onPressed: () {
                                if (_tracks.isEmpty) return;
                                
                                for (var track in _tracks) {
                                  favoritesService.toggleFavorite(track);
                                }
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isFavorite 
                                          ? 'Album retiré des favoris'
                                          : 'Album ajouté aux favoris'
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        _buildActionButton(
                          icon: Icons.playlist_add_rounded,
                          label: 'Playlist',
                          onPressed: () {
                            if (_tracks.isEmpty) return;
                            _showAddToPlaylistDialog(context);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '${_tracks.length} titres',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: isPrimary 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isPrimary
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                  : Theme.of(context).shadowColor.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  icon,
                  size: 28,
                  color: isPrimary
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildTracksList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final track = _tracks[index];
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.2),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  index * 0.1,
                  0.6 + index * 0.1,
                  curve: Curves.easeOutCubic,
                ),
              )),
              child: _TrackListItem(
                track: track,
                index: index + 1,
                onTap: () => context.read<AudioService>().playTrack(track),
              ),
            ),
          );
        },
        childCount: _tracks.length,
      ),
    );
  }

  void _showAddToPlaylistDialog(BuildContext context) {
    final playlistService = Provider.of<PlaylistService>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Nouvelle playlist'),
              onTap: () {
                Navigator.pop(context);
                _showCreatePlaylistDialog(context);
              },
            ),
            Expanded(
              child: Consumer<PlaylistService>(
                builder: (context, playlistService, child) {
                  final playlists = playlistService.playlists;
                  if (playlists.isEmpty) {
                    return const Center(
                      child: Text('Aucune playlist'),
                    );
                  }
                  
                  return ListView.builder(
                    itemCount: playlists.length,
                    itemBuilder: (context, index) {
                      final name = playlists.keys.elementAt(index);
                      return ListTile(
                        leading: const Icon(Icons.playlist_play),
                        title: Text(name),
                        onTap: () {
                          for (var track in _tracks) {
                            playlistService.addTrackToPlaylist(name, track);
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Album ajouté à $name'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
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
                for (var track in _tracks) {
                  playlistService.addTrackToPlaylist(name, track);
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Album ajouté à la nouvelle playlist "$name"'),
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
}

class _TrackListItem extends StatefulWidget {
  final Track track;
  final int index;
  final VoidCallback onTap;

  const _TrackListItem({
    required this.track,
    required this.index,
    required this.onTap,
  });

  @override
  State<_TrackListItem> createState() => _TrackListItemState();
}

class _TrackListItemState extends State<_TrackListItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _isHovered
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${widget.index}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.track.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.track.duration != null)
                          Text(
                            _formatDuration(widget.track.duration!),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => _TrackOptionsSheet(track: widget.track),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _TrackOptionsSheet extends StatelessWidget {
  final Track track;

  const _TrackOptionsSheet({required this.track});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.playlist_add),
            title: const Text('Ajouter à une playlist'),
            onTap: () {
              // TODO: Implémenter l'ajout à une playlist
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Ajouter aux favoris'),
            onTap: () {
              // TODO: Implémenter l'ajout aux favoris
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text('Partager'),
            onTap: () {
              // TODO: Implémenter le partage
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
} 