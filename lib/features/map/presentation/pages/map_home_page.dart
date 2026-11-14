import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/services/location_service.dart';
import '../widgets/map_action_buttons.dart';
import '../widgets/user_location_marker.dart';

/// Tela principal: mapa + botões flutuantes.
///
/// Por enquanto o estado fica aqui mesmo (StatefulWidget + setState), porque
/// é pouco: a posição do usuário e se estamos buscando-a. Quando entrarem os
/// pinos e o filtro, esse estado vai para um controller (ChangeNotifier),
/// como o TextSizeController.
class MapHomePage extends StatefulWidget {
  const MapHomePage({super.key});

  @override
  State<MapHomePage> createState() => _MapHomePageState();
}

class _MapHomePageState extends State<MapHomePage> {
  // Tile layer do Google Maps (Roadmap).
  static const String _tileUrl =
      'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';

  // TROQUE pelo applicationId do app (android/app/build.gradle).
  // Os servidores de mapa usam isso para identificar quem está pedindo tiles.
  static const String _appPackageName = 'com.example.app_acessibilidade_urbana';

  // Controla o mapa por código (mover a câmera, dar zoom).
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  LatLng? _userLocation; // null = ainda não sabemos onde a pessoa está
  bool _isLocating = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- ações

  /// Busca a posição e leva a câmera até ela.
  ///
  /// [silent] = true: não mostra mensagem de erro (usado na abertura do app,
  /// para não incomodar; o mapa simplesmente fica em Cuiabá).
  Future<void> _locateUser({bool silent = false}) async {
    if (_isLocating) return; // evita toques repetidos
    setState(() => _isLocating = true);

    try {
      final position = await _locationService.getCurrentPosition();

      // Depois de um `await`, a tela pode já ter sido fechada.
      // Sempre confira `mounted` antes de usar setState/context.
      if (!mounted) return;
      setState(() => _userLocation = position);
      _mapController.move(position, AppConstants.defaultZoom);
    } on LocationException catch (error) {
      if (!mounted) return;
      if (!silent) _showLocationError(error);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _showLocationError(LocationException error) {
    // Dependendo do erro, oferece um atalho para resolver.
    SnackBarAction? action;
    if (error.failure == LocationFailure.serviceDisabled) {
      action = SnackBarAction(
        label: 'Ligar GPS',
        onPressed: _locationService.openLocationSettings,
      );
    } else if (error.failure == LocationFailure.permissionDeniedForever) {
      action = SnackBarAction(
        label: 'Ajustes',
        onPressed: _locationService.openAppSettings,
      );
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error.message), action: action));
  }

  /// Aumenta (+) ou diminui (−) o zoom mantendo o centro atual.
  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final newZoom = (camera.zoom + delta)
        .clamp(AppConstants.minZoom, AppConstants.maxZoom)
        .toDouble();
    _mapController.move(camera.center, newZoom);
  }

  void _openReportForm() {
    Navigator.of(context).pushNamed(AppRoutes.report);
  }

  // ----------------------------------------------------------------- tela

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones claros (hora, bateria) sobre a barra de status azul.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        // Aparece atrás da barra de status, como no Figma.
        backgroundColor: scheme.primary,
        body: SafeArea(
          bottom: false, // o mapa vai até o fim da tela
          // Stack = camadas empilhadas: mapa embaixo, botões por cima.
          child: Stack(
            children: [
              Positioned.fill(child: _buildMap()),

              // Botões no canto inferior direito, acima da barra de gestos.
              Positioned(
                right: 16,
                bottom: 16 + MediaQuery.paddingOf(context).bottom,
                child: MapActionButtons(
                  isLocating: _isLocating,
                  onLocate: _locateUser,
                  onZoomIn: () => _zoomBy(1),
                  onZoomOut: () => _zoomBy(-1),
                  onNewReport: _openReportForm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: const LatLng(
          AppConstants.fallbackLat,
          AppConstants.fallbackLng,
        ),
        initialZoom: AppConstants.defaultZoom,
        minZoom: AppConstants.minZoom,
        maxZoom: AppConstants.maxZoom,
        // Gira o mapa só com 2 dedos seria confuso: desligamos a rotação.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        // Só aqui o controller já está ligado ao mapa e pode ser usado.
        // (chamar _mapController.move no initState daria erro)
        onMapReady: () => _locateUser(silent: true),
      ),
      children: [
        // Camada 1: o desenho do mapa (Google Maps).
        TileLayer(
          urlTemplate: _tileUrl,
          retinaMode: RetinaMode.isHighDensity(context),
          userAgentPackageName: _appPackageName,
        ),

        // Camada 2: bolinha azul da posição do usuário (se já soubermos).
        if (_userLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: _userLocation!,
                width: 44,
                height: 44,
                child: const UserLocationMarker(),
              ),
            ],
          ),

        // Créditos do Google Maps.
        RichAttributionWidget(
          alignment: AttributionAlignment.bottomLeft,
          showFlutterMapAttribution: false,
          attributions: const [
            TextSourceAttribution('© Google Maps'),
          ],
        ),
      ],
    );
  }
}