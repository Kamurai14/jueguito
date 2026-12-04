import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jueguito/config/api_config.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ServicioMultiplayer {
  WebSocketChannel? _canal;
  String? usuarioActual;
  StreamController<dynamic>? _controladorStream;

  final _almacenamientoSeguro = const FlutterSecureStorage();
  final ValueNotifier<bool> estaConectado = ValueNotifier<bool>(true);

  Stream<dynamic>? get streamMensajes => _controladorStream?.stream;

  Future<bool> conectar({String? nombreInvitado}) async {
    try {
      String urlFinal;

      if (nombreInvitado != null) {
        urlFinal = '${ApiConfig.wsUrl}?invitado=$nombreInvitado';
        usuarioActual = nombreInvitado;
      } else {
        final token = await _almacenamientoSeguro.read(key: 'jwt_token');
        if (token == null) return false;
        urlFinal = '${ApiConfig.wsUrl}?token=$token';
        usuarioActual = await _almacenamientoSeguro.read(key: 'usuario_actual');
      }

      _canal = WebSocketChannel.connect(Uri.parse(urlFinal));
      _controladorStream = StreamController<dynamic>.broadcast();
      estaConectado.value = true;

      _canal!.stream.listen(
        (mensaje) {
          if (!estaConectado.value) estaConectado.value = true;
          _controladorStream?.add(mensaje);
        },
        onDone: () {
          estaConectado.value = false;
          _controladorStream?.add(jsonEncode({
            'tipo': 'desconexion_local',
            'razon': 'Se perdió la conexión con el servidor.',
          }));
        },
        onError: (error) {
          estaConectado.value = false;
          _controladorStream?.add(jsonEncode({
            'tipo': 'desconexion_local',
            'razon': 'Error de red inesperado.',
          }));
        },
      );

      return true;
    } catch (e) {
      estaConectado.value = false;
      return false;
    }
  }

  void crearSala(String mapa, {bool esCompetitiva = false}) {
    _enviar({
      'accion': 'crear_sala',
      'mapa': mapa,
      'esCompetitiva': esCompetitiva,
    });
  }

  void buscarPartida({String mapa = 'mapa1', bool esCompetitiva = false}) {
    _enviar({
      'accion': 'buscar_partida',
      'mapa': mapa,
      'esCompetitiva': esCompetitiva,
    });
  }

  void unirseSala(String codigo) {
    _enviar({'accion': 'unirse_sala', 'codigo': codigo});
  }

  void iniciarPartida() {
    _enviar({'accion': 'iniciar_partida'});
  }

  void enviarJugada(Map<String, dynamic> datosJugada) {
    datosJugada['accion'] = 'jugada';
    _enviar(datosJugada);
  }

  void reclamarZona(String idZona, int turnoLocal) {
    _enviar({
      'accion': 'reclamar_zona',
      'idZona': idZona,
      'turno': turnoLocal,
    });
  }

  void rendirse() {
    _enviar({'accion': 'rendirse'});
    desconectar();
  }

  void _enviar(Map<String, dynamic> datos) {
    if (_canal != null) {
      _canal!.sink.add(jsonEncode(datos));
    }
  }

  void desconectar() {
    estaConectado.value = false;
    _canal?.sink.close();
    _canal = null;

    _controladorStream?.close();
    _controladorStream = null;
  }

  void declararListo() {
    _enviar({'accion': 'listo_para_jugar'});
  }

  void tirarDadosGlobales() {
    _enviar({'accion': 'tirar_dados'});
  }

  void terminarTurno(List<int?> tablero, int puntuacion) {
    _enviar({
      'accion': 'terminar_turno',
      'tablero': tablero,
      'puntuacion': puntuacion,
    });
  }

  void declararVictoria(int puntuacion) {
    _enviar({'accion': 'declarar_victoria', 'puntuacion': puntuacion});
  }

  void solicitarRevancha() {
    _enviar({'accion': 'solicitar_revancha'});
  }
}