import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  static const bool esProduccion = true;

  static String get baseUrl {
    if (esProduccion) return 'https://servidor-jueguito-brilliant.onrender.com';
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://127.0.0.1:8080';
  }

  static String get wsUrl {
    if (esProduccion) return 'wss://servidor-jueguito-brilliant.onrender.com/ws';
    if (!kIsWeb && Platform.isAndroid) return 'ws://10.0.2.2:8080/ws';
    return 'ws://127.0.0.1:8080/ws';
  }
}