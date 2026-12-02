import 'package:flutter/material.dart';
import 'package:jueguito/capa_zonas.dart';
import 'package:jueguito/juego_state.dart';
import 'package:jueguito/ui/mini_tablero.dart';

class PanelRivales extends StatelessWidget {
  final JuegoEnProgreso estado;

  const PanelRivales({super.key, required this.estado});

  void _mostrarZoomTablero(
    BuildContext context,
    String nombreRival,
    List<dynamic> tableroRival,
    int puntosRival,
    CapaZonas capa,
  ) {
    final double anchoDisponible = MediaQuery.of(context).size.width * 0.75;
    final double tamanoCasilla = (anchoDisponible / 7).clamp(24.0, 42.0);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF141B24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.15), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreRival,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '$puntosRival pts',
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: MiniTablero(
                  valores: tableroRival,
                  capa: capa,
                  tamanoCasilla: tamanoCasilla,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Toca afuera para cerrar',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (estado.tablerosRivales.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 124,
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: estado.tablerosRivales.length,
        itemBuilder: (context, index) {
          final String rival = estado.tablerosRivales.keys.elementAt(index);
          final List<dynamic> tableroRival = estado.tablerosRivales[rival] ?? [];
          final int puntosRival = estado.puntuacionesRivales[rival] ?? 0;

          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _mostrarZoomTablero(
                  context,
                  rival,
                  tableroRival,
                  puntosRival,
                  estado.tablero.capa,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MiniTablero(
                        valores: tableroRival,
                        capa: estado.tablero.capa,
                        tamanoCasilla: 8.5,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        rival,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '$puntosRival pts',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}