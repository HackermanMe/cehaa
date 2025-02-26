import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/track.dart';
import 'music_service.dart';

class SearchService extends ChangeNotifier {
  final MusicService _musicService = MusicService();
  List<Track> _searchResults = [];
  bool _isLoading = false;
  String _error = '';
  String _lastQuery = '';
  static const String baseUrl = 'https://api.deezer.com';

  List<Track> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get lastQuery => _lastQuery;

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = '';
    _lastQuery = query;
    notifyListeners();

    try {
      // Rechercher les artistes
      final artistResponse = await http.get(
        Uri.parse('$baseUrl/search/artist?q=${Uri.encodeComponent(query)}'),
      );
      
      // Rechercher les albums
      final albumResponse = await http.get(
        Uri.parse('$baseUrl/search/album?q=${Uri.encodeComponent(query)}'),
      );
      
      // Rechercher les pistes
      final trackResponse = await http.get(
        Uri.parse('$baseUrl/search/track?q=${Uri.encodeComponent(query)}'),
      );

      List<Track> results = [];

      if (artistResponse.statusCode == 200) {
        final artistData = json.decode(artistResponse.body);
        final artists = (artistData['data'] as List).map((artist) => Track(
          id: artist['id'].toString(),
          title: artist['name'],
          artist: 'Artiste',
          album: '',
          albumArt: artist['picture_medium'] ?? 'https://picsum.photos/200',
          url: '',
          type: SearchResultType.artist,
        )).toList();
        results.addAll(artists);
      }

      if (albumResponse.statusCode == 200) {
        final albumData = json.decode(albumResponse.body);
        final albums = (albumData['data'] as List).map((album) => Track(
          id: album['id'].toString(),
          title: album['title'],
          artist: album['artist']['name'],
          album: '',
          albumArt: album['cover_medium'] ?? 'https://picsum.photos/200',
          url: '',
          type: SearchResultType.album,
        )).toList();
        results.addAll(albums);
      }

      if (trackResponse.statusCode == 200) {
        final trackData = json.decode(trackResponse.body);
        final tracks = (trackData['data'] as List).map((track) => Track(
          id: track['id'].toString(),
          title: track['title'],
          artist: track['artist']['name'],
          album: track['album']['title'],
          albumArt: track['album']['cover_medium'] ?? 'https://picsum.photos/200',
          url: track['preview'] ?? '',
          duration: track['duration'] != null 
              ? Duration(seconds: track['duration'])
              : null,
          type: SearchResultType.track,
        )).toList();
        results.addAll(tracks);
      }

      _searchResults = results;
    } catch (e) {
      print('Erreur de recherche: $e');
      _error = 'Une erreur est survenue lors de la recherche';
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _error = '';
    _lastQuery = '';
    notifyListeners();
  }

  Future<List<Track>> searchTracks(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?q=${Uri.encodeComponent(query)}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final tracks = (data['data'] as List).map((track) {
          final result = Track.fromJson(track);
          print('Created track: ${result.title} - URL: ${result.url}');
          return result;
        }).toList();
        return tracks;
      } else {
        throw Exception('Échec de la recherche');
      }
    } catch (e) {
      print('Erreur lors de la recherche: $e');
      rethrow;
    }
  }
} 