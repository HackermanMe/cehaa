import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/search_service.dart';
import '../../services/audio_service.dart';
import '../../models/track.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../player/player_screen.dart';
import '../artist/artist_screen.dart';
import '../album/album_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<Track>? _searchResults;
  bool _isLoading = false;
  String _error = '';

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Pop', 'icon': Icons.music_note},
    {'name': 'Rock', 'icon': Icons.music_note},
    {'name': 'Hip-Hop', 'icon': Icons.mic},
    {'name': 'Jazz', 'icon': Icons.piano},
    {'name': 'Classique', 'icon': Icons.music_note},
    {'name': 'R&B', 'icon': Icons.queue_music},
    {'name': 'Électro', 'icon': Icons.speaker},
    {'name': 'Latino', 'icon': Icons.music_note},
    {'name': 'Metal', 'icon': Icons.album},
    {'name': 'Folk', 'icon': Icons.music_note}
  ];

  final List<Map<String, dynamic>> _moodCategories = [
    {
      'name': 'Pour faire la fête',
      'icon': Icons.celebration,
      'gradient': [Colors.purple, Colors.pink]
    },
    {
      'name': 'Pour se détendre',
      'icon': Icons.spa,
      'gradient': [Colors.blue, Colors.cyan]
    },
    {
      'name': 'Pour travailler',
      'icon': Icons.work,
      'gradient': [Colors.orange, Colors.amber]
    },
    {
      'name': 'Pour faire du sport',
      'icon': Icons.fitness_center,
      'gradient': [Colors.green, Colors.teal]
    },
    {
      'name': 'Pour dormir',
      'icon': Icons.bedtime,
      'gradient': [Colors.indigo, Colors.blue]
    },
    {
      'name': 'Pour méditer',
      'icon': Icons.self_improvement,
      'gradient': [Colors.deepPurple, Colors.indigo]
    }
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = null;
        _error = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final searchService = Provider.of<SearchService>(context, listen: false);
      await searchService.search(query);
      setState(() {
        _searchResults = searchService.searchResults;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors de la recherche: $e';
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
              Theme.of(context).colorScheme.secondary.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: _performSearch,
                  decoration: InputDecoration(
                    hintText: 'Rechercher des artistes, titres...',
                    prefixIcon: const Icon(Icons.search, size: 24),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _performSearch('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : _error.isNotEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                                const SizedBox(height: 16),
                                Text(_error),
                              ],
                            ),
                          )
                        : _searchResults != null
                            ? ListView.builder(
                                itemCount: _searchResults!.length,
                                itemBuilder: (context, index) {
                                  return _TrackCard(
                                      track: _searchResults![index]);
                                },
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.category,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Catégories',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 48,
                                      child: ListView.builder(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        scrollDirection: Axis.horizontal,
                                        itemCount: _categories.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4),
                                            child: ActionChip(
                                              avatar: Icon(
                                                _categories[index]['icon'],
                                                size: 18,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                              label: Text(
                                                  _categories[index]['name']),
                                              onPressed: () => _performSearch(
                                                  _categories[index]['name']),
                                              backgroundColor: Theme.of(context)
                                                  .colorScheme
                                                  .primaryContainer,
                                              labelStyle: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.mood,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Par humeur',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    GridView.builder(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 1.5,
                                        crossAxisSpacing: 16,
                                        mainAxisSpacing: 16,
                                      ),
                                      itemCount: _moodCategories.length,
                                      itemBuilder: (context, index) {
                                        return _MoodCard(
                                          title: _moodCategories[index]['name'],
                                          icon: _moodCategories[index]['icon'],
                                          gradientColors: _moodCategories[index]
                                              ['gradient'],
                                          onTap: () => _performSearch(
                                              _moodCategories[index]['name']),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoodCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _MoodCard({
    required this.title,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackCard extends StatelessWidget {
  final Track track;

  const _TrackCard({required this.track});

  void _handleTap(BuildContext context) {
    switch (track.type) {
      case SearchResultType.artist:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArtistScreen(
              artistName: track.title,
              artistImage: track.albumArt,
            ),
          ),
        );
        break;

      case SearchResultType.album:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AlbumScreen(
              albumId: int.parse(track.id),
              albumTitle: track.title,
              albumImage: track.albumArt,
              artistName: track.artist,
            ),
          ),
        );
        break;

      case SearchResultType.track:
        _openPlayer(context);
        break;
    }
  }

  void _openPlayer(BuildContext context) async {
    print('Tentative de lecture de la piste: ${track.title}');
    print('URL de la piste: ${track.url}');
    print('Durée de la piste: ${track.duration}');
    print('ID de la piste: ${track.id}');

    try {
      final audioService = Provider.of<AudioService>(context, listen: false);
      await audioService.playTrack(track).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException(
              'Le chargement de la piste a pris trop de temps');
        },
      );

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlayerScreen(track: track),
          ),
        );
      }
    } catch (e) {
      print('Erreur lors de la lecture: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Impossible de lire la piste: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'Réessayer',
              textColor: Colors.white,
              onPressed: () => _openPlayer(context),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    IconData typeIcon;
    String subtitle;

    switch (track.type) {
      case SearchResultType.artist:
        typeIcon = Icons.person;
        subtitle = 'Artiste';
        break;
      case SearchResultType.album:
        typeIcon = Icons.album;
        subtitle = track.artist;
        break;
      case SearchResultType.track:
        typeIcon = Icons.music_note;
        subtitle = '${track.artist} • ${track.album}';
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _handleTap(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: '${track.type}-${track.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: track.albumArt,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      child: Icon(typeIcon),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color:
                          Theme.of(context).colorScheme.error.withOpacity(0.1),
                      child: const Icon(Icons.error),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          typeIcon,
                          size: 16,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  track.type == SearchResultType.track
                      ? Icons.play_circle_fill
                      : Icons.arrow_forward_ios,
                  color: Theme.of(context).colorScheme.primary,
                  size: track.type == SearchResultType.track ? 32 : 24,
                ),
                onPressed: () => _handleTap(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
