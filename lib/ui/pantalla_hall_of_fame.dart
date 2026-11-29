import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jueguito/auth_bloc.dart';
import 'package:jueguito/auth_state.dart';
import 'package:jueguito/servicios/servicio_auth.dart';

class PantallaHallOfFame extends StatefulWidget {
  const PantallaHallOfFame({super.key});

  @override
  State<PantallaHallOfFame> createState() => _PantallaHallOfFameState();
}

class _PantallaHallOfFameState extends State<PantallaHallOfFame> {
  List<dynamic> _jugadores = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarRanking();
  }

  Future<void> _cargarRanking() async {
    setState(() => _cargando = true);
    final datos = await ServicioAuth().obtenerHallOfFame();
    if (!mounted) return;
    setState(() {
      _jugadores = datos;
      _cargando = false;
    });
  }

  Color _obtenerColorRango(int nivelIndex) {
    switch (nivelIndex) {
      case 0:
        return const Color(0xFFCD7F32); // Bronce
      case 1:
        return Colors.grey[300]!; // Plata
      case 2:
        return Colors.amber; // Oro
      case 3:
        return Colors.cyanAccent; // Platino
      case 4:
        return Colors.lightBlueAccent; // Diamante
      case 5:
        return Colors.purpleAccent; // Maestro
      case 6:
      default:
        return Colors.redAccent; // Gran Maestro
    }
  }

  Widget _buildPodioTop3(String? usuarioActual) {
    if (_jugadores.isEmpty) return const SizedBox.shrink();

    final primero = _jugadores.isNotEmpty ? _jugadores[0] : null;
    final segundo = _jugadores.length > 1 ? _jugadores[1] : null;
    final tercero = _jugadores.length > 2 ? _jugadores[2] : null;

    Widget columnaPodio(
      Map? jugador, {
      required int puesto,
      required double altura,
      required Color colorMedalla,
    }) {
      if (jugador == null) return const Expanded(child: SizedBox());

      final bool esYo = usuarioActual != null && jugador['usuario'] == usuarioActual;
      final Color colorRango = _obtenerColorRango(jugador['nivelIndex'] ?? 0);

      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                puesto == 1 ? Icons.workspace_premium_rounded : Icons.emoji_events_rounded,
                color: colorMedalla,
                size: puesto == 1 ? 36 : 26,
              ),
              const SizedBox(height: 4),
              Text(
                jugador['usuario'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: esYo ? Colors.amberAccent : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: puesto == 1 ? 15 : 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${jugador['elo']} Elo',
                style: TextStyle(
                  color: colorMedalla,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: altura,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorMedalla.withValues(alpha: 0.35),
                      colorMedalla.withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  border: Border.all(
                    color: colorMedalla.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#$puesto',
                      style: TextStyle(
                        color: colorMedalla,
                        fontSize: puesto == 1 ? 26 : 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (jugador['nombreNivel'] ?? '').toString().toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorRango,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          columnaPodio(segundo, puesto: 2, altura: 92, colorMedalla: Colors.grey[300]!),
          columnaPodio(primero, puesto: 1, altura: 118, colorMedalla: Colors.amber),
          columnaPodio(tercero, puesto: 3, altura: 76, colorMedalla: const Color(0xFFCD7F32)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final String? usuarioActual =
        authState is AuthAutenticado ? authState.usuario : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.leaderboard_rounded, color: Colors.amber, size: 22),
            SizedBox(width: 8),
            Text(
              'Hall of Fame',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Actualizar ranking',
            onPressed: _cargarRanking,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -0.4),
            radius: 1.3,
            colors: [
              Color(0xFF2D210B),
              Color(0xFF15111B),
              Color(0xFF09080E),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: _cargando
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.amber),
                    )
                  : _jugadores.isEmpty
                      ? const Center(
                          child: Text(
                            'Aún no hay jugadores registrados.',
                            style: TextStyle(color: Colors.white60, fontSize: 16),
                          ),
                        )
                      : RefreshIndicator(
                          color: Colors.amber,
                          onRefresh: _cargarRanking,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            children: [
                              _buildPodioTop3(usuarioActual),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 10, left: 4),
                                child: Text(
                                  'CLASIFICACIÓN GLOBAL',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                              ..._jugadores.map((jugador) {
                                final int pos = jugador['posicion'] ?? 0;
                                final int elo = jugador['elo'] ?? 1000;
                                final int nivelIndex = jugador['nivelIndex'] ?? 0;
                                final String nombreNivel =
                                    jugador['nombreNivel'] ?? 'Bronce';
                                final Color colorRango = _obtenerColorRango(nivelIndex);
                                final bool esYo = usuarioActual != null &&
                                    jugador['usuario'] == usuarioActual;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: esYo
                                        ? Colors.amber.withValues(alpha: 0.14)
                                        : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: esYo
                                          ? Colors.amber
                                          : Colors.white.withValues(alpha: 0.1),
                                      width: esYo ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 36,
                                        child: Text(
                                          '#$pos',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            color: pos == 1
                                                ? Colors.amber
                                                : pos == 2
                                                    ? Colors.grey[300]
                                                    : pos == 3
                                                        ? const Color(0xFFCD7F32)
                                                        : Colors.white54,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    jugador['usuario'],
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                if (esYo) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.amber,
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: const Text(
                                                      'TÚ',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w900,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              nombreNivel.toUpperCase(),
                                              style: TextStyle(
                                                color: colorRango,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.35),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: colorRango.withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Text(
                                          '$elo Elo',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
            ),
          ),
        ),
      ),
    );
  }
}