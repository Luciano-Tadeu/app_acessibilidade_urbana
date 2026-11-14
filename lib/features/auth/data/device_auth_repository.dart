import 'dart:io' show Platform;
import 'dart:math';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/hash_util.dart';

/// Identidade anônima do dispositivo.
///
/// Lê o ID nativo do aparelho (ANDROID_ID no Android, identifierForVendor no
/// iOS), aplica SHA-256 e entrega o resultado. O ID original nunca sai do
/// aparelho: só o hash vai para a API (header `X-Device-Hash`).
class DeviceAuthRepository {
  static const String _salt = 'urbinclusiva:';
  static const String _fallbackIdKey = 'fallback_device_id';

  Future<String>? _inFlight;

  /// Hash do dispositivo. Calculado uma vez e reaproveitado; chamadas
  /// simultâneas compartilham o mesmo cálculo.
  Future<String> getDeviceHash() => _inFlight ??= _resolve();

  Future<String> _resolve() async {
    try {
      final id = await _readNativeId() ?? await _fallbackId();
      return HashUtil.sha256Hex(id, salt: _salt);
    } catch (_) {
      _inFlight = null; // permite tentar de novo na próxima chamada
      rethrow;
    }
  }

  Future<String?> _readNativeId() async {
    try {
      String? id;
      if (Platform.isAndroid) {
        id = await const AndroidId().getId();
      } else if (Platform.isIOS) {
        id = (await DeviceInfoPlugin().iosInfo).identifierForVendor;
      }
      return (id == null || id.isEmpty) ? null : id;
    } catch (_) {
      return null;
    }
  }

  /// Plano B se o ID nativo não estiver disponível: um ID aleatório gerado
  /// uma vez e guardado no aparelho (muda se o app for reinstalado).
  Future<String> _fallbackId() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_fallbackIdKey);
    if (saved != null && saved.isNotEmpty) return saved;

    final random = Random.secure();
    final generated = List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    await prefs.setString(_fallbackIdKey, generated);
    return generated;
  }
}
