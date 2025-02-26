import 'package:flutter/foundation.dart';
import '../models/track.dart';
import 'music_service.dart';

class HomeService extends ChangeNotifier {
  final MusicService _musicService = MusicService();
  
  List<Track> _topTracks = [];
  List<Track> _jamendoTracks = [];
  List<Track> _newReleases = [];
  List<Map<String, dynamic>> _podcasts = [];
  List<Map<String, dynamic>> _radios = [];
  Map<String, List<Track>> _genreTracks = {};
  Map<String, List<Track>> _thematicPlaylists = {};
  bool _isLoading = true;
  String _error = '';

  List<Track> get topTracks => _topTracks;
  List<Track> get jamendoTracks => _jamendoTracks;
  List<Track> get newReleases => _newReleases;
  List<Map<String, dynamic>> get podcasts => _podcasts;
  List<Map<String, dynamic>> get radios => _radios;
  Map<String, List<Track>> get genreTracks => _genreTracks;
  Map<String, List<Track>> get thematicPlaylists => _thematicPlaylists;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> loadHomeData() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      // Charger toutes les données en parallèle
      final results = await Future.wait([
        _loadTopTracks(),
        _loadNewReleases(),
        _loadGenreTracks(),
        _loadThematicPlaylists(),
      ], eagerError: true);

      // Vérifier si les données ont été chargées
      if (_topTracks.isEmpty && _newReleases.isEmpty && 
          _genreTracks.isEmpty && _thematicPlaylists.isEmpty) {
        _error = 'Aucune donnée n\'a pu être chargée';
      }
    } catch (e) {
      print('Erreur détaillée: $e');
      _error = 'Une erreur est survenue lors du chargement des recommandations';
      _topTracks = [];
      _newReleases = [];
      _genreTracks = {};
      _thematicPlaylists = {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadTopTracks() async {
    try {
      final chartsData = await _musicService.getCharts();
      print('Données reçues des charts: $chartsData');

      if (chartsData['tracks'] != null && chartsData['tracks']['data'] != null) {
        final List<dynamic> tracksData = chartsData['tracks']['data'] as List;
        
        // Filtrer les doublons d'artistes
        final Map<String, Track> uniqueArtists = {};
        for (var json in tracksData) {
          final track = Track.fromJson(json);
          if (!uniqueArtists.containsKey(track.artist)) {
            uniqueArtists[track.artist] = track;
          }
        }

        _topTracks = uniqueArtists.values.toList();
        print('Nombre d\'artistes uniques chargés: ${_topTracks.length}');

        // Si nous n'avons pas assez d'artistes, essayons de charger plus de pistes
        if (_topTracks.length < 5) {
          final additionalTracks = await _musicService.searchTracks('popular');
          if (additionalTracks['data'] != null) {
            final List<dynamic> moreTracks = additionalTracks['data'] as List;
            for (var json in moreTracks) {
              final track = Track.fromJson(json);
              if (!uniqueArtists.containsKey(track.artist)) {
                uniqueArtists[track.artist] = track;
              }
            }
            _topTracks = uniqueArtists.values.toList();
          }
        }
      } else {
        print('Données de charts invalides: $chartsData');
        // Essayer de charger des artistes populaires directement
        final popularArtists = await _musicService.searchTracks('popular artists');
        if (popularArtists['data'] != null) {
          _topTracks = (popularArtists['data'] as List)
              .map((json) => Track.fromJson(json))
              .toList();
        } else {
          _topTracks = [];
        }
      }
    } catch (e) {
      print('Erreur lors du chargement des top tracks: $e');
      _topTracks = [];
      rethrow;
    }
  }

  Future<void> _loadNewReleases() async {
    try {
      final newReleasesData = await _musicService.getJamendoTracks();
      if (newReleasesData['results'] != null) {
        _newReleases = (newReleasesData['results'] as List).map((json) {
          return Track(
            id: json['id'].toString(),
            title: json['name'] ?? '',
            artist: json['artist_name'] ?? '',
            album: json['album_name'] ?? 'Jamendo',
            albumArt: json['image'] ?? 'https://picsum.photos/200',
            url: json['audio'] ?? '',
            duration: Duration(seconds: json['duration'] ?? 0),
          );
        }).toList();
        print('Nombre de nouvelles sorties chargées: ${_newReleases.length}');
      } else {
        print('Données Jamendo invalides: $newReleasesData');
        _newReleases = [];
      }
    } catch (e) {
      print('Erreur lors du chargement des nouvelles sorties: $e');
      _newReleases = [];
      rethrow;
    }
  }

  Future<void> _loadGenreTracks() async {
    try {
      final genresData = await _musicService.getGenres();
      if (genresData['data'] == null) {
        print('Données de genres invalides');
        _genreTracks = {};
        return;
      }

      final genres = (genresData['data'] as List).take(5);
      if (genres.isEmpty) {
        print('Aucun genre trouvé');
        _genreTracks = {};
        return;
      }
      
      final genreFutures = genres.map((genre) async {
        final genreName = genre['name'] as String;
        try {
          final tracksData = await _musicService.searchTracks('genre:"$genreName"');
          if (tracksData['data'] == null) return MapEntry(genreName, <Track>[]);
          
          final tracks = (tracksData['data'] as List)
              .map((json) => Track.fromJson(json))
              .take(10)
              .toList();
          print('Chargé ${tracks.length} pistes pour le genre $genreName');
          return MapEntry(genreName, tracks);
        } catch (e) {
          print('Erreur lors du chargement du genre $genreName: $e');
          return MapEntry(genreName, <Track>[]);
        }
      });

      final genreResults = await Future.wait(genreFutures);
      _genreTracks = Map.fromEntries(
        genreResults.where((entry) => entry.value.isNotEmpty)
      );
      print('Nombre de genres chargés: ${_genreTracks.length}');
    } catch (e) {
      print('Erreur lors du chargement des genres: $e');
      _genreTracks = {};
      rethrow;
    }
  }

  Future<void> _loadThematicPlaylists() async {
    final themes = {
      'Détente': 'relaxation ambient chill',
      'Sport': 'workout energy motivation',
      'Concentration': 'focus study work',
      'Fête': 'party dance electronic',
      'Voyage': 'travel world acoustic',
    };

    try {
      final playlistFutures = themes.entries.map((entry) async {
        try {
          final tracksData = await _musicService.searchTracks(entry.value);
          if (tracksData['data'] == null) return MapEntry(entry.key, <Track>[]);
          
          final tracks = (tracksData['data'] as List)
              .map((json) => Track.fromJson(json))
              .take(10)
              .toList();
          print('Chargé ${tracks.length} pistes pour la playlist ${entry.key}');
          return MapEntry(entry.key, tracks);
        } catch (e) {
          print('Erreur lors du chargement de la playlist ${entry.key}: $e');
          return MapEntry(entry.key, <Track>[]);
        }
      });

      final results = await Future.wait(playlistFutures);
      _thematicPlaylists = Map.fromEntries(
        results.where((entry) => entry.value.isNotEmpty)
      );
      print('Nombre de playlists thématiques chargées: ${_thematicPlaylists.length}');
    } catch (e) {
      print('Erreur lors du chargement des playlists thématiques: $e');
      _thematicPlaylists = {};
      rethrow;
    }
  }
} 