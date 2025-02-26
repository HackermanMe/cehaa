class Song {
  final String id;
  final String title;
  final String artist;
  final String url;
  final String? coverUrl;
  final Duration? duration;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    this.coverUrl,
    this.duration,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'url': url,
      'coverUrl': coverUrl,
      'duration': duration?.inMilliseconds,
    };
  }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      url: json['url'] as String,
      coverUrl: json['coverUrl'] as String?,
      duration: json['duration'] != null
          ? Duration(milliseconds: json['duration'] as int)
          : null,
    );
  }
}

class Playlist {
  final String id;
  final String name;
  final String? description;
  final String? coverUrl;
  final List<Song> songs;

  Playlist({
    required this.id,
    required this.name,
    this.description,
    this.coverUrl,
    required this.songs,
  });

  Duration get totalDuration {
    return songs.fold(
      Duration.zero,
      (total, song) => total + (song.duration ?? Duration.zero),
    );
  }

  void addSong(Song song) {
    if (!songs.any((s) => s.id == song.id)) {
      songs.add(song);
    }
  }

  void removeSong(String songId) {
    songs.removeWhere((song) => song.id == songId);
  }

  void reorderSongs(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final Song song = songs.removeAt(oldIndex);
    songs.insert(newIndex, song);
  }

  int get songCount => songs.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'coverUrl': coverUrl,
      'songs': songs.map((song) => song.toJson()).toList(),
    };
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverUrl: json['coverUrl'] as String?,
      songs: (json['songs'] as List)
          .map((songJson) => Song.fromJson(songJson))
          .toList(),
    );
  }
} 