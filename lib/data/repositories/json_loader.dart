import 'dart:convert';

import 'package:flutter/services.dart';

class JsonLoader {
  Future<List<dynamic>> load(String assetPath) async {
    final jsonString = await rootBundle.loadString(assetPath);
    return json.decode(jsonString) as List<dynamic>;
  }
}