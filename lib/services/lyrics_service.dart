import 'dart:convert';
import 'package:http/http.dart' as http;

class LyricsService {
  static const String _baseUrl = 'https://api.lyrics.ovh/v1';

  Future<String?> getLyrics(String artist, String title) async {
    try {
      final encodedArtist = Uri.encodeComponent(artist);
      final encodedTitle = Uri.encodeComponent(title);
      
      final response = await http.get(
        Uri.parse('$_baseUrl/$encodedArtist/$encodedTitle'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['lyrics'] as String?;
      }
    } catch (e) {
      print('Erreur lors de la récupération des paroles: $e');
    }
    return null;
  }

  List<String> parseLyrics(String? lyrics) {
    if (lyrics == null) return [];
    return lyrics
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
  }
} 