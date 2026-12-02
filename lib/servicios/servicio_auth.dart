import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:jueguito/config/api_config.dart';

class ServicioAuth {
  final _almacenamientoSeguro = const FlutterSecureStorage();

  Future< Map<String, dynamic> > registrar(String usuario, String password) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/registro');
      final respuesta = await http
          .post(
            url,
            body: jsonEncode({'usuario': usuario, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('El servidor tardó demasiado en responder'),
          );

      final datos = jsonDecode(respuesta.body);

      if (respuesta.statusCode == 200) {
        return {'exito': true, 'mensaje': datos['mensaje']};
      } else {
        return {'exito': false, 'mensaje': datos['error'] ?? 'Error desconocido'};
      }
    } catch (e) {
      return {'exito': false, 'mensaje': 'Error de conexión con el servidor'};
    }
  }

  Future< Map<String, dynamic> > login(String usuario, String password) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/login');
      final respuesta = await http
          .post(
            url,
            body: jsonEncode({'usuario': usuario, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('El servidor tardó demasiado en responder'),
          );

      final datos = jsonDecode(respuesta.body);

      if (respuesta.statusCode == 200) {
        await _almacenamientoSeguro.write(key: 'jwt_token', value: datos['token']);
        await _almacenamientoSeguro.write(key: 'usuario_actual', value: usuario);
        return {'exito': true, 'token': datos['token']};
      } else {
        return {'exito': false, 'mensaje': datos['error'] ?? 'Credenciales inválidas'};
      }
    } catch (e) {
      debugPrint('Error en login: $e');
      return {'exito': false, 'mensaje': 'Fallo interno: $e'};
    }
  }

  Future<bool> tieneSesionActiva() async {
    final String? token = await _almacenamientoSeguro.read(key: 'jwt_token');
    return token != null;
  }

  Future<void> cerrarSesion() async {
    await _almacenamientoSeguro.delete(key: 'jwt_token');
    await _almacenamientoSeguro.delete(key: 'usuario_actual');
  }

  Future< Map<String, dynamic> > borrarCuenta() async {
    try {
      final String? token = await _almacenamientoSeguro.read(key: 'jwt_token');
      if (token == null) return {'exito': false, 'mensaje': 'No hay sesión activa'};

      final url = Uri.parse('${ApiConfig.baseUrl}/borrar-cuenta');
      final respuesta = await http
          .delete(
            url,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('El servidor tardó demasiado en responder'),
          );

      if (respuesta.statusCode == 200) {
        await cerrarSesion();
        return {'exito': true};
      } else {
        final datos = jsonDecode(respuesta.body);
        return {'exito': false, 'mensaje': datos['error'] ?? 'Error al borrar cuenta'};
      }
    } catch (e) {
      return {'exito': false, 'mensaje': 'Error de conexión con el servidor'};
    }
  }

  Future<String?> obtenerUsuarioActual() async {
    return await _almacenamientoSeguro.read(key: 'usuario_actual');
  }

  Future< Map<String, dynamic>? > obtenerPerfil() async {
    try {
      final String? token = await _almacenamientoSeguro.read(key: 'jwt_token');
      if (token == null) return null;

      final url = Uri.parse('${ApiConfig.baseUrl}/perfil');
      final respuesta = await http
          .get(
            url,
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('El servidor tardó demasiado en responder'),
          );

      if (respuesta.statusCode == 200) {
        return jsonDecode(respuesta.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>> obtenerHallOfFame() async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/hall-of-fame');
      final respuesta = await http.get(url).timeout(
            const Duration(seconds: 10),
            onTimeout: () =>
                throw TimeoutException('El servidor tardó demasiado en responder'),
          );

      if (respuesta.statusCode == 200) {
        return jsonDecode(respuesta.body) as List<dynamic>;
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}