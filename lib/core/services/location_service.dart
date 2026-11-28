import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Motivos pelos quais não conseguimos a localização.
enum LocationFailure {
  serviceDisabled, // GPS desligado no aparelho
  permissionDenied, // pessoa negou a permissão
  permissionDeniedForever, // negou e marcou "não perguntar novamente"
  unavailable, // GPS ligado e permitido, mas não deu para obter (timeout etc.)
}

/// Erro com mensagem pronta para mostrar na tela.
class LocationException implements Exception {
  const LocationException(this.failure, this.message);

  final LocationFailure failure;
  final String message;

  @override
  String toString() => 'LocationException($failure): $message';
}

/// Esconde o pacote `geolocator` atrás de uma classe nossa.
///
/// A posição vem SEMPRE do GPS do aparelho. O mapa (OpenStreetMap) não tem
/// nada a ver com isso: ele só desenha o fundo. Fica no `core` porque o mapa
/// E o formulário de registro precisam da localização.
class LocationService {
  /// Devolve a posição atual ou lança [LocationException].
  Future<LatLng> getCurrentPosition() async {
    await _ensureReady();

    // Pede a posição ao GPS (limite de 10 s).
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (_) {
      throw const LocationException(
        LocationFailure.unavailable,
        'Não foi possível obter sua localização. Tente novamente.',
      );
    }
  }

  /// Acompanha a posição do aparelho em tempo real.
  ///
  /// Emite uma nova posição sempre que o aparelho se desloca pelo menos
  /// [distanceFilterMeters] metros. Quando o GPS está desligado ou sem
  /// permissão, o erro chega pelo `onError` do stream como
  /// [LocationException].
  Stream<LatLng> getPositionStream({int distanceFilterMeters = 10}) async* {
    await _ensureReady();

    yield* Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilterMeters,
      ),
    ).map((position) => LatLng(position.latitude, position.longitude));
  }

  /// Garante que o GPS está ligado e que o app tem permissão de localização.
  Future<void> _ensureReady() async {
    // 1) O GPS do aparelho está ligado?
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        LocationFailure.serviceDisabled,
        'O GPS está desligado. Ligue a localização do aparelho.',
      );
    }

    // 2) O app tem permissão? Se ainda não perguntamos, perguntamos agora.
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException(
        LocationFailure.permissionDenied,
        'Sem permissão de localização, não dá para mostrar onde você está.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationFailure.permissionDeniedForever,
        'A permissão de localização está bloqueada. '
        'Libere nos ajustes do aparelho.',
      );
    }
  }

  /// Abre os ajustes do app (para liberar a permissão bloqueada).
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Abre os ajustes de localização do aparelho (para ligar o GPS).
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
