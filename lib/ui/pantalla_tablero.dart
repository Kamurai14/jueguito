import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jueguito/capa_zonas.dart';
import 'package:jueguito/juego_bloc.dart';
import 'package:jueguito/juego_state.dart';
import 'package:jueguito/servicios/servicio_sonidos.dart';
import 'package:jueguito/tablero.dart';
import 'package:jueguito/ui/cabecera_juego.dart';
import 'package:jueguito/ui/cuadricula_tablero.dart';
import 'package:jueguito/ui/panel_controles.dart';
import 'package:jueguito/ui/widgets/modal_reglas_mapa.dart';
import 'package:jueguito/ui/widgets/panel_rivales.dart';
import 'package:jueguito/ui/widgets/vista_resultados.dart';

class PantallaTablero extends StatefulWidget {
  const PantallaTablero({super.key});

  @override
  State<PantallaTablero> createState() => _PantallaTableroState();
}

class _PantallaTableroState extends State<PantallaTablero>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  StreamSubscription? _subscripcionRevancha;

  int _ultimaPuntuacion = 0;
  int _totalReclamosPrevios = 0;

  Timer? _timerFeedback;
  String? _textoFeedbackPuntos;
  bool _mostrarFeedback = false;

  bool _votoRevancha = false;
  int _votosRevancha = 0;
  int _totalJugadoresRevancha = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    final servicio = context.read<JuegoBloc>().servicioRed;
    _subscripcionRevancha = servicio?.streamMensajes?.listen((mensaje) {
      if (!mounted) return;
      final datos = jsonDecode(mensaje);

      if (datos['tipo'] == 'revancha_actualizada') {
        setState(() {
          _votosRevancha = datos['votos'] ?? 0;
          _totalJugadoresRevancha = datos['total'] ?? 0;
        });
      } else if (datos['tipo'] == 'revancha_iniciada') {
        final nombreMapa = datos['mapa'] ?? 'mapa1';
        final mapaElegido = TipoMapa.values.firstWhere(
          (m) => m.name == nombreMapa,
          orElse: () => TipoMapa.mapa1,
        );
        final blocActual = context.read<JuegoBloc>();

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => JuegoBloc(
                Tablero(CapaZonas(mapaElegido)),
                servicioRed: blocActual.servicioRed,
                esAnfitrion: blocActual.esAnfitrion,
              ),
              child: const PantallaTablero(),
            ),
          ),
        );
      }
    });
  }

  void _dispararFeedbackPuntos(int puntosGanados) {
    _timerFeedback?.cancel();
    setState(() {
      _textoFeedbackPuntos = '+$puntosGanados PTS';
      _mostrarFeedback = true;
    });

    _timerFeedback = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() => _mostrarFeedback = false);
      }
    });
  }

  @override
  void dispose() {
    _timerFeedback?.cancel();
    _subscripcionRevancha?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sonidos = ServicioSonidos();
    final servicioRed = context.read<JuegoBloc>().servicioRed;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final salir = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF141B24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.35)),
            ),
            title: const Text(
              '¿Abandonar partida?',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'Si te sales ahora perderás la partida y se le dará la victoria a tus rivales.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar', style: TextStyle(color: Colors.white54)),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Sí, rendirme'),
              ),
            ],
          ),
        );

        if (salir == true && context.mounted) {
          servicioRed?.rendirse();
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        key: const Key('pantalla_tablero_scaffold'),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'BRILLIANT',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 2.5,
              fontSize: 20,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                sonidos.silenciado
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
              ),
              tooltip: sonidos.silenciado ? 'Activar sonido' : 'Silenciar',
              onPressed: () {
                setState(() {
                  sonidos.silenciado = !sonidos.silenciado;
                });
              },
            ),
            BlocBuilder<JuegoBloc, JuegoState>(
              builder: (context, state) {
                return IconButton(
                  icon: const Icon(Icons.help_outline_rounded),
                  tooltip: 'Ver reglas y puntos',
                  onPressed: () {
                    mostrarModalReglasMapa(context, state.tablero.capa.tipoMapa);
                  },
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, -0.2),
              radius: 1.3,
              colors: [
                Color(0xFF1B2430),
                Color(0xFF10151C),
                Color(0xFF080B0F),
              ],
            ),
          ),
          child: SafeArea(
            child: BlocConsumer<JuegoBloc, JuegoState>(
              listenWhen: (previous, current) => previous != current,
              listener: (context, state) {
                if (state is JuegoEnProgreso) {
                  final int totalReclamosActual = state.estadoZonasGlobal.values
                      .fold(0, (suma, valor) => suma + valor);

                  if (state.puntuacion > _ultimaPuntuacion) {
                    final ganancia = state.puntuacion - _ultimaPuntuacion;
                    sonidos.reproducir(TipoSonido.zonaGanada);
                    _dispararFeedbackPuntos(ganancia);
                  } else if (totalReclamosActual > _totalReclamosPrevios) {
                    sonidos.reproducir(TipoSonido.zonaPerdida);
                  }

                  _ultimaPuntuacion = state.puntuacion;
                  _totalReclamosPrevios = totalReclamosActual;
                } else if (state is JuegoTerminado) {
                  sonidos.reproducir(
                    state.esVictoria ? TipoSonido.victoria : TipoSonido.derrota,
                  );
                }
              },
              builder: (context, state) {
                if (state is JuegoTerminado) {
                  return VistaResultados(
                    estado: state,
                    servicioRed: servicioRed,
                    votoRevancha: _votoRevancha,
                    votosRevancha: _votosRevancha,
                    totalJugadoresRevancha: _totalJugadoresRevancha,
                    onSolicitarRevancha: () {
                      setState(() => _votoRevancha = true);
                      servicioRed?.solicitarRevancha();
                    },
                  );
                }

                return Stack(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (servicioRed != null)
                          ValueListenableBuilder<bool>(
                            valueListenable: servicioRed.estaConectado,
                            builder: (context, conectado, _) {
                              if (conectado) return const SizedBox.shrink();
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orangeAccent.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.orangeAccent),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.orangeAccent,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Conexión inestable. Intentando reconectar...',
                                      style: TextStyle(
                                        color: Colors.orangeAccent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: CabeceraJuego(state: state),
                        ),
                        if (state is JuegoEnProgreso) PanelRivales(estado: state),
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 6.0,
                                ),
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.45),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: CuadriculaTablero(
                                  state: state,
                                  animController: _animController,
                                ),
                              ),
                            ),
                          ),
                        ),
                        PanelControles(state: state),
                      ],
                    ),
                    Positioned(
                      top: 64,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _mostrarFeedback ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: AnimatedSlide(
                            offset: _mostrarFeedback
                                ? Offset.zero
                                : const Offset(0, -0.35),
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFD166),
                                      Color(0xFFFF9F1C),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withValues(alpha: 0.5),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _textoFeedbackPuntos ?? '',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}