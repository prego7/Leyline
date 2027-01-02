import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:leyline/domain/services/file/file_infrastructure.dart';
import 'package:leyline/domain/services/resources_service.dart';

abstract class BaseFileService {
  ResourceService get resources;

  TranslationFileService get translations;

  Future<Map<String, dynamic>> readJson(String assetPath) async {
    // Leyline: parse JSON in a background isolate so the UI does not freeze
    // at startup (database files are a few hundred KB to a megabyte each).
    return Isolate.run(() {
      final file = File(assetPath);
      final jsonString = file.readAsStringSync();
      return jsonDecode(jsonString) as Map<String, dynamic>;
    });
  }

  Future<void> init(String assetPath, {bool noResourcesHaveBeenDownloaded = false});
}
