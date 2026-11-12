import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/occurrence_model.dart';
import 'device_id_service.dart';
import 'location_service.dart';

class OccurrenceProvider with ChangeNotifier {
  final DeviceIdService _deviceIdService = DeviceIdService();
  final LocationService _locationService = LocationService();

  String? _deviceId;
  Position? _currentPosition;
  bool _isLoading = false;
  String? _errorMessage;

  final List<OccurrenceModel> _occurrences = [];

  // Getters
  String? get deviceId => _deviceId;
  Position? get currentPosition => _currentPosition;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<OccurrenceModel> get occurrences => _occurrences;

  OccurrenceProvider() {
    _initialize();
  }

  // Inicializa o device ID e carrega os primeiros dados mockados
  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      _deviceId = await _deviceIdService.getOrCreateDeviceId();
      await fetchCurrentLocation();
      _loadMockOccurrences();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Captura localização atual do usuário
  Future<void> fetchCurrentLocation() async {
    try {
      _errorMessage = null;
      _currentPosition = await _locationService.getCurrentLocation();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Carrega algumas ocorrências fictícias baseadas na localização do usuário (ou coordenadas centrais padrão caso o GPS falhe)
  void _loadMockOccurrences() {
    final double baseLat = _currentPosition?.latitude ?? -23.55052;
    final double baseLng = _currentPosition?.longitude ?? -46.633308;

    _occurrences.addAll([
      OccurrenceModel(
        id: '1',
        deviceIdCreator: 'system_mock',
        title: 'Buraco profundo na calçada',
        type: 'buraco',
        latitude: baseLat + 0.0015,
        longitude: baseLng + 0.0012,
        confirmations: 12,
        confirmedByDeviceIds: [],
      ),
      OccurrenceModel(
        id: '2',
        deviceIdCreator: 'system_mock',
        title: 'Calçada totalmente irregular / sem piso tátil',
        type: 'calcada_irregular',
        latitude: baseLat - 0.0012,
        longitude: baseLng + 0.0025,
        confirmations: 8,
        confirmedByDeviceIds: [],
      ),
      OccurrenceModel(
        id: '3',
        deviceIdCreator: 'system_mock',
        title: 'Rampa de acessibilidade obstruída ou inexistente',
        type: 'rampa_inexistente',
        latitude: baseLat + 0.0022,
        longitude: baseLng - 0.0018,
        confirmations: 5,
        confirmedByDeviceIds: [],
      ),
    ]);
    notifyListeners();
  }

  // Adiciona uma ocorrência rápida
  Future<void> addQuickOccurrence(String type, String title) async {
    if (_deviceId == null) return;
    
    // Se a localização atual for nula, tentamos obter
    if (_currentPosition == null) {
      await fetchCurrentLocation();
    }

    final double lat = _currentPosition?.latitude ?? -23.55052;
    final double lng = _currentPosition?.longitude ?? -46.633308;

    final newOccurrence = OccurrenceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceIdCreator: _deviceId!,
      title: title,
      type: type,
      latitude: lat,
      longitude: lng,
      confirmations: 1,
      confirmedByDeviceIds: [_deviceId!], // Criador já confirma automaticamente
    );

    _occurrences.insert(0, newOccurrence);
    notifyListeners();
  }

  // Confirmação/Voto anônimo em uma ocorrência usando apenas o device_id
  void confirmOccurrence(String id) {
    if (_deviceId == null) return;

    final index = _occurrences.indexWhere((o) => o.id == id);
    if (index != -1) {
      final occurrence = _occurrences[index];
      
      // Verifica se o device_id atual já confirmou esta ocorrência
      if (occurrence.confirmedByDeviceIds.contains(_deviceId)) {
        // Se já confirmou, desconfirma (Toggle) para dar flexibilidade ao usuário
        final updatedList = List<String>.from(occurrence.confirmedByDeviceIds)..remove(_deviceId);
        _occurrences[index] = occurrence.copyWith(
          confirmations: occurrence.confirmations - 1,
          confirmedByDeviceIds: updatedList,
        );
      } else {
        // Confirma a ocorrência
        final updatedList = List<String>.from(occurrence.confirmedByDeviceIds)..add(_deviceId!);
        _occurrences[index] = occurrence.copyWith(
          confirmations: occurrence.confirmations + 1,
          confirmedByDeviceIds: updatedList,
        );
      }
      notifyListeners();
    }
  }

  // Verifica se o usuário atual já confirmou determinada ocorrência
  bool hasUserConfirmed(String id) {
    if (_deviceId == null) return false;
    final index = _occurrences.indexWhere((o) => o.id == id);
    if (index != -1) {
      return _occurrences[index].confirmedByDeviceIds.contains(_deviceId);
    }
    return false;
  }
}
