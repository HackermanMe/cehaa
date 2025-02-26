import 'dart:convert';
import 'package:http/http.dart' as http;

class MusicBrainzService {
  static const String baseUrl = 'https://musicbrainz.org/ws/2';
  static const String userAgent = 'CehaaMusic/1.0.0';

  Future<Map<String, dynamic>> searchArtist(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/artist?query=$query&fmt=json'),
      headers: {'User-Agent': userAgent},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la recherche d\'artiste');
    }
  }

  Future<Map<String, dynamic>> getArtistDetails(String mbid) async {
    final response = await http.get(
      Uri.parse('$baseUrl/artist/$mbid?inc=releases+url-rels&fmt=json'),
      headers: {'User-Agent': userAgent},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des détails de l\'artiste');
    }
  }

  Future<Map<String, dynamic>> getAlbumDetails(String mbid) async {
    final response = await http.get(
      Uri.parse('$baseUrl/release/$mbid?inc=recordings+artist-credits&fmt=json'),
      headers: {'User-Agent': userAgent},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des détails de l\'album');
    }
  }
} 