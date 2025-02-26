import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenWhydService {
  static const String baseUrl = 'https://openwhyd.org/api';

  Future<List<Map<String, dynamic>>> getRecommendations({
    required List<String> genres,
    required List<String> artists,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/hot/'),
      body: json.encode({
        'genres': genres,
        'artists': artists,
      }),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['tracks']);
    } else {
      throw Exception('Échec de la récupération des recommandations');
    }
  }

  Future<List<Map<String, dynamic>>> getHotTracks() async {
    final response = await http.get(Uri.parse('$baseUrl/hot'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['tracks']);
    } else {
      throw Exception('Échec de la récupération des titres populaires');
    }
  }

  Future<List<Map<String, dynamic>>> searchTracks(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search?q=${Uri.encodeComponent(query)}'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Échec de la recherche');
    }
  }
} 