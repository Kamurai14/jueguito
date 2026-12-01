import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jueguito/auth_bloc.dart';
import 'package:jueguito/auth_event.dart';
import 'package:jueguito/auth_state.dart';
import 'package:jueguito/servicios/servicio_auth.dart';
import 'package:jueguito/ui/fondo_animado_brilliant.dart';
import 'package:jueguito/ui/pantalla_seleccion_mapas.dart';
import 'package:jueguito/ui/pantalla_lobby.dart';
import 'package:jueguito/ui/pantalla_reglas.dart';
import 'package:jueguito/ui/pantalla_hall_of_fame.dart';
import 'package:jueguito/ui/tema_juego.dart';

class PantallaMenuPrincipal extends StatefulWidget {
  const PantallaMenuPrincipal({super.key});

  @override
  State<PantallaMenuPrincipal> createState() => _PantallaMenuPrincipalState();
}

class _PantallaMenuPrincipalState extends State<PantallaMenuPrincipal> {
  Map<String, dynamic>? _perfil;
  bool _cargandoPerfil = false;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAutenticado) return;

    setState(() => _cargandoPerfil = true);
    final datos = await ServicioAuth().obtenerPerfil();
    if (!mounted) return;
    setState(() {
      _perfil = datos;
      _cargandoPerfil = false;
    });
  }

  void _confirmarBorrarCuenta() {
    final authBloc = context.read<AuthBloc>();
    final mensajero = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF101C2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿Borrar cuenta?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Esta acción es permanente y perderás todo tu progreso y Elo. ¿Estás seguro?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(dialogContext);
              final res = await ServicioAuth().borrarCuenta();

              if (res['exito'] == true) {
                authBloc.add(CerrarSesionEvent());
                mensajero.showSnackBar(
                  const SnackBar(
                    content: Text('Cuenta eliminada correctamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                mensajero.showSnackBar(
                  SnackBar(
                    content: Text(res['mensaje'] ?? 'No se pudo borrar la cuenta'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Sí, borrar mi cuenta'),
          ),
        ],
      ),
    );
  }

  Widget _buildTarjetaRango() {
    if (_cargandoPerfil) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 20.0),
        child: SizedBox(
          height: 24,
          width: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber),
        ),
      );
    }

    if (_perfil == null) return const SizedBox.shrink();

    final int nivelIndex = _perfil!['nivelIndex'] ?? 0;
    final String nombreNivel = _perfil!['nombreNivel'] ?? 'Bronce';
    final int elo = _perfil!['elo'] ?? _perfil!['puntos'] ?? 0;
    final int eloMin = _perfil!['eloMinimoNivel'] ?? 0;
    final int eloSig = _perfil!['eloSiguienteNivel'] ?? 150;
    final bool esGranMaestro = nivelIndex >= 6;
    final Color colorRango = TemaJuego.obtenerColorRango(nivelIndex);

    final double progreso = esGranMaestro
        ? 1.0
        : ((elo - eloMin) / (eloSig - eloMin)).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1B3D).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorRango.withValues(alpha: 0.75), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: colorRango.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorRango.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.emoji_events, color: colorRango, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RANGO ACTUAL',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        nombreNivel.toUpperCase(),
                        style: TextStyle(
                          color: colorRango,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                esGranMaestro ? '$elo ELO' : '$elo / $eloSig ELO',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (!esGranMaestro) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progreso,
                minHeight: 8,
                backgroundColor: Colors.black45,
                valueColor: AlwaysStoppedAnimation<Color>(colorRango),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBotonMenu({
    required String titulo,
    required String subtitulo,
    required IconData icono,
    required List<Color> colores,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colores,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: colores.first.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icono, color: Colors.white, size: 28),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final bool esAutenticado = authState is AuthAutenticado;
    final String nombreUsuario = authState is AuthAutenticado
        ? authState.usuario
        : (authState is AuthInvitado ? authState.usuario : 'Jugador');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.person_rounded, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Text(
              nombreUsuario,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 28),
            color: const Color(0xFF101C2C),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: (value) {
              if (value == 'cerrar_sesion') {
                context.read<AuthBloc>().add(CerrarSesionEvent());
              } else if (value == 'borrar_cuenta') {
                _confirmarBorrarCuenta();
              }
            },
            itemBuilder: (BuildContext context) => [
              if (esAutenticado)
                const PopupMenuItem(
                  value: 'borrar_cuenta',
                  child: Row(
                    children: [
                      Icon(Icons.delete_forever, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Text(
                        'Borrar Cuenta',
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'cerrar_sesion',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.white70),
                    const SizedBox(width: 8),
                    Text(
                      esAutenticado ? 'Cerrar Sesión' : 'Salir de Invitado',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: FondoAnimadoBrilliant(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [
                          Color(0xFFFFD166),
                          Color(0xFFFF6B00),
                          Color(0xFFE30059),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'BRILLIANT',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'ESTRATEGIA • DADOS • COMPETITIVO',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (esAutenticado) _buildTarjetaRango(),

                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.05,
                      children: [
                        _buildBotonMenu(
                          titulo: 'Un Jugador',
                          subtitulo: 'Práctica offline',
                          icono: Icons.person_rounded,
                          colores: const [Color(0xFF0077B6), Color(0xFF023E8A)],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantallaSeleccionMapas(),
                            ),
                          ),
                        ),
                        _buildBotonMenu(
                          titulo: 'Multijugador',
                          subtitulo: 'Salas privadas',
                          icono: Icons.wifi_rounded,
                          colores: const [Color(0xFFE30059), Color(0xFFFF6B00)],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantallaLobby(esCompetitivo: false),
                            ),
                          ),
                        ),
                        _buildBotonMenu(
                          titulo: 'Competitivo',
                          subtitulo: 'Partidas con Elo',
                          icono: Icons.emoji_events_rounded,
                          colores: const [Color(0xFFFFB703), Color(0xFFFB8500)],
                          onTap: () async {
                            if (!esAutenticado) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Inicia sesión para jugar en modo competitivo.',
                                  ),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PantallaLobby(esCompetitivo: true),
                              ),
                            );
                            _cargarPerfil();
                          },
                        ),
                        _buildBotonMenu(
                          titulo: 'Reglas',
                          subtitulo: 'Cómo jugar',
                          icono: Icons.menu_book_rounded,
                          colores: const [Color(0xFF4CAF50), Color(0xFF1B5E20)],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PantallaReglas(),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PantallaHallOfFame(),
                        ),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.leaderboard_rounded,
                                color: Colors.amber,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hall of Fame',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'Top mejores jugadores por Elo',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.amber,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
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