import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/api_constants.dart';
import 'models/obstacle.dart';

sealed class MapRealtimeEvent {
  const MapRealtimeEvent();
}

class MapRealtimeObstacleCreated extends MapRealtimeEvent {
  const MapRealtimeObstacleCreated(this.obstacle);

  final Obstacle obstacle;
}

class MapRealtimeObstacleRemoved extends MapRealtimeEvent {
  const MapRealtimeObstacleRemoved(this.id);

  final String id;
}

class MapRealtimeReconnected extends MapRealtimeEvent {
  const MapRealtimeReconnected();
}

class MapRealtimeService {
  static const Duration _minRetryDelay = Duration(seconds: 1);
  static const Duration _maxRetryDelay = Duration(seconds: 30);
  static const int _maxRetryExponent = 5;

  final StreamController<MapRealtimeEvent> _events =
      StreamController<MapRealtimeEvent>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _retryTimer;
  LatLng? _areaCenter;
  int? _areaRadius;
  LatLng? _lastSentCenter;
  int? _lastSentRadius;
  int _retryAttempt = 0;
  bool _hasConnectedBefore = false;
  bool _isReady = false;
  bool _isConnecting = false;
  bool _isDisposed = false;

  Stream<MapRealtimeEvent> get events => _events.stream;

  Future<void> connect() async {
    if (_isDisposed || _isConnecting || _channel != null) return;

    _isConnecting = true;
    _retryTimer?.cancel();
    _retryTimer = null;

    final channel = WebSocketChannel.connect(
      Uri.parse(ApiConstants.webSocketUrl),
    );
    _channel = channel;

    try {
      await channel.ready;
      if (_isDisposed) {
        _channel = null;
        await _closeChannel(channel);
        return;
      }

      final needsResync = _hasConnectedBefore || _retryAttempt > 0;
      _hasConnectedBefore = true;
      _retryAttempt = 0;
      _isReady = true;
      _lastSentCenter = null;
      _lastSentRadius = null;

      _subscription = channel.stream.listen(
        _onMessage,
        onError: (Object error, StackTrace stackTrace) => _handleDisconnect(),
        onDone: _handleDisconnect,
        cancelOnError: false,
      );

      _sendArea(force: true);

      if (needsResync) {
        _events.add(const MapRealtimeReconnected());
      }
    } catch (error) {
      _handleDisconnect();
    } finally {
      _isConnecting = false;
    }
  }

  void updateArea(LatLng center, int radiusMeters) {
    final radius = radiusMeters < 1 ? 1 : radiusMeters;
    _areaCenter = center;
    _areaRadius = radius;
    _sendArea();
  }

  void _sendArea({bool force = false}) {
    final channel = _channel;
    final center = _areaCenter;
    final radius = _areaRadius;
    if (!_isReady || channel == null || center == null || radius == null) {
      return;
    }
    if (!force && _lastSentCenter == center && _lastSentRadius == radius) {
      return;
    }

    _lastSentCenter = center;
    _lastSentRadius = radius;
    channel.sink.add(
      jsonEncode({
        'latitude': center.latitude,
        'longitude': center.longitude,
        'radius_m': radius,
      }),
    );
  }

  void _onMessage(dynamic raw) {
    if (_isDisposed || raw is! String) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final event = decoded['event'];
      final data = decoded['data'];

      if (event == 'occurrence_created' && data is Map<String, dynamic>) {
        _events.add(MapRealtimeObstacleCreated(Obstacle.fromJson(data)));
      } else if (event == 'occurrence_removed' &&
          data is Map<String, dynamic>) {
        final id = data['id'];
        if (id != null) {
          _events.add(MapRealtimeObstacleRemoved(id.toString()));
        }
      }
    } catch (error) {
      debugPrint('Mensagem inválida no WebSocket: $error');
    }
  }

  void _handleDisconnect() {
    if (_isDisposed) return;

    _isReady = false;
    _lastSentCenter = null;
    _lastSentRadius = null;
    _subscription?.cancel();
    _subscription = null;

    final channel = _channel;
    _channel = null;
    unawaited(_closeChannel(channel));
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_isDisposed || _retryTimer != null) return;

    final exponent =
        _retryAttempt > _maxRetryExponent ? _maxRetryExponent : _retryAttempt;
    final delayMs = (_minRetryDelay.inMilliseconds * (1 << exponent))
        .clamp(
          _minRetryDelay.inMilliseconds,
          _maxRetryDelay.inMilliseconds,
        )
        .toInt();
    _retryAttempt++;

    _retryTimer = Timer(Duration(milliseconds: delayMs), () {
      _retryTimer = null;
      unawaited(connect());
    });
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;

    _retryTimer?.cancel();
    _retryTimer = null;

    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();

    final channel = _channel;
    _channel = null;
    _isReady = false;
    await _closeChannel(channel);
    await _events.close();
  }

  Future<void> _closeChannel(WebSocketChannel? channel) async {
    if (channel == null) return;
    try {
      await channel.sink.close();
    } catch (error) {
      debugPrint('Falha ao fechar o WebSocket: $error');
    }
  }
}
