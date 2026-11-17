import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/map_tiles.dart';
import '../../../../core/constants/obstacle_category.dart';
import '../../../../core/services/location_service.dart';
import '../../data/mock_obstacle_repository.dart';
import '../../data/models/obstacle.dart';
import '../../data/obstacle_repository.dart';
import '../widgets/category_filter_list.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/filter_bar.dart';
import '../widgets/map_action_buttons.dart';
import '../widgets/obstacle_marker.dart';
import '../widgets/pin_bottom_sheet.dart';
import '../widgets/user_location_marker.dart';

/// Tela principal: mapa (OpenStreetMap) + botões flutuantes.
///
/// Por enquanto o estado fica aqui mesmo (StatefulWidget + setState), porque
/// é pouco. Quando entrarem os pinos e o filtro, esse estado vai para um
/// controller (ChangeNotifier), como o TextSizeController.
class MapHomePage extends StatefulWidget {
  const MapHomePage({super.key});

  @override
  State<MapHomePage> createState() => _MapHomePageState();
}

class _MapHomePageState extends State<MapHomePage> {
  // Identifica o app para os servidores de mapa (cabeçalho User-Agent).
  // Precisa ser ÚNICO: valores genéricos como "com.example.algo" são
  // bloqueados. Não precisa ser igual ao applicationId.
  static const String _userAgentId = 'br.com.urbinclusiva.app';

  // Controla o mapa por código (mover a câmera, dar zoom).
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  // De onde vêm os obstáculos. Hoje: dados de teste. Depois: a API (basta
  // trocar esta linha por outro ObstacleRepository).
  final ObstacleRepository _obstacleRepository = MockObstacleRepository();
  List<Obstacle> _obstacles = const [];

  // Chave do Scaffold: é por ela que abrimos o painel de detalhes.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // O pino tocado (null = nenhum). O painel e os botões "escutam" este valor
  // e se redesenham sozinhos quando ele muda.
  final ValueNotifier<Obstacle?> _selected = ValueNotifier<Obstacle?>(null);

  // Controle do painel aberto (null = painel fechado).
  PersistentBottomSheetController? _sheetController;

  // Filtro por categoria. null = "Todas as categorias".
  ObstacleCategory? _categoryFilter;

  // A lista de categorias está aberta?
  bool _filterOpen = false;

  /// Os obstáculos que aparecem de verdade no mapa (com o filtro aplicado).
  List<Obstacle> get _visibleObstacles {
    final filter = _categoryFilter;
    if (filter == null) return _obstacles;
    return _obstacles.where((o) => o.category == filter).toList();
  }

  LatLng? _userLocation; // null = ainda não sabemos onde a pessoa está
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _loadObstacles();
  }

  @override
  void dispose() {
    _selected.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- ações

  /// Busca a posição pelo GPS e leva a câmera até ela.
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

  /// Busca os obstáculos e guarda na lista; o `setState` redesenha os pinos.
  Future<void> _loadObstacles() async {
    try {
      final obstacles = await _obstacleRepository.fetchNearby(
        center: const LatLng(
          AppConstants.fallbackLat,
          AppConstants.fallbackLng,
        ),
        radiusMeters: AppConstants.nearbyRadiusMeters,
      );
      debugPrint('Obstáculos carregados: ${obstacles.length}');
      if (!mounted) return;
      setState(() => _obstacles = obstacles);
    } catch (error) {
      // Por enquanto só registramos o erro no console. Depois mostraremos
      // uma mensagem na tela.
      debugPrint('Erro ao carregar obstáculos: $error');
    }
  }

  /// Abre ou fecha a lista de categorias. Ela e o painel de detalhes não
  /// ficam abertos ao mesmo tempo.
  void _toggleFilter() {
    _closeDetail();
    setState(() => _filterOpen = !_filterOpen);
  }

  /// Escolheu uma categoria (ou `null` = todas): aplica o filtro.
  void _selectCategory(ObstacleCategory? category) {
    setState(() {
      _categoryFilter = category;
      _filterOpen = false;
    });

    // Se o pino aberto foi escondido pelo filtro, fecha o painel dele.
    final selected = _selected.value;
    if (selected != null && category != null && selected.category != category) {
      _closeDetail();
    }
  }

  void _openMenu() {
    if (_filterOpen) setState(() => _filterOpen = false);
    _scaffoldKey.currentState?.openDrawer();
  }

  void _openSettings() => Navigator.of(context).pushNamed(AppRoutes.settings);

  // No Android fecha o app. No iOS este comando não faz nada (a Apple não
  // permite que um app se feche sozinho).
  void _exitApp() => SystemNavigator.pop();

  /// Tocou no mapa (fora de um pino): fecha o painel e a lista de categorias.
  void _dismissOverlays() {
    _closeDetail();
    if (_filterOpen) setState(() => _filterOpen = false);
  }

  /// Tocou num pino: marca qual é, abre o painel (ou só troca o conteúdo se
  /// ele já estiver aberto) e move o mapa para o pino não ficar escondido.
  void _onObstacleTap(Obstacle obstacle) {
    if (_filterOpen) setState(() => _filterOpen = false);
    _selected.value = obstacle; // painel e botões reagem a esta mudança
    _focusOnObstacle(obstacle);

    if (_sheetController != null) return; // já aberto: o conteúdo se atualiza

    // `showBottomSheet` = painel "persistente": não escurece o mapa, que
    // continua visível e tocável. O próprio Flutter cuida da animação de
    // subir/descer e de arrastar para baixo para fechar.
    final controller = _scaffoldKey.currentState!.showBottomSheet(
      (sheetContext) => ValueListenableBuilder<Obstacle?>(
        valueListenable: _selected,
        builder: (context, obstacle, _) {
          if (obstacle == null) return const SizedBox.shrink();
          return PinBottomSheet(
            obstacle: obstacle,
            onClose: _closeDetail,
            onStillThere: _confirmStillThere,
            onNotThere: _confirmGone,
          );
        },
      ),
      showDragHandle: true, // a "alça" no topo
      enableDrag: true, // arrastar para baixo fecha
      elevation: 8,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
    );
    _sheetController = controller;

    // `closed` termina quando o painel sumiu de vez, seja por qual caminho
    // for (seta, arrastar, tocar no mapa ou os botões de voto).
    controller.closed.then((_) {
      if (!mounted || !identical(_sheetController, controller)) return;
      _sheetController = null;
      _selected.value = null; // os botões flutuantes voltam
    });
  }

  /// Fecha o painel. O Flutter faz a animação de descer.
  void _closeDetail() {
    _sheetController?.close();
  }

  /// Centraliza o mapa um pouco ABAIXO do pino, o que faz o pino aparecer na
  /// parte de cima da tela, livre do painel.
  void _focusOnObstacle(Obstacle obstacle) {
    final zoom = _mapController.camera.zoom;

    // Quantos metros cabem em 1 pixel nesta latitude e zoom (Web Mercator).
    final metersPerPixel = 156543.03392 *
        math.cos(obstacle.latitude * math.pi / 180) /
        math.pow(2, zoom);

    // Empurra o centro 25% da altura da tela para baixo (1 grau ~ 111 320 m).
    final shiftPixels = MediaQuery.sizeOf(context).height * 0.25;
    final shiftDegrees = shiftPixels * metersPerPixel / 111320;

    _mapController.move(
      LatLng(obstacle.latitude - shiftDegrees, obstacle.longitude),
      zoom,
    );
  }

  // PROVISÓRIO: ainda não enviamos o voto para a API. Só confirmamos na tela.
  void _confirmStillThere() {
    _closeDetail();
    _showMessage('Obrigado! Registramos que o obstáculo continua lá.');
  }

  void _confirmGone() {
    _closeDetail();
    _showMessage('Obrigado! Registramos que o obstáculo não está mais lá.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Aumenta (+) ou diminui (−) o zoom mantendo o centro atual.
  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final newZoom = (camera.zoom + delta)
        .clamp(AppConstants.minZoom, AppConstants.maxZoom)
        .toDouble();
    _mapController.move(camera.center, newZoom);
  }

  /// Abre o formulário e ESPERA a resposta: se a pessoa registrou um
  /// obstáculo, o formulário se fecha devolvendo ele (`pop(obstacle)`).
  Future<void> _openReportForm() async {
    final result = await Navigator.of(context).pushNamed(AppRoutes.report);
    if (result is! Obstacle || !mounted) return;
    final created = result; // aqui o Dart já sabe que é um Obstacle

    setState(() {
      _obstacles = [..._obstacles, created]; // pino novo na lista
      _categoryFilter = null; // garante que o pino novo apareça
    });
    _mapController.move(created.position, AppConstants.defaultZoom);
    _showMessage('Obstáculo registrado. Obrigado por ajudar!');
  }

  // ----------------------------------------------------------------- tela

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones claros (hora, bateria) sobre a barra de status azul.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: _scaffoldKey,
        // Aparece atrás da barra de status, como no Figma.
        backgroundColor: scheme.primary,
        drawer: CustomDrawer(
          onSettingsTap: _openSettings,
          onExitTap: _exitApp,
        ),
        // Sem abrir o menu arrastando da borda: isso atrapalharia arrastar o
        // mapa. O botão de menu abre.
        drawerEnableOpenDragGesture: false,
        body: SafeArea(
          bottom: false, // o mapa vai até o fim da tela
          // Stack = camadas empilhadas: mapa embaixo, botões por cima.
          child: Stack(
            children: [
              Positioned.fill(child: _buildMap()),

              // Botões no canto inferior direito, acima da barra de gestos.
              // Somem enquanto o painel de detalhes está aberto (como no Figma).
              Positioned(
                right: 16,
                bottom: 16 + MediaQuery.paddingOf(context).bottom,
                child: ValueListenableBuilder<Obstacle?>(
                  valueListenable: _selected,
                  builder: (context, selected, _) {
                    if (selected != null) return const SizedBox.shrink();
                    return MapActionButtons(
                      isLocating: _isLocating,
                      onLocate: _locateUser,
                      onZoomIn: () => _zoomBy(1),
                      onZoomOut: () => _zoomBy(-1),
                      onNewReport: _openReportForm,
                    );
                  },
                ),
              ),

              // Barra do topo + lista de categorias (por cima de tudo).
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilterBar(
                      selectedCategory: _categoryFilter,
                      isOpen: _filterOpen,
                      onMenuTap: _openMenu,
                      onFilterTap: _toggleFilter,
                    ),
                    if (_filterOpen)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: CategoryFilterList(
                          selected: _categoryFilter,
                          onSelected: _selectCategory,
                        ),
                      ),
                  ],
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
        // Gestos permitidos: arrastar, inércia, PINÇA (zoom e mover com 2
        // dedos) e toque duplo para dar zoom. A rotação fica de fora.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.drag |
              InteractiveFlag.flingAnimation |
              InteractiveFlag.pinchMove |
              InteractiveFlag.pinchZoom |
              InteractiveFlag.doubleTapZoom,
        ),
        // Só aqui o controller já está ligado ao mapa e pode ser usado.
        // (chamar _mapController.move no initState daria erro)
        onMapReady: () => _locateUser(silent: true),
        // Tocar no mapa (fora de um pino) fecha o painel e a lista.
        onTap: (tapPosition, point) => _dismissOverlays(),
      ),
      children: [
        // Camada 1: o desenho do mapa (tiles do CARTO Voyager, ou OSM sem chave).
        TileLayer(
          urlTemplate: MapTiles.urlTemplate,
          userAgentPackageName: _userAgentId,
          maxNativeZoom: MapTiles.maxNativeZoom,
          retinaMode:
              MapTiles.supportsRetina && RetinaMode.isHighDensity(context),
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

        // Camada 3: os pinos de obstáculo (por cima, para serem tocáveis).
        MarkerLayer(
          markers: [
            for (final obstacle in _visibleObstacles)
              Marker(
                point: obstacle.position,
                width: ObstacleMarker.width,
                height: ObstacleMarker.height,
                alignment: ObstacleMarker.anchor,
                child: ObstacleMarker(
                  obstacle: obstacle,
                  onTap: () => _onObstacleTap(obstacle),
                ),
              ),
          ],
        ),

        // Créditos obrigatórios (OpenStreetMap e CARTO), sempre visíveis.
        SimpleAttributionWidget(
          source: Text(MapTiles.attribution),
          alignment: Alignment.bottomLeft,
        ),
      ],
    );
  }
}