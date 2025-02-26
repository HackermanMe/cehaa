import 'dart:convert';
import 'package:http/http.dart' as http;

class MusicService {
  static const String _deezerBaseUrl = 'https://api.deezer.com';
  static const String _jamendoBaseUrl = 'https://api.jamendo.com/v3.0';
  static const String _jamendoClientId = '3d0418a5'; // Remplacer par votre client ID
  static const String _freeMusicArchiveUrl = 'https://freemusicarchive.org/api';
  static const String _podcastIndexUrl = 'https://api.podcastindex.org/api/1.0';
  static const String _podcastApiKey = 'ZWPYAFW9NHHAXYJYV2MU'; // Clé API PodcastIndex
  static const String _podcastApiSecret = 'Pb5CUV9\$t7u4JHjg#Vk6JEZWf5DHNDrBqf^5s\$h9'; // Secret API PodcastIndex
  Future<Map<String, dynamic>> searchTracks(String query) async {
    try {
      // Essayer d'abord Jamendo
      final jamendoResponse = await http.get(
        Uri.parse('$_jamendoBaseUrl/tracks/?client_id=$_jamendoClientId&format=json&limit=20&search=$query&include=musicinfo&audioformat=mp32'),
      );

      if (jamendoResponse.statusCode == 200) {
        final jamendoData = json.decode(jamendoResponse.body);
        if (jamendoData['results'] != null && (jamendoData['results'] as List).isNotEmpty) {
          return {
            'data': (jamendoData['results'] as List).map((track) => {
              'id': track['id'].toString(),
              'title': track['name'],
              'artist': track['artist_name'],
              'album': 'Jamendo',
              'albumArt': track['image'] ?? 'https://picsum.photos/200',
              'url': track['audio'],
              'duration': track['duration'],
            }).toList(),
          };
        }
      }

      // Si Jamendo ne donne pas de résultats, utiliser Deezer
      final response = await http.get(
        Uri.parse('$_deezerBaseUrl/search?q=$query'),
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      
      throw Exception('Échec de la recherche de musique');
    } catch (e) {
      print('Erreur lors de la recherche: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getJamendoTracks() async {
    final response = await http.get(
      Uri.parse('$_jamendoBaseUrl/tracks/?client_id=$_jamendoClientId&format=json&limit=20&include=musicinfo&audioformat=mp32'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des pistes Jamendo');
    }
  }

  Future<Map<String, dynamic>> getJamendoRadios() async {
    final response = await http.get(
      Uri.parse('$_jamendoBaseUrl/radios/?client_id=$_jamendoClientId&format=json&limit=10'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des radios Jamendo');
    }
  }

  Future<Map<String, dynamic>> getJamendoPlaylists() async {
    final response = await http.get(
      Uri.parse('$_jamendoBaseUrl/playlists/tracks/?client_id=$_jamendoClientId&format=json&limit=10'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des playlists Jamendo');
    }
  }

  Future<Map<String, dynamic>> getCharts() async {
    try {
      final response = await http.get(
        Uri.parse('$_jamendoBaseUrl/tracks/?client_id=$_jamendoClientId&format=json&limit=20&ordering=popularity_total&include=musicinfo&audioformat=mp32'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'tracks': {
            'data': (data['results'] as List).map((track) => {
              'id': track['id'].toString(),
              'title': track['name'],
              'artist': track['artist_name'],
              'album': 'Jamendo',
              'albumArt': track['image'] ?? 'https://picsum.photos/200',
              'url': track['audio'],
              'duration': track['duration'],
            }).toList(),
          }
        };
      }
      throw Exception('Échec de la récupération des charts');
    } catch (e) {
      print('Erreur lors de la récupération des charts: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPodcasts() async {
    try {
      // Pour le moment, retournons des données statiques de test
      return {
        'body': {
          'channels': [
            {
              'id': '1',
              'title': 'Tech News Weekly',
              'description': 'Les dernières actualités tech de la semaine',
              'urls': {
                'logo_image': {
                  'original': 'https://picsum.photos/200'
                }
              }
            },
            {
              'id': '2',
              'title': 'Science Today',
              'description': 'Découvrez les dernières avancées scientifiques',
              'urls': {
                'logo_image': {
                  'original': 'https://picsum.photos/200'
                }
              }
            },
            {
              'id': '3',
              'title': 'Daily Music News',
              'description': 'L\'actualité musicale quotidienne',
              'urls': {
                'logo_image': {
                  'original': 'https://picsum.photos/200'
                }
              }
            }
          ]
        }
      };
    } catch (e) {
      throw Exception('Échec de la récupération des podcasts: $e');
    }
  }
  
  Future<Map<String, dynamic>> getPlaylist(int playlistId) async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/playlist/$playlistId'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération de la playlist');
    }
  }
  
  Future<Map<String, dynamic>> getGenres() async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/genre'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des genres');
    }
  }
  
  Future<Map<String, dynamic>> getGenreArtists(int genreId) async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/genre/$genreId/artists'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des artistes du genre');
    }
  }
  
  Future<Map<String, dynamic>> getTrackDetails(int trackId) async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/track/$trackId'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des détails de la piste');
    }
  }
  
  Future<Map<String, dynamic>> getArtist(int artistId) async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/artist/$artistId'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des informations de l\'artiste');
    }
  }
  
  Future<Map<String, dynamic>> getAlbum(int albumId) async {
    final response = await http.get(
      Uri.parse('$_deezerBaseUrl/album/$albumId'),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Échec de la récupération des informations de l\'album');
    }
  }

  Future<Map<String, dynamic>> getArtistAlbums(String artistName) async {
    try {
      // Rechercher d'abord l'artiste
      final searchResponse = await http.get(
        Uri.parse('$_deezerBaseUrl/search/artist?q=$artistName'),
      );

      if (searchResponse.statusCode == 200) {
        final searchData = json.decode(searchResponse.body);
        if (searchData['data'] != null && searchData['data'].isNotEmpty) {
          final artistId = searchData['data'][0]['id'];
          
          // Récupérer les albums de l'artiste
          final albumsResponse = await http.get(
            Uri.parse('$_deezerBaseUrl/artist/$artistId/albums'),
          );

          if (albumsResponse.statusCode == 200) {
            return json.decode(albumsResponse.body);
          }
        }
      }
      throw Exception('Artiste non trouvé');
    } catch (e) {
      throw Exception('Erreur lors de la récupération des albums: $e');
    }
  }
} 