import 'package:flutter/foundation.dart';

enum SearchResultType { track, artist, album }

class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String albumArt;
  final String url;
  final Duration? duration;
  final SearchResultType type;

  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumArt,
    required this.url,
    this.duration,
    this.type = SearchResultType.track,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    print('Données JSON reçues: $json'); // Debug print

    String? url;
    // Priorité à l'URL audio de Jamendo
    if (json['audio'] != null) {
      url = json['audio'].toString();
    } else if (json['preview'] != null) {
      url = json['preview'].toString();
    } else if (json['url'] != null) {
      url = json['url'].toString();
    } else if (json['stream_url'] != null) {
      url = json['stream_url'].toString();
    }

    // Déterminer le type de résultat
    SearchResultType type = SearchResultType.track;
    if (json['type'] != null) {
      switch (json['type'].toString().toLowerCase()) {
        case 'artist':
          type = SearchResultType.artist;
          break;
        case 'album':
          type = SearchResultType.album;
          break;
        default:
          type = SearchResultType.track;
      }
    }

    // Vérifier si l'URL est une chaîne vide ou null
    if (url == null || url.trim().isEmpty) {
      print(
          'Attention: URL manquante pour la piste ${json['title'] ?? json['name']}');
      return Track(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? json['name']?.toString() ?? '',
        artist: json['artist'] is Map
            ? json['artist']['name']?.toString() ?? ''
            : json['artist_name']?.toString() ??
                json['artist']?.toString() ??
                '',
        album: json['album'] is Map
            ? json['album']['title']?.toString() ?? ''
            : json['album']?.toString() ?? 'Album inconnu',
        albumArt: json['image']?.toString() ??
            (json['album'] is Map
                ? json['album']['cover_medium']?.toString()
                : null) ??
            'https://picsum.photos/200',
        url: '',
        duration: json['duration'] != null
            ? Duration(seconds: int.tryParse(json['duration'].toString()) ?? 0)
            : null,
        type: type,
      );
    }

    // Vérifier si l'URL commence par http:// ou https://
    if (!url.startsWith('http')) {
      url = 'https:$url';
    }

    print('URL extraite: $url'); // Debug print

    return Track(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['name']?.toString() ?? '',
      artist: json['artist'] is Map
          ? json['artist']['name']?.toString() ?? ''
          : json['artist_name']?.toString() ?? json['artist']?.toString() ?? '',
      album: json['album'] is Map
          ? json['album']['title']?.toString() ?? ''
          : json['album']?.toString() ?? 'Album inconnu',
      albumArt: json['image']?.toString() ??
          (json['album'] is Map
              ? json['album']['cover_medium']?.toString()
              : null) ??
          'https://picsum.photos/200',
      url: url,
      duration: json['duration'] != null
          ? Duration(seconds: int.tryParse(json['duration'].toString()) ?? 0)
          : null,
      type: type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'albumArt': albumArt,
      'url': url,
      'duration': duration?.inSeconds,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Track && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
