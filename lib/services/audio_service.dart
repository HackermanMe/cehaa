import 'dart:io';
import 'dart:async';

import 'package:cehaa/models/track.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:rxdart/rxdart.dart';
import 'package:http/http.dart' as http;

class AudioService extends ChangeNotifier {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  
  AudioPlayer? _player;
  bool _isInitialized = false;
  final BehaviorSubject<Duration> _position = BehaviorSubject<Duration>();
  final BehaviorSubject<Duration?> _duration = BehaviorSubject<Duration?>();
  final BehaviorSubject<bool> _isPlaying = BehaviorSubject<bool>.seeded(false);
  Track? _currentTrack;
  List<Track> _playlist = [];
  int _currentIndex = 0;
  List<Track> _recentlyPlayed = [];

  AudioService._internal() {
    _initializePlayer();
  }

  Track? get currentTrack => _currentTrack;
  List<Track> get playlist => _playlist;
  List<Track> get recentlyPlayed => _recentlyPlayed;
  Stream<Duration> get position => _position.stream;
  Stream<Duration?> get duration => _duration.stream;
  Stream<bool> get isPlaying => _isPlaying.stream;

  Future<void> _initializePlayer() async {
    if (_isInitialized && _player != null) return;
    
    try {
      if (_player != null) {
        await _player!.dispose();
      }
      
      _player = AudioPlayer();
      await _player!.setAudioSource(
        ConcatenatingAudioSource(children: []),
        preload: false,
      );
      
      _setupPlayerListeners();
      _isInitialized = true;
    } catch (e) {
      print('Erreur lors de l\'initialisation du player: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  void _setupPlayerListeners() {
    _player!.positionStream.listen((position) => _position.add(position));
    _player!.durationStream.listen((duration) => _duration.add(duration));
    _player!.playingStream.listen((playing) => _isPlaying.add(playing));
    _player!.currentIndexStream.listen((index) {
      if (index != null && _playlist.isNotEmpty) {
        _currentIndex = index;
        _currentTrack = _playlist[index];
        notifyListeners();
      }
    });

    _player!.playbackEventStream.listen(
      (event) {},
      onError: (Object e, StackTrace stackTrace) {
        print('Erreur de lecture: $e');
        _handlePlaybackError();
      },
    );
  }

  void _handlePlaybackError() {
    if (_currentTrack != null) {
      print('Gestion de l\'erreur de lecture pour: ${_currentTrack!.title}');
      _retryPlayback();
    }
  }

  Future<void> _retryPlayback() async {
    if (_currentTrack != null) {
      try {
        print('Tentative de reprise de la lecture...');
        await Future.delayed(const Duration(seconds: 1));
        await playTrack(_currentTrack!);
        print('Reprise de la lecture réussie');
      } catch (e) {
        print('Échec de la reprise de lecture: $e');
      }
    }
  }

  Future<bool> _isUrlValid(String url) async {
    if (url.isEmpty) {
      print('URL vide détectée');
      return false;
    }

    try {
      print('Vérification de l\'URL: $url');
      final uri = Uri.parse(url);
      if (!uri.hasScheme || !uri.hasAuthority) {
        print('URL invalide: schéma ou autorité manquant');
        return false;
      }

      // Headers spécifiques pour Deezer
      final headers = {
        'User-Agent': 'Mozilla/5.0',
        'Accept': '*/*',
        'Accept-Encoding': 'gzip, deflate, br',
        'Connection': 'keep-alive',
        'Origin': 'https://www.deezer.com',
        'Referer': 'https://www.deezer.com/',
      };

      final response = await http.head(
        uri,
        headers: uri.host.contains('deezer') ? headers : null,
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('Timeout lors de la vérification de l\'URL');
          throw TimeoutException('La vérification de l\'URL a pris trop de temps');
        },
      );

      print('Code de statut HTTP: ${response.statusCode}');
      return response.statusCode >= 200 && response.statusCode < 300;
    } on TimeoutException catch (e) {
      print('Timeout: $e');
      return false;
    } catch (e) {
      print('Erreur lors de la vérification de l\'URL: $e');
      return false;
    }
  }

  Future<void> initialize() async {
    await _initializePlayer();
  }

  Future<void> playTrack(Track track) async {
    try {
      if (!_isInitialized || _player == null) {
        await _initializePlayer();
      }

      if (track.url.isEmpty) {
        throw Exception('URL audio manquante');
      }

      // Headers spécifiques pour Deezer
      final headers = {
        'User-Agent': 'Mozilla/5.0',
        'Accept': '*/*',
        'Accept-Encoding': 'gzip, deflate, br',
        'Connection': 'keep-alive',
        'Origin': 'https://www.deezer.com',
        'Referer': 'https://www.deezer.com/',
      };

      final uri = Uri.parse(track.url);
      final needsDeezerHeaders = uri.host.contains('deezer');

      if (_currentTrack?.id == track.id && _player!.playing) {
        await _player!.pause();
        return;
      } else if (_currentTrack?.id == track.id) {
        await _player!.play();
        return;
      }

      _currentTrack = track;
      
      // Ajouter le morceau à l'historique des titres récemment écoutés
      if (!_recentlyPlayed.any((t) => t.id == track.id)) {
        _recentlyPlayed.insert(0, track);
        // Limiter la liste à 10 titres
        if (_recentlyPlayed.length > 10) {
          _recentlyPlayed = _recentlyPlayed.sublist(0, 10);
        }
      }
      
      final mediaItem = MediaItem(
        id: track.id,
        title: track.title,
        artist: track.artist,
        artUri: Uri.parse(track.albumArt),
        album: track.album,
        duration: track.duration,
      );

      _playlist = [track];
      _currentIndex = 0;

      await _player!.stop();
      
      try {
        await _player!.setAudioSource(
          AudioSource.uri(
            Uri.parse(track.url),
            tag: mediaItem,
            headers: needsDeezerHeaders ? headers : null,
          ),
          preload: false,
        );
        
        _player!.play().then((_) {
          _player!.load();
        });
        
      } catch (e) {
        print('Erreur lors du chargement de la source audio: $e');
        _handlePlaybackError();
        rethrow;
      }
      
      notifyListeners();
    } catch (e) {
      print('Erreur de lecture: $e');
      rethrow;
    }
  }

  Future<void> playAlbum(List<Track> tracks, {int initialIndex = 0}) async {
    try {
      if (!_isInitialized || _player == null) {
        await _initializePlayer();
      }

      _playlist = tracks;
      _currentIndex = initialIndex;
      _currentTrack = tracks[initialIndex];
      
      // Headers spécifiques pour Deezer
      final headers = {
        'User-Agent': 'Mozilla/5.0',
        'Accept': '*/*',
        'Accept-Encoding': 'gzip, deflate, br',
        'Connection': 'keep-alive',
        'Origin': 'https://www.deezer.com',
        'Referer': 'https://www.deezer.com/',
      };

      final playlist = ConcatenatingAudioSource(
        children: tracks.map((track) {
          final mediaItem = MediaItem(
            id: track.id,
            title: track.title,
            artist: track.artist,
            artUri: Uri.parse(track.albumArt),
            album: track.album,
            duration: track.duration,
          );
          final uri = Uri.parse(track.url);
          final needsDeezerHeaders = uri.host.contains('deezer');
          
          return AudioSource.uri(
            Uri.parse(track.url),
            tag: mediaItem,
            headers: needsDeezerHeaders ? headers : null,
          );
        }).toList(),
      );

      await _player!.stop();
      await _player!.setAudioSource(playlist, initialIndex: initialIndex);
      await _player!.play();
      notifyListeners();
    } catch (e) {
      print('Erreur de lecture de l\'album: $e');
      rethrow;
    }
  }

  Future<void> togglePlay() async {
    if (_player!.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> play() async {
    await _player!.play();
  }

  Future<void> pause() async {
    await _player!.pause();
  }

  Future<void> stop() async {
    await _player!.stop();
    _currentTrack = null;
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    await _player!.seek(position);
  }

  Future<void> skipToNext() async {
    if (_playlist.isEmpty) return;
    await _player!.seekToNext();
  }

  Future<void> skipToPrevious() async {
    if (_playlist.isEmpty) return;
    await _player!.seekToPrevious();
  }

  Future<void> setLoopMode(LoopMode mode) async {
    await _player!.setLoopMode(mode);
  }

  Future<void> setShuffleModeEnabled(bool enabled) async {
    await _player!.setShuffleModeEnabled(enabled);
  }


  Future<void> setVolume(double volume) async {
    await _player!.setVolume(volume);
  }  

  @override
  void dispose() {
    _player?.dispose();
    _position.close();
    _duration.close();
    _isPlaying.close();
    _isInitialized = false;
    _player = null;
    super.dispose();
  }



  // Récupérer les paroles depuis l'API lyrics.ovh
  Future<String?> getLyrics(String artist, String title) async {
    try {
      final client = HttpClient();
      final request = await client.getUrl(
        Uri.parse('https://api.lyrics.ovh/v1/$artist/$title'),
      );
      final response = await request.close();
      final contents = await response.transform(utf8.decoder).join();

      if (response.statusCode == 200) {
        final data = json.decode(contents);
        return data['lyrics'] as String?;
      }
    } catch (e) {
      print('Erreur lors de la récupération des paroles: $e');
    }
    return null;
  }

  void toggleShuffle() {
    _player!.setShuffleModeEnabled(!_player!.shuffleModeEnabled);
  }

  void toggleRepeat() {
    _player!.setLoopMode(_player!.loopMode == LoopMode.all ? LoopMode.off : LoopMode.all);
  }

  void loadAndPlay(String url, {required String title, required String artist}) {
    _player!.setAudioSource(AudioSource.uri(Uri.parse(url)));
    _player!.play();
  }
}