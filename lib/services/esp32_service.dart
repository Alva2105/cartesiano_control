import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class Esp32Service extends ChangeNotifier {
  // ===================================================
  // CONFIGURACIÓN ESP32
  // ===================================================

  static const String websocketUrl =
      'ws://192.168.4.1:81/';

  static const String wifiName =
      'CARTESIANO_ESP32';

  // ===================================================
  // WEBSOCKET
  // ===================================================

  WebSocketChannel? _channel;

  StreamSubscription<dynamic>? _subscription;

  // Número interno para evitar que una conexión vieja
  // interfiera con una nueva reconexión.
  int _connectionGeneration = 0;

  // ===================================================
  // TIMERS
  // ===================================================

  Timer? _heartbeatTimer;

  Timer? _connectionTimeout;

  // ===================================================
  // ESTADO
  // ===================================================

  bool _connected = false;
  bool _connecting = false;

  bool _sequenceActive = false;

  String? _activeMovement;

  String _status = 'Sin conexión';

  bool _disposed = false;

  // ===================================================
  // GETTERS
  // ===================================================

  bool get connected => _connected;

  bool get connecting => _connecting;

  bool get sequenceActive => _sequenceActive;

  String? get activeMovement => _activeMovement;

  String get status => _status;

  bool get manualMovementEnabled {
    return _connected && !_sequenceActive;
  }

  bool get canUseManualControls {
    return _connected &&
        !_sequenceActive &&
        _activeMovement == null;
  }

  // ===================================================
  // CONECTAR
  // ===================================================

  Future<void> connect() async {
    final int generation =
        ++_connectionGeneration;

    _stopHeartbeat();

    _connectionTimeout?.cancel();
    _connectionTimeout = null;

    // Cerrar conexión anterior
    final oldSubscription = _subscription;
    _subscription = null;

    try {
      await oldSubscription?.cancel();
    } catch (_) {}

    final oldChannel = _channel;
    _channel = null;

    try {
      await oldChannel?.sink.close();
    } catch (_) {}

    if (_disposed) {
      return;
    }

    _connected = false;
    _connecting = true;
    _sequenceActive = false;
    _activeMovement = null;

    _status = 'Conectando al ESP32...';

    _notify();

    try {
      final channel = WebSocketChannel.connect(
        Uri.parse(websocketUrl),
      );

      _channel = channel;

      _subscription = channel.stream.listen(
        (dynamic message) {
          if (generation !=
              _connectionGeneration) {
            return;
          }

          _onMessage(message);
        },

        onError: (dynamic error) {
          if (generation !=
              _connectionGeneration) {
            return;
          }

          _handleDisconnect(
            'Error de conexión',
            generation,
          );
        },

        onDone: () {
          if (generation !=
              _connectionGeneration) {
            return;
          }

          _handleDisconnect(
            'ESP32 desconectado',
            generation,
          );
        },

        cancelOnError: false,
      );

      // El ESP32 envía "READY" inmediatamente
      // después de aceptar el WebSocket.
      //
      // Si no llega en 5 segundos,
      // consideramos que falló.
      _connectionTimeout = Timer(
        const Duration(seconds: 5),
        () {
          if (generation !=
              _connectionGeneration) {
            return;
          }

          if (!_connected) {
            _handleDisconnect(
              'El ESP32 no respondió',
              generation,
            );
          }
        },
      );
    } catch (e) {
      _handleDisconnect(
        'No se pudo conectar',
        generation,
      );
    }
  }

  // ===================================================
  // RECIBIR MENSAJES
  // ===================================================

  void _onMessage(dynamic data) {
    final String message =
        data.toString().trim();

    debugPrint('ESP32 -> $message');

    // =================================================
    // CONEXIÓN LISTA
    // =================================================

    if (message == 'READY') {
      _connectionTimeout?.cancel();

      _connected = true;
      _connecting = false;

      _status = 'ESP32 conectado';

      _notify();

      return;
    }

    // =================================================
    // SECUENCIA INICIADA
    // =================================================

    if (message == 'SECUENCIA:INICIADA' ||
        message == 'SECUENCIA_INICIADA') {
      _sequenceActive = true;

      _activeMovement = null;

      _stopHeartbeat();

      _status = 'Secuencia automática iniciada';

      _notify();

      return;
    }

    // =================================================
    // SECUENCIA COMPLETADA
    // =================================================

    if (message == 'SECUENCIA:COMPLETADA') {
      _sequenceActive = false;

      _status = 'Secuencia completada';

      _notify();

      return;
    }

    // =================================================
    // INFORMACIÓN DE LA SECUENCIA
    // =================================================

    if (message.startsWith('SECUENCIA:')) {
      _status = _formatSequenceMessage(
        message,
      );

      _notify();

      return;
    }

    // =================================================
    // CANCELADO
    // =================================================

    if (message == 'CANCELADO') {
      _sequenceActive = false;

      _activeMovement = null;

      _stopHeartbeat();

      _status = 'Sistema cancelado';

      _notify();

      return;
    }

    // =================================================
    // TIMEOUT DE SEGURIDAD
    // =================================================

    if (message == 'STOP_TIMEOUT') {
      _activeMovement = null;

      _stopHeartbeat();

      _status =
          'Motor detenido por seguridad';

      _notify();

      return;
    }

    // =================================================
    // STOP NORMAL
    // =================================================

    if (message == 'STOP') {
      _activeMovement = null;

      _stopHeartbeat();

      _status = 'Motor detenido';

      _notify();

      return;
    }

    // =================================================
    // PINZA
    // =================================================

    if (message == 'PINZA:ABIERTA') {
      _status = 'Pinza abierta';

      _notify();

      return;
    }

    if (message == 'PINZA:CERRADA') {
      _status = 'Pinza cerrada';

      _notify();

      return;
    }

    // =================================================
    // ERROR
    // =================================================

    if (message.startsWith('ERROR')) {
      _status = message
          .replaceAll('_', ' ')
          .replaceAll(':', ' ');

      _notify();

      return;
    }

    // No necesitamos mostrar ACK ni
    // MOVIMIENTO_INICIADO porque ya conocemos
    // el estado desde Flutter.
    if (message == 'ACK' ||
        message == 'MOVIMIENTO_INICIADO') {
      return;
    }
  }

  // ===================================================
  // DESCONEXIÓN
  // ===================================================

  void _handleDisconnect(
    String reason,
    int generation,
  ) {
    if (generation !=
        _connectionGeneration) {
      return;
    }

    _connectionTimeout?.cancel();

    _stopHeartbeat();

    _connected = false;
    _connecting = false;

    _sequenceActive = false;

    _activeMovement = null;

    _status = reason;

    _notify();
  }

  // ===================================================
  // ENVIAR COMANDO
  // ===================================================

  void sendCommand(String command) {
    if (!_connected) {
      return;
    }

    try {
      _channel?.sink.add(command);

      debugPrint('APP -> $command');
    } catch (_) {
      _status = 'Error enviando comando';

      _notify();
    }
  }

  // ===================================================
  // INICIAR MOVIMIENTO
  // ===================================================

  bool startMovement(
    String command,
  ) {
    if (!_connected) {
      return false;
    }

    if (_sequenceActive) {
      return false;
    }

    // No permitir dos movimientos
    // simultáneos.
    if (_activeMovement != null) {
      return false;
    }

    if (!_isMovementCommand(command)) {
      return false;
    }

    _activeMovement = command;

    _status =
        'Moviendo ${_movementName(command)}';

    _notify();

    // Primer comando:
    //
    // w / s / a / d
    sendCommand(command);

    // ===============================================
    // HEARTBEAT
    // ===============================================
    //
    // ESP32 espera máximo 600 ms.
    // Nosotros mandamos heartbeat cada 200 ms.

    _heartbeatTimer?.cancel();

    _heartbeatTimer = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) {
        if (_activeMovement != null &&
            _connected) {
          sendCommand('k');
        }
      },
    );

    return true;
  }

  // ===================================================
  // DETENER MOVIMIENTO
  // ===================================================

  void stopMovement([
    String? command,
  ]) {
    if (_activeMovement == null) {
      return;
    }

    // Si se especificó un comando,
    // solamente detener si corresponde
    // al botón que inició el movimiento.
    //
    // Esto evita problemas con multitouch.
    if (command != null &&
        command != _activeMovement) {
      return;
    }

    _stopHeartbeat();

    _activeMovement = null;

    _status = 'Motor detenido';

    _notify();

    if (_connected) {
      sendCommand('x');
    }
  }

  // ===================================================
  // ABRIR PINZA
  // ===================================================

  void openGripper() {
    if (!canUseManualControls) {
      return;
    }

    _status = 'Abriendo pinza';

    _notify();

    sendCommand('q');
  }

  // ===================================================
  // CERRAR PINZA
  // ===================================================

  void closeGripper() {
    if (!canUseManualControls) {
      return;
    }

    _status = 'Cerrando pinza';

    _notify();

    sendCommand('e');
  }

  // ===================================================
  // SECUENCIA AUTOMÁTICA
  // ===================================================

  void startSequence() {
    if (!_connected) {
      return;
    }

    if (_sequenceActive) {
      return;
    }

    if (_activeMovement != null) {
      return;
    }

    _status =
        'Solicitando secuencia automática...';

    _notify();

    sendCommand('j');
  }

  // ===================================================
  // EMERGENCIA
  // ===================================================

  void emergencyStop() {
    _stopHeartbeat();

    _activeMovement = null;

    _sequenceActive = false;

    _status = 'PARADA DE EMERGENCIA';

    _notify();

    if (_connected) {
      sendCommand('z');
    }
  }

  // ===================================================
  // MÁS RÁPIDO
  // ===================================================

  void faster() {
    if (!canUseManualControls) {
      return;
    }

    sendCommand('+');

    _status = 'Aumentando velocidad';

    _notify();
  }

  // ===================================================
  // MÁS LENTO
  // ===================================================

  void slower() {
    if (!canUseManualControls) {
      return;
    }

    sendCommand('-');

    _status = 'Reduciendo velocidad';

    _notify();
  }

  // ===================================================
  // HEARTBEAT
  // ===================================================

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();

    _heartbeatTimer = null;
  }

  // ===================================================
  // HELPERS
  // ===================================================

  bool _isMovementCommand(
    String command,
  ) {
    return command == 'w' ||
        command == 's' ||
        command == 'a' ||
        command == 'd';
  }

  String _movementName(
    String command,
  ) {
    switch (command) {
      case 'w':
        return 'Z arriba';

      case 's':
        return 'Z abajo';

      case 'a':
        return 'X izquierda';

      case 'd':
        return 'X derecha';

      default:
        return '';
    }
  }

  String _formatSequenceMessage(
    String message,
  ) {
    if (message.contains(
      'Z_BAJANDO',
    )) {
      return 'Secuencia: bajando Z';
    }

    if (message.contains(
      'Z_SUBIENDO',
    )) {
      return 'Secuencia: subiendo Z';
    }

    if (message.contains(
      'CERRANDO_PINZA',
    )) {
      return 'Secuencia: cerrando pinza';
    }

    if (message.contains(
      'ABRIENDO_PINZA',
    )) {
      return 'Secuencia: abriendo pinza';
    }

    if (message.contains(
      'X_DERECHA',
    )) {
      return 'Secuencia: moviendo X derecha';
    }

    if (message.contains(
      'X_IZQUIERDA',
    )) {
      return 'Secuencia: regresando X';
    }

    return message
        .replaceAll('_', ' ')
        .replaceAll(':', ' ');
  }

  // ===================================================
  // NOTIFY
  // ===================================================

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // ===================================================
  // DISPOSE
  // ===================================================

  @override
  void dispose() {
    _disposed = true;

    _connectionGeneration++;

    _connectionTimeout?.cancel();

    _stopHeartbeat();

    try {
      _subscription?.cancel();
    } catch (_) {}

    try {
      _channel?.sink.close();
    } catch (_) {}

    super.dispose();
  }
}