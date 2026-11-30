import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum TipoSonido {
  dados('sonidos/dados.mp3'),
  zonaGanada('sonidos/zona_ganada.mp3'),
  zonaPerdida('sonidos/zona_perdida.mp3'),
  victoria('sonidos/victoria.mp3'),
  derrota('sonidos/derrota.mp3');

  final String ruta;
  const TipoSonido(this.ruta);
}

class ServicioSonidos {
  static final ServicioSonidos _instancia = ServicioSonidos._interno();
  factory ServicioSonidos() => _instancia;

  ServicioSonidos._interno() {
    try {
      _esTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      _esTest = false;
    }

    if (!_esTest) {
      _player = AudioPlayer();
    }
  }

  AudioPlayer? _player;
  bool _esTest = false;
  bool silenciado = false;

  Future<void> reproducir(TipoSonido sonido) async {
    if (_esTest || silenciado || _player == null) return;

    try {
      await _player!.stop();
      await _player!.play(AssetSource(sonido.ruta));
    } catch (e) {
      debugPrint('No se pudo reproducir ${sonido.ruta}: $e');
    }
  }
}