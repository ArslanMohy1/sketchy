import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'stroke_model.dart';

class SketchStorageService {
  static const String _bgImageFilename = 'digital_sketch_bg.png';
  static const String _strokesPrefsKey = 'digital_sketch_strokes';

  /// Saves the current progress (strokes + optional background image).
  static Future<void> saveProgress(List<Stroke> strokes, Uint8List? bgImageBytes) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Save strokes as JSON
    final strokesJson = strokes.map((s) => s.toJson()).toList();
    await prefs.setString(_strokesPrefsKey, jsonEncode(strokesJson));

    // Save background image to app docs directory
    final appDir = await getApplicationDocumentsDirectory();
    final bgFile = File('${appDir.path}/$_bgImageFilename');
    
    if (bgImageBytes != null) {
      await bgFile.writeAsBytes(bgImageBytes);
    } else {
      if (await bgFile.exists()) {
        await bgFile.delete();
      }
    }
  }

  /// Loads the saved progress. Returns a record with strokes and optional background image bytes.
  static Future<(List<Stroke>, Uint8List?)> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load strokes
    List<Stroke> strokes = [];
    final strokesJsonStr = prefs.getString(_strokesPrefsKey);
    if (strokesJsonStr != null) {
      try {
        final decoded = jsonDecode(strokesJsonStr) as List;
        strokes = decoded.map((e) => Stroke.fromJson(e as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error decoding strokes: $e');
      }
    }

    // Load background image
    Uint8List? bgImageBytes;
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final bgFile = File('${appDir.path}/$_bgImageFilename');
      if (await bgFile.exists()) {
        bgImageBytes = await bgFile.readAsBytes();
      }
    } catch (e) {
      debugPrint('Error loading background image: $e');
    }

    return (strokes, bgImageBytes);
  }
}
