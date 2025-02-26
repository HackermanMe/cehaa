import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';

class FavoritesService extends ChangeNotifier {
  final SharedPreferences _prefs;
  static const String _favoritesKey = 'favorites';
  List<Track> _favorites = [];

  FavoritesService(this._prefs) {
    _loadFavorites();
  }

  List<Track> get favorites => _favorites;

  void _loadFavorites() {
    final favoritesJson = _prefs.getStringList(_favoritesKey) ?? [];
    _favorites = favoritesJson
        .map((json) => Track.fromJson(jsonDecode(json)))
        .toList();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final favoritesJson = _favorites
        .map((track) => jsonEncode(track.toJson()))
        .toList();
    await _prefs.setStringList(_favoritesKey, favoritesJson);
    notifyListeners();
  }

  Future<void> addToFavorites(Track track) async {
    if (!_favorites.contains(track)) {
      _favorites.add(track);
      await _saveFavorites();
    }
  }

  Future<void> removeFromFavorites(Track track) async {
    _favorites.removeWhere((t) => t.id == track.id);
    await _saveFavorites();
  }

  Future<bool> isFavorite(Track track) async {
    return _favorites.any((t) => t.id == track.id);
  }

  Future<void> toggleFavorite(Track track) async {
    if (await isFavorite(track)) {
      await removeFromFavorites(track);
    } else {
      await addToFavorites(track);
    }
  }

  void clearFavorites() {}

  void removeFavorite(Track track) {}
} 