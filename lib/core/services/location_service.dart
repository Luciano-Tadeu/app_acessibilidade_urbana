import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Motivos pelos quais não conseguimos a localização.
enum LocationFailure {
  serviceDisabled, // GPS desligado no aparelho
  permissionDenied, // pessoa negou a permissão
  permissionDeniedForever, // negou e marcou "não perguntar novamente"
  unavailable, // GPS ligado e permitido, mas não deu para obter (timeout etc.)
  apiKeyMissing, // Chave da API do Google Maps não informada no .env
}

/// Erro com mensagem pronta para mostrar na tela.
class LocationException implements Exception {
  const LocationException(this.failure, this.message);

  final LocationFailure failure;
  final String message;

  @override
  String toString() => 'LocationException($failure): $message';
}

/// Serviços de localização utilizando a API do Google Maps e geolocalização.
///
/// Permite obter a posição atual e dados de geocodificação integrando com a
/// Google Maps API usando a chave definida no `.env` (`GOOGLE_MAPS_API_KEY`).
class LocationService {
  LocationService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Retorna a chave da API do Google Maps a partir do arquivo `.env`
  /// ou de variáveis de ambiente.
  String? get googleMapsApiKey {
    if (dotenv.isInitialized) {
      final key = dotenv.env['GOOGLE_MAPS_API_KEY'];
      if (key != null && key.trim().isNotEmpty) {
        return key.trim();
      }
    }
    const envKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
    if (envKey.isNotEmpty) {
      return envKey;
    }
    return null;
  }

  /// Devolve a posição atual utilizando a API do Google Maps (ou fallback nativo com Geolocator).
  Future<LatLng> getCurrentPosition() async {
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

    // 3) Tenta utilizar a API do Google Maps Geolocation se a chave estiver configurada
    final apiKey = googleMapsApiKey;
    if (apiKey != null && apiKey.isNotEmpty) {
      try {
        final googleLocation = await _getLocationFromGoogleMaps(apiKey);
        if (googleLocation != null) {
          return googleLocation;
        }
      } catch (_) {
        // Se a chamada para a API do Google Maps falhar, prossegue com o fallback do Geolocator
      }
    }

    // 4) Fallback para Geolocator nativo (limite de 10 s)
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

  /// Requisita as coordenadas atuais através da Google Maps Geolocation API.
  Future<LatLng?> _getLocationFromGoogleMaps(String apiKey) async {
    final url =
        'https://www.googleapis.com/geolocation/v1/geolocate?key=$apiKey';
    final response = await _dio.post(
      url,
      data: {},
      options: Options(
        sendTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      final location = response.data['location'];
      if (location != null &&
          location['lat'] != null &&
          location['lng'] != null) {
        return LatLng(
          (location['lat'] as num).toDouble(),
          (location['lng'] as num).toDouble(),
        );
      }
    }
    return null;
  }

  /// Obtém o endereço formatado a partir de coordenadas usando a Google Maps Geocoding API.
  Future<String?> getAddressFromCoordinates(LatLng position) async {
    final apiKey = googleMapsApiKey;
    if (apiKey == null || apiKey.isEmpty) return null;

    try {
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=$apiKey';
      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results[0]['formatted_address'] as String?;
        }
      }
    } catch (_) {
      // Falha ao obter endereço via Google Maps Geocoding API
    }
    return null;
  }

  /// Obtém as coordenadas a partir de um endereço usando a Google Maps Geocoding API.
  Future<LatLng?> getCoordinatesFromAddress(String address) async {
    final apiKey = googleMapsApiKey;
    if (apiKey == null || apiKey.isEmpty) return null;

    try {
      final url =
          'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$apiKey';
      final response = await _dio.get(url);

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          final location = results[0]['geometry']['location'];
          return LatLng(
            (location['lat'] as num).toDouble(),
            (location['lng'] as num).toDouble(),
          );
        }
      }
    } catch (_) {
      // Falha ao obter coordenadas via Google Maps Geocoding API
    }
    return null;
  }

  /// Abre os ajustes do app (para liberar a permissão bloqueada).
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Abre os ajustes de localização do aparelho (para ligar o GPS).
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
