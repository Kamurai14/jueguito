import 'package:flutter/material.dart';
import 'package:jueguito/juego_state.dart';
import 'package:jueguito/servicios/servicio_multiplayer.dart';
import 'package:jueguito/ui/mini_tablero.dart';

class VistaResultados extends StatelessWidget {
  final JuegoTerminado estado;
  final ServicioMultiplayer? servicioRed;
  final bool votoRevancha;
  final int votosRevancha;
  final int totalJugadoresRevancha;
  final VoidCallback onSolicitarRevancha;

  const VistaResultados({
    super.key,
    required this.estado,
    required this.servicioRed,
    required this.votoRevancha,
    required this.votosRevancha,
    required this.totalJugadoresRevancha,
    required this.onSolicitarRevancha,
  });

  @override
  Widget build(BuildContext context) {
    final bool tienePodio =
        estado.rankingFinal != null && estado.rankingFinal!.isNotEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: estado.esVictoria
                      ? const [
                          Color(0xFFFFD166),
                          Color(0xFFFFB703),
                          Color(0xFFFF6B00),
                        ]
                      : const [Colors.white, Colors.white70],
                ).createShader(bounds),
                child: Text(
                  estado.esVictoria ? '¡VICTORIA!' : 'FIN DEL JUEGO',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                estado.mensaje,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              if (tienePodio)
                Expanded(
                  child: ListView.builder(
                    itemCount: estado.rankingFinal!.length,
                    itemBuilder: (context, index) {
                      final jugador = estado.rankingFinal![index];
                      final bool esPrimero = index == 0;

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 7),
                        padding: const EdgeInsets.all(14.0),
                        decoration: BoxDecoration(
                          color: esPrimero
                              ? Colors.amber.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: esPrimero
                                ? Colors.amber.withValues(alpha: 0.8)
                                : Colors.white.withValues(alpha: 0.1),
                            width: esPrimero ? 2 : 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              '#${index + 1}',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: esPrimero ? Colors.amber : Colors.white54,
                              ),
                            ),
                            const SizedBox(width: 14),
                            MiniTablero(
                              valores: jugador['tablero'] ?? [],
                              capa: estado.tablero.capa,
                              tamanoCasilla: 9.0,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    jugador['usuario'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    '${jugador['puntuacion']} pts',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  if (jugador['rango'] != null) ...[
                                    const SizedBox(height: 4),
                                    _buildResumenRango(jugador['rango'] as Map),
                                  ],
                                ],
                              ),
                            ),
                            if (esPrimero)
                              const Icon(
                                Icons.emoji_events_rounded,
                                color: Colors.amber,
                                size: 38,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        estado.esVictoria
                            ? Icons.emoji_events_rounded
                            : Icons.sentiment_dissatisfied_rounded,
                        size: 96,
                        color: estado.esVictoria ? Colors.amber : Colors.white38,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Text(
                          'Puntuación Final: ${estado.puntuacionFinal}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (estado.cambioRangoPropio != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.amber, width: 1.5),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${estado.cambioRangoPropio!['nombreNivel']} (${estado.cambioRangoPropio!['elo'] ?? estado.cambioRangoPropio!['puntos'] ?? 0} Elo)',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '+${estado.cambioRangoPropio!['cambioElo'] ?? estado.cambioRangoPropio!['cambioPuntos'] ?? 0} Elo',
                                style: const TextStyle(
                                  color: Colors.greenAccent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (estado.cambioRangoPropio!['subioDeNivel'] == true)
                                const Padding(
                                  padding: EdgeInsets.only(top: 6.0),
                                  child: Text(
                                    '¡SUBISTE DE RANGO!',
                                    style: TextStyle(
                                      color: Colors.amber,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              if (servicioRed != null && tienePodio) ...[
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    icon: Icon(
                      votoRevancha
                          ? Icons.hourglass_top_rounded
                          : Icons.replay_rounded,
                    ),
                    label: Text(
                      votoRevancha
                          ? 'ESPERANDO REVANCHA ($votosRevancha/$totalJugadoresRevancha)...'
                          : 'REVANCHA',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: votoRevancha
                          ? Colors.white12
                          : const Color(0xFF00A8E8),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: votoRevancha ? null : onSolicitarRevancha,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B00), Color(0xFFE30059)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B00).withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.home_rounded),
                  label: const Text(
                    'VOLVER AL MENÚ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    servicioRed?.desconectar();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumenRango(Map rango) {
    final int eloNuevo = rango['elo'] ?? rango['puntos'] ?? 0;
    final int cambio = rango['cambioElo'] ?? rango['cambioPuntos'] ?? 0;
    final String textoCambio = cambio >= 0 ? '+$cambio Elo' : '$cambio Elo';
    final bool subio = rango['subioDeNivel'] == true;
    final bool bajo = rango['bajoDeNivel'] == true;

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${rango['nombreNivel']} ($eloNuevo Elo)',
          style: const TextStyle(fontSize: 13, color: Colors.white70),
        ),
        Text(
          textoCambio,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: cambio >= 0 ? Colors.greenAccent : Colors.redAccent,
          ),
        ),
        if (subio)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              '¡ASCENSO!',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        if (bajo)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.redAccent),
            ),
            child: const Text(
              'DESCENSO',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ),
      ],
    );
  }
}