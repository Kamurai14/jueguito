import 'package:flutter/material.dart';
import 'package:jueguito/capa_zonas.dart';
import 'package:jueguito/motor_reglas.dart';
import 'package:jueguito/ui/tema_juego.dart';

void mostrarModalReglasMapa(BuildContext context, TipoMapa mapa) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF141B24),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (context) {
      final List<Widget> reglas = [];

      void agregar(String idZona, String simbolo, String desc) {
        final int p1 = MotorReglas.obtenerPuntos(idZona, 1, mapaActual: mapa);
        final int p2 = MotorReglas.obtenerPuntos(idZona, 2, mapaActual: mapa);
        final int p3 = MotorReglas.obtenerPuntos(idZona, 3, mapaActual: mapa);

        if (p1 > 0) {
          final Color color = TemaJuego.obtenerColorZona(idZona, 0);
          reglas.add(_ReglaItem(
            simbolo: simbolo,
            colorBase: color,
            puntos: [p1, p2, p3],
            desc: desc,
          ));
        }
      }

      agregar('AZ1', '=', 'Iguales');
      agregar('MO1', 'XO', 'Máx 2');
      agregar('VE1', '?', 'Libre');
      agregar('AM', '≠', 'Diferentes');
      agregar('RO1', '≠', 'Diferentes');

      if (mapa == TipoMapa.mapa2 || mapa == TipoMapa.mapa3) {
        agregar('BL', '=', 'Iguales');
      } else if (mapa == TipoMapa.mapa4) {
        agregar('NA1', '4-6', 'Solo 4,5,6');
        agregar('NA2', '1-3', 'Solo 1,2,3');
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'GUÍA DE PUNTUACIONES',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: reglas,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
    },
  );
}

class _ReglaItem extends StatelessWidget {
  final String simbolo;
  final Color colorBase;
  final List<int> puntos;
  final String desc;

  const _ReglaItem({
    required this.simbolo,
    required this.colorBase,
    required this.puntos,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colorBase,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white54, width: 2),
            boxShadow: [
              BoxShadow(
                color: colorBase.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            simbolo,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: (colorBase == Colors.white ||
                      colorBase == Colors.yellowAccent[400])
                  ? Colors.black87
                  : Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: puntos
              .map(
                (p) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: colorBase.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: colorBase, width: 1.3),
                  ),
                  child: Text(
                    p.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
      ],
    );
  }
}