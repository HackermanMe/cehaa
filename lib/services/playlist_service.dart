import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/track.dart';

class PlaylistService extends ChangeNotifier {
  static const String _playlistsKey = 'user_playlists';
  final SharedPreferences _prefs;
  Map<String, List<Track>> _playlists = {};

  PlaylistService(this._prefs) {
    _loadPlaylists();
  }

  Map<String, List<Track>> get playlists => _playlists;

  void _loadPlaylists() {
    final playlistsJson = _prefs.getString(_playlistsKey);
    if (playlistsJson != null) {
      final Map<String, dynamic> data = json.decode(playlistsJson);
      _playlists = data.map((key, value) {
        final List<dynamic> tracks = value;
        return MapEntry(
          key,
          tracks.map((track) => Track.fromJson(track)).toList(),
        );
      });
      notifyListeners();
    }
  }

  Future<void> _savePlaylists() async {
    final playlistsJson = json.encode(_playlists.map((key, value) {
      return MapEntry(key, value.map((track) => track.toJson()).toList());
    }));
    await _prefs.setString(_playlistsKey, playlistsJson);
  }

  Future<void> createPlaylist(String name) async {
    if (!_playlists.containsKey(name)) {
      _playlists[name] = [];
      await _savePlaylists();
      notifyListeners();
    }
  }

  Future<void> deletePlaylist(String name) async {
    _playlists.remove(name);
    await _savePlaylists();
    notifyListeners();
  }

  Future<void> addTrackToPlaylist(String playlistName, Track track) async {
    if (_playlists.containsKey(playlistName)) {
      if (!_playlists[playlistName]!.contains(track)) {
        _playlists[playlistName]!.add(track);
        await _savePlaylists();
        notifyListeners();
      }
    }
  }

  Future<void> removeTrackFromPlaylist(String playlistName, Track track) async {
    if (_playlists.containsKey(playlistName)) {
      _playlists[playlistName]!.remove(track);
      await _savePlaylists();
      notifyListeners();
    }
  }

  Future<void> reorderPlaylist(String playlistName, int oldIndex, int newIndex) async {
    if (_playlists.containsKey(playlistName)) {
      final tracks = _playlists[playlistName]!;
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final track = tracks.removeAt(oldIndex);
      tracks.insert(newIndex, track);
      await _savePlaylists();
      notifyListeners();
    }
  }

  bool isTrackInPlaylist(String playlistName, Track track) {
    return _playlists[playlistName]?.contains(track) ?? false;
  }

  List<Track> getPlaylistTracks(String playlistName) {
    return _playlists[playlistName] ?? [];
  }

  Future<void> renamePlaylist(String oldName, String newName) async {
    if (!_playlists.containsKey(oldName)) {
      throw Exception('La playlist n\'existe pas');
    }
    if (_playlists.containsKey(newName)) {
      throw Exception('Une playlist avec ce nom existe déjà');
    }

    final tracks = _playlists[oldName]!;
    _playlists.remove(oldName);
    _playlists[newName] = tracks;
    await _savePlaylists();
    notifyListeners();
  }
} 