import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'dart:convert';

class CacheService {
  static const int maxCacheSize = 500 * 1024 * 1024; // 500 MB
  static const Duration maxCacheAge = Duration(days: 7);

  Future<String> getCachedFilePath(String url, String type) async {
    final cacheDir = await _getCacheDirectory(type);
    final fileName = _generateFileName(url);
    return '${cacheDir.path}/$fileName';
  }

  Future<File?> getCachedFile(String url, String type) async {
    final filePath = await getCachedFilePath(url, type);
    final file = File(filePath);

    if (await file.exists()) {
      final fileStats = await file.stat();
      if (DateTime.now().difference(fileStats.modified) < maxCacheAge) {
        return file;
      } else {
        await file.delete();
      }
    }
    return null;
  }

  Future<File> cacheFile(String url, String type) async {
    final filePath = await getCachedFilePath(url, type);
    final file = File(filePath);

    if (!await file.exists()) {
      final response = await http.get(Uri.parse(url));
      await file.writeAsBytes(response.bodyBytes);
      await _cleanCache(type);
    }

    return file;
  }

  Future<void> clearCache() async {
    final types = ['images', 'audio'];
    for (final type in types) {
      final cacheDir = await _getCacheDirectory(type);
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
    }
  }

  Future<Directory> _getCacheDirectory(String type) async {
    final appDir = await getTemporaryDirectory();
    final cacheDir = Directory('${appDir.path}/cache/$type');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  String _generateFileName(String url) {
    final bytes = utf8.encode(url);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  Future<void> _cleanCache(String type) async {
    final cacheDir = await _getCacheDirectory(type);
    final files = await cacheDir.list().toList();
    
    int totalSize = 0;
    for (final file in files) {
      if (file is File) {
        totalSize += await file.length();
      }
    }

    if (totalSize > maxCacheSize) {
      files.sort((a, b) {
        final aStats = (a as File).statSync();
        final bStats = (b as File).statSync();
        return aStats.modified.compareTo(bStats.modified);
      });

      for (final file in files) {
        if (totalSize <= maxCacheSize) break;
        if (file is File) {
          final size = await file.length();
          await file.delete();
          totalSize -= size;
        }
      }
    }
  }

  Future<void> prefetchImages(List<String> urls) async {
    for (final url in urls) {
      try {
        await cacheFile(url, 'images');
      } catch (e) {
        print('Erreur lors du préchargement de l\'image: $e');
      }
    }
  }

  Future<void> prefetchAudio(List<String> urls) async {
    for (final url in urls) {
      try {
        await cacheFile(url, 'audio');
      } catch (e) {
        print('Erreur lors du préchargement du son: $e');
      }
    }
  }
} 