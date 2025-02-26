import 'dart:convert';
import 'package:http/http.dart' as http;

class BandsInTownService {
  static const String baseUrl = 'https://api.deezer.com';

  Future<Map<String, dynamic>> getArtistInfo(String artistName) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search/artist?q=$artistName'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['data'] != null && data['data'].isNotEmpty) {
        final artistId = data['data'][0]['id'];
        final artistResponse = await http.get(
          Uri.parse('$baseUrl/artist/$artistId'),
        );
        
        if (artistResponse.statusCode == 200) {
          return json.decode(artistResponse.body);
        }
      }
      throw Exception('Artiste non trouvé');
    } else {
      throw Exception('Échec de la récupération des informations de l\'artiste');
    }
  }

  Future<List<Map<String, dynamic>>> getArtistEvents(String artistName) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search/artist?q=$artistName'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['data'] != null && data['data'].isNotEmpty) {
        final artistId = data['data'][0]['id'];
        final albumsResponse = await http.get(
          Uri.parse('$baseUrl/artist/$artistId/albums'),
        );
        
        if (albumsResponse.statusCode == 200) {
          final albumsData = json.decode(albumsResponse.body);
          return List<Map<String, dynamic>>.from(albumsData['data']);
        }
      }
      return [];
    } else {
      throw Exception('Échec de la récupération des albums de l\'artiste');
    }
  }
} 