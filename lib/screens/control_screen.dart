import 'package:flutter/material.dart';

import '../services/esp32_service.dart';
import '../widgets/movement_button.dart';

class ControlScreen extends StatefulWidget {
  const ControlScreen({
    super.key,
  });

  @override
  State<ControlScreen> createState() =>
      _ControlScreenState();
}

class _ControlScreenState
    extends State<ControlScreen>
    with WidgetsBindingObserver {
  late final Esp32Service esp32;

  // ===================================================
  // INIT
  // ===================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(
      this,
    );

    esp32 = Esp32Service();

    esp32.addListener(
      _refresh,
    );

    // Intentar conectar automáticamente.
    Future.delayed(
      const Duration(milliseconds: 500),
      () {
        if (mounted) {
          esp32.connect();
        }
      },
    );
  }

  // ===================================================
  // REFRESCAR
  // ===================================================

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  // ===================================================
  // CICLO DE VIDA
  // ===================================================

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    // Si la app se minimiza,
    // pierde foco,
    // aparece una llamada,
    // etc.,
    // detener movimiento manual.
    if (state != AppLifecycleState.resumed) {
      esp32.stopMovement();
    }
  }

  // ===================================================
  // BUILD
  // ===================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Colors.transparent,
        title: const Text(
          'Cartesiano 1',
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.fromLTRB(
            20,
            5,
            20,
            35,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 600,
              ),
              child: Column(
                children: [
                  // ===================================
                  // HEADER
                  // ===================================

                  const Icon(
                    Icons.precision_manufacturing,
                    size: 52,
                    color: Colors.blueAccent,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'CONTROL ESP32',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    Esp32Service.wifiName,
                    style: const TextStyle(
                      color: Colors.white54,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ===================================
                  // CONEXIÓN
                  // ===================================

                  _connectionCard(),

                  const SizedBox(height: 35),

                  // ===================================
                  // EJE Z
                  // ===================================

                  _sectionTitle(
                    'EJE Z',
                  ),

                  const SizedBox(height: 15),

                  MovementButton(
                    icon:
                        Icons.keyboard_arrow_up,
                    label: 'SUBIR',
                    enabled: esp32
                        .manualMovementEnabled,
                    active:
                        esp32.activeMovement ==
                            'w',
                    onPress: () {
                      esp32.startMovement(
                        'w',
                      );
                    },
                    onRelease: () {
                      esp32.stopMovement(
                        'w',
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // ===================================
                  // EJE X
                  // ===================================

                  _sectionTitle(
                    'EJE X',
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      MovementButton(
                        icon: Icons
                            .keyboard_arrow_left,
                        label: 'IZQUIERDA',
                        enabled: esp32
                            .manualMovementEnabled,
                        active: esp32
                                .activeMovement ==
                            'a',
                        onPress: () {
                          esp32.startMovement(
                            'a',
                          );
                        },
                        onRelease: () {
                          esp32.stopMovement(
                            'a',
                          );
                        },
                      ),

                      const SizedBox(
                        width: 35,
                      ),

                      MovementButton(
                        icon: Icons
                            .keyboard_arrow_right,
                        label: 'DERECHA',
                        enabled: esp32
                            .manualMovementEnabled,
                        active: esp32
                                .activeMovement ==
                            'd',
                        onPress: () {
                          esp32.startMovement(
                            'd',
                          );
                        },
                        onRelease: () {
                          esp32.stopMovement(
                            'd',
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  MovementButton(
                    icon:
                        Icons.keyboard_arrow_down,
                    label: 'BAJAR',
                    enabled: esp32
                        .manualMovementEnabled,
                    active:
                        esp32.activeMovement ==
                            's',
                    onPress: () {
                      esp32.startMovement(
                        's',
                      );
                    },
                    onRelease: () {
                      esp32.stopMovement(
                        's',
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // ===================================
                  // PINZA
                  // ===================================

                  _sectionTitle(
                    'PINZA',
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child:
                            FilledButton.tonalIcon(
                          onPressed: esp32
                                  .canUseManualControls
                              ? esp32
                                  .openGripper
                              : null,
                          icon: const Icon(
                            Icons.open_in_full,
                          ),
                          label: const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            child: Text(
                              'ABRIR',
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child:
                            FilledButton.tonalIcon(
                          onPressed: esp32
                                  .canUseManualControls
                              ? esp32
                                  .closeGripper
                              : null,
                          icon: const Icon(
                            Icons.close_fullscreen,
                          ),
                          label: const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            child: Text(
                              'CERRAR',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // ===================================
                  // VELOCIDAD
                  // ===================================

                  _sectionTitle(
                    'VELOCIDAD',
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child:
                            OutlinedButton.icon(
                          onPressed: esp32
                                  .canUseManualControls
                              ? esp32.slower
                              : null,
                          icon: const Icon(
                            Icons.remove,
                          ),
                          label: const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            child: Text(
                              'MÁS LENTO',
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      Expanded(
                        child:
                            OutlinedButton.icon(
                          onPressed: esp32
                                  .canUseManualControls
                              ? esp32.faster
                              : null,
                          icon: const Icon(
                            Icons.add,
                          ),
                          label: const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                            child: Text(
                              'MÁS RÁPIDO',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // ===================================
                  // SECUENCIA AUTOMÁTICA
                  // ===================================

                  SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: FilledButton.icon(
                      onPressed:
                          esp32.connected &&
                                  !esp32
                                      .sequenceActive &&
                                  esp32.activeMovement ==
                                      null
                              ? esp32
                                  .startSequence
                              : null,
                      icon: esp32.sequenceActive
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.play_arrow,
                              size: 30,
                            ),
                      label: Text(
                        esp32.sequenceActive
                            ? 'SECUENCIA EN CURSO'
                            : 'EJECUTAR SECUENCIA',
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ===================================
                  // EMERGENCIA
                  // ===================================

                  SizedBox(
                    width: double.infinity,
                    height: 72,
                    child: FilledButton.icon(
                      style:
                          FilledButton.styleFrom(
                        backgroundColor:
                            Colors.red.shade700,
                        foregroundColor:
                            Colors.white,
                      ),
                      onPressed: esp32.connected
                          ? esp32
                              .emergencyStop
                          : null,
                      icon: const Icon(
                        Icons.stop_circle,
                        size: 34,
                      ),
                      label: const Text(
                        'PARADA DE EMERGENCIA',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ===================================
                  // ESTADO
                  // ===================================

                  _statusCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===================================================
  // CONNECTION CARD
  // ===================================================

  Widget _connectionCard() {
    late Color color;
    late String title;

    if (esp32.connected) {
      color = Colors.greenAccent;

      title = 'ESP32 CONECTADO';
    } else if (esp32.connecting) {
      color = Colors.orangeAccent;

      title = 'CONECTANDO...';
    } else {
      color = Colors.redAccent;

      title = 'DESCONECTADO';
    }

    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(20),
        color: color.withValues(
          alpha: 0.07,
        ),
        border: Border.all(
          color: color.withValues(
            alpha: 0.4,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(
                    alpha: 0.4,
                  ),
                  blurRadius: 10,
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                const Text(
                  'ws://192.168.4.1:81/',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          if (esp32.connecting)
            const SizedBox(
              width: 24,
              height: 24,
              child:
                  CircularProgressIndicator(
                strokeWidth: 2,
              ),
            )
          else
            IconButton(
              onPressed: () {
                esp32.connect();
              },
              tooltip: 'Reconectar',
              icon: const Icon(
                Icons.refresh,
              ),
            ),
        ],
      ),
    );
  }

  // ===================================================
  // STATUS CARD
  // ===================================================

  Widget _statusCard() {
    return Container(
      width: double.infinity,
      padding:
          const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(20),
        color: Colors.white.withValues(
          alpha: 0.04,
        ),
        border: Border.all(
          color: Colors.white.withValues(
            alpha: 0.08,
          ),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'ESTADO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.white54,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            esp32.status,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),

          if (esp32.activeMovement !=
              null) ...[
            const SizedBox(height: 10),

            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }

  // ===================================================
  // SECTION TITLE
  // ===================================================

  Widget _sectionTitle(
    String title,
  ) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 2.5,
        color: Colors.white70,
      ),
    );
  }

  // ===================================================
  // DISPOSE
  // ===================================================

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(
      this,
    );

    esp32.removeListener(
      _refresh,
    );

    // Si estaba moviéndose,
    // intentar mandar x.
    esp32.stopMovement();

    esp32.dispose();

    super.dispose();
  }
}