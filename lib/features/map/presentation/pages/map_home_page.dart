import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/map_tiles.dart';
import '../../../../core/constants/obstacle_category.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/widgets/status_bar_cap.dart';
import '../../../auth/data/device_auth_repository.dart';
import '../../data/map_realtime_service.dart';
import '../../data/models/obstacle.dart';
import '../../data/obstacle_repository.dart';
import '../../data/validation_repository.dart';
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

  // Impede que o flutter_map desenhe várias cópias do mundo lado a lado
  // quando o zoom é afastado demais.
  static final LatLngBounds _worldBounds = LatLngBounds(
    const LatLng(
      AppConstants.worldMinLatitude,
      AppConstants.worldMinLongitude,
    ),
    const LatLng(
      AppConstants.worldMaxLatitude,
      AppConstants.worldMaxLongitude,
    ),
  );

  // Controla o mapa por código (mover a câmera, dar zoom).
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  // De onde vêm os obstáculos. Quem escolhe (API ou dados de teste) é o
  // main.dart, no Provider. `late final` = só é lido na primeira vez que
  // usamos, quando o `context` já pode ser usado.
  late final ObstacleRepository _obstacleRepository =
      context.read<ObstacleRepository>();

  // A última busca falhou? Serve para avisar só na primeira falha seguida.
  bool _lastLoadFailed = false;

  // Para onde vão os votos de "Ainda está aí?" (escolhido no main.dart).
  late final ValidationRepository _validationRepository =
      context.read<ValidationRepository>();

  // true enquanto um voto está sendo enviado (o painel desliga os botões).
  final ValueNotifier<bool> _isVoting = ValueNotifier<bool>(false);

  // Hash do ID deste aparelho (SHA-256, igual ao `device_hash` que o servidor
  // grava). Serve para reconhecer os pinos criados por este aparelho.
  String? _myDeviceHash;

  // IDs dos pinos em que este aparelho já votou. A lista oficial vem do
  // servidor (GET /ocorrencias/validacoes).
  Set<String> _votedIds = <String>{};
  bool _votesLoaded = false;

  // Pinos em que o servidor recusou o voto (403 = o aparelho é o autor).
  // Garantia extra, caso o hash deste aparelho não bata com o do servidor.
  final Set<String> _forbiddenIds = <String>{};

  // Tudo que já veio da API/WebSocket, por id.
  final Map<String, Obstacle> _obstacleCache = {};

  // Só o que está perto do centro atual e será desenhado.
  List<Obstacle> _visibleObstacles = const [];

  final MapRealtimeService _realtime = MapRealtimeService();
  StreamSubscription<MapRealtimeEvent>? _realtimeSubscription;

  // Última busca: serve para evitar pedir a mesma área sem parar.
  LatLng? _lastFetchCenter;
  double _lastFetchRadius = 0;
  double _lastFetchZoom = 0;
  bool _lastFetchTruncated = false;

  // Numera os pedidos: se uma resposta velha chegar depois de uma nova,
  // ela é ignorada.
  int _requestId = 0;

  // "Espera o mapa parar de mexer" antes de pedir obstáculos.
  Timer? _cameraTimer;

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

  LatLng? _userLocation; // null = ainda não sabemos onde a pessoa está
  bool _isLocating = false;

  // Acompanha o GPS em tempo real e mantém o marcador atualizado.
  StreamSubscription<LatLng>? _locationSubscription;
  bool _centeredOnFirstFix = false;

  @override
  void initState() {
    super.initState();
    _realtimeSubscription = _realtime.events.listen(_onRealtimeEvent);
    _loadMyActivity(); // ao abrir o app
  }

  @override
  void dispose() {
    _cameraTimer?.cancel();
    unawaited(_locationSubscription?.cancel());
    unawaited(_realtimeSubscription?.cancel());
    unawaited(_realtime.dispose());
    _isVoting.dispose();
    _selected.dispose();
    _mapController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- ações

  /// Busca a posição pelo GPS e leva a câmera até ela.
  Future<void> _locateUser() async {
    if (_isLocating) return; // evita toques repetidos
    setState(() => _isLocating = true);

    try {
      final position = await _locationService.getCurrentPosition();

      // Depois de um `await`, a tela pode já ter sido fechada.
      // Sempre confira `mounted` antes de usar setState/context.
      if (!mounted) return;
      setState(() => _userLocation = position);
      _mapController.move(position, AppConstants.defaultZoom);

      // Se o rastreamento tinha parado (ex.: GPS religado), volta a acompanhar.
      _startLocationTracking();
    } on LocationException catch (error) {
      if (!mounted) return;
      _showLocationError(error);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Acompanha o GPS em tempo real e mantém o marcador "Você está aqui"
  /// atualizado enquanto a pessoa se desloca. Na primeira posição recebida,
  /// centraliza a câmera no usuário.
  void _startLocationTracking() {
    if (_locationSubscription != null) return;

    late final StreamSubscription<LatLng> subscription;
    subscription = _locationService.getPositionStream().listen(
      (position) {
        if (!mounted) return;
        setState(() => _userLocation = position);

        if (!_centeredOnFirstFix) {
          _centeredOnFirstFix = true;
          _mapController.move(position, AppConstants.defaultZoom);
        }
      },
      onError: (Object error) {
        // Sem GPS/permissão o marcador simplesmente não é atualizado; o botão
        // de localizar mostra o motivo quando a pessoa tocar nele.
        debugPrint('Rastreamento de localização indisponível: $error');
        if (identical(_locationSubscription, subscription)) {
          _locationSubscription = null;
        }
        unawaited(subscription.cancel());
      },
      onDone: () {
        if (identical(_locationSubscription, subscription)) {
          _locationSubscription = null;
        }
      },
    );
    _locationSubscription = subscription;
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

  /// A câmera mexeu (arrastou, deu zoom, foi até a pessoa...). Esperamos ela
  /// PARAR por um instante e só então vemos se precisa buscar. Sem essa
  /// espera, pediríamos ao servidor dezenas de vezes por segundo.
  void _onCameraChanged(MapCamera camera, bool hasGesture) {
    _cameraTimer?.cancel();
    _cameraTimer = Timer(AppConstants.cameraSettleDelay, () {
      _refreshObstacles();
      _syncRealtimeArea();
    });
  }

  /// Busca os obstáculos da área que a pessoa está vendo.
  ///
  /// [force] = true ignora a regra "já tenho essa área" (usado ao abrir o app
  /// e depois de registrar um obstáculo novo).
  Future<void> _refreshObstacles({bool force = false}) async {
    if (!mounted) return;

    final camera = _mapController.camera;
    final center = camera.center;
    final viewRadius = _currentViewRadius();

    _recomputeVisible(center: center, viewRadius: viewRadius);

    if (!_shouldFetch(center: center, viewRadius: viewRadius, force: force)) {
      return;
    }

    final radius = viewRadius * AppConstants.loadBufferFactor;
    final requestId = ++_requestId;
    try {
      final obstacles = await _obstacleRepository.fetchNearby(
        center: center,
        radiusMeters: radius.round(),
        limit: AppConstants.maxPinsOnMap,
      );

      // Chegou depois de outro pedido mais novo, ou a tela fechou: descarta.
      if (!mounted || requestId != _requestId) return;

      debugPrint(
        'Obstáculos carregados: ${obstacles.length} (raio ${radius.round()} m)',
      );

      for (final obstacle in obstacles) {
        _obstacleCache[obstacle.id] = obstacle;
      }

      _lastFetchCenter = center;
      _lastFetchRadius = radius;
      _lastFetchZoom = camera.zoom;
      _lastFetchTruncated = obstacles.length >= AppConstants.maxPinsOnMap;

      _pruneCache(center: center, viewRadius: viewRadius);
      _recomputeVisible(center: center, viewRadius: viewRadius);
      _lastLoadFailed = false;

      // Se a lista de votos ainda não chegou (ex.: sem internet na abertura),
      // tenta de novo agora que a conexão funcionou.
      if (!_votesLoaded) _loadVotedIds();
    } catch (error) {
      debugPrint('Erro ao carregar obstáculos: $error');

      // Avisa só na PRIMEIRA falha seguida, para não encher a tela de
      // mensagens enquanto a pessoa arrasta o mapa sem conexão.
      if (mounted && !_lastLoadFailed) {
        _showMessage(ApiException.from(error).message);
      }
      _lastLoadFailed = true;
    }
  }

  bool _shouldFetch({
    required LatLng center,
    required double viewRadius,
    required bool force,
  }) {
    if (force || _lastFetchCenter == null) return true;

    if ((_mapController.camera.zoom - _lastFetchZoom).abs() >= 0.5) {
      return true;
    }

    final radius = viewRadius * AppConstants.loadBufferFactor;
    if (_lastFetchRadius > 0 &&
        (radius - _lastFetchRadius).abs() > _lastFetchRadius * 0.2) {
      return true;
    }

    const distance = Distance();
    final drift = distance.as(LengthUnit.Meter, _lastFetchCenter!, center);
    final moveFactor = _lastFetchTruncated
        ? AppConstants.refetchMoveFactor / 2
        : AppConstants.refetchMoveFactor;
    final moveThreshold = math.min(
      viewRadius * moveFactor,
      AppConstants.maxRefetchMoveMeters,
    );
    return drift > moveThreshold;
  }

  void _recomputeVisible({
    required LatLng center,
    required double viewRadius,
  }) {
    if (!mounted) return;

    const distance = Distance();
    final renderRadius = viewRadius * AppConstants.renderBufferFactor;
    final filter = _categoryFilter;
    final entries = <MapEntry<Obstacle, double>>[];

    for (final obstacle in _obstacleCache.values) {
      if (filter != null && obstacle.category != filter) continue;

      final meters = distance.as(LengthUnit.Meter, center, obstacle.position);
      if (meters <= renderRadius) {
        entries.add(MapEntry(obstacle, meters));
      }
    }

    entries.sort((a, b) => a.value.compareTo(b.value));
    final visible = entries
        .take(AppConstants.maxPinsOnMap)
        .map((entry) => entry.key)
        .toList();

    setState(() => _visibleObstacles = visible);
  }

  void _updateVisibleObstacles() {
    if (!mounted) return;

    final camera = _mapController.camera;
    _recomputeVisible(center: camera.center, viewRadius: _currentViewRadius());
  }

  void _pruneCache({
    required LatLng center,
    required double viewRadius,
  }) {
    const distance = Distance();
    final maxDistance = math.max(
      viewRadius * AppConstants.cacheBufferFactor,
      AppConstants.minCacheRadiusMeters,
    );

    _obstacleCache.removeWhere(
      (_, obstacle) =>
          distance.as(LengthUnit.Meter, center, obstacle.position) >
          maxDistance,
    );

    if (_obstacleCache.length <= AppConstants.maxCachedPins) return;

    final byDistance = _obstacleCache.entries
        .map(
          (entry) => MapEntry(
            entry.key,
            distance.as(LengthUnit.Meter, center, entry.value.position),
          ),
        )
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    final keep = byDistance
        .take(AppConstants.maxCachedPins)
        .map((entry) => entry.key)
        .toSet();
    _obstacleCache.removeWhere((id, _) => !keep.contains(id));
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

    _updateVisibleObstacles();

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

    // O espaço que a barra de navegação do Android ocupa embaixo. Lido AQUI,
    // com o context da tela, e passado ao painel para o conteúdo não ficar
    // atrás dos botões do sistema.
    final media = MediaQuery.of(context);
    final bottomInset =
        math.max(media.padding.bottom, media.viewPadding.bottom);
    debugPrint('Espaço inferior do sistema: $bottomInset');

    // `showBottomSheet` = painel "persistente": não escurece o mapa, que
    // continua visível e tocável. O próprio Flutter cuida da animação de
    // subir/descer e de arrastar para baixo para fechar.
    final controller = _scaffoldKey.currentState!.showBottomSheet(
      (sheetContext) => ValueListenableBuilder<Obstacle?>(
        valueListenable: _selected,
        builder: (context, obstacle, _) {
          if (obstacle == null) return const SizedBox.shrink();
          // Um segundo "escutador": o painel também se redesenha quando o
          // envio do voto começa ou termina.
          return ValueListenableBuilder<bool>(
            valueListenable: _isVoting,
            builder: (context, isVoting, _) => PinBottomSheet(
              obstacle: obstacle,
              isVoting: isVoting,
              voteAccess: _voteAccessFor(obstacle),
              bottomInset: bottomInset,
              onClose: _closeDetail,
              onStillThere: () => _vote(stillExists: true),
              onNotThere: () => _vote(stillExists: false),
            ),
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

  /// Ao abrir o app: descobre o hash deste aparelho e pergunta ao servidor em
  /// quais pinos ele já votou.
  Future<void> _loadMyActivity() async {
    try {
      _myDeviceHash =
          await context.read<DeviceAuthRepository>().getDeviceHash();
      // Só roda em modo debug (em release, o assert é ignorado). Serve para
      // conferir se o hash bate com o `device_hash` que o servidor grava.
      assert(() {
        debugPrint('Hash deste aparelho: $_myDeviceHash');
        return true;
      }());
    } catch (_) {
      // Sem o hash, só não reconhecemos os pinos próprios pelo hash.
    }
    await _loadVotedIds();
  }

  /// GET /ocorrencias/validacoes: troca a lista de IDs votados pela do
  /// servidor. Se falhar, mantém a lista que já temos.
  Future<void> _loadVotedIds() async {
    try {
      final ids = await _validationRepository.fetchVotedIds();
      if (!mounted) return;
      _votedIds = ids;
      _votesLoaded = true;
    } catch (error) {
      debugPrint('Erro ao carregar os votos: $error');
    }
  }

  /// O pino foi criado por este aparelho?
  bool _isMine(Obstacle obstacle) {
    // Se o servidor disser diretamente (`mine`), vale o que ele disser.
    final serverSays = obstacle.mine;
    if (serverSays != null) return serverSays;

    if (_forbiddenIds.contains(obstacle.id)) return true;

    // Compara o `device_hash` do criador com o hash deste aparelho.
    final mine = _myDeviceHash;
    final creator = obstacle.deviceHash;
    return mine != null &&
        creator != null &&
        mine.toLowerCase() == creator.toLowerCase();
  }

  /// Este aparelho pode responder "Ainda está aí?" sobre o pino?
  VoteAccess _voteAccessFor(Obstacle obstacle) {
    if (_isMine(obstacle)) return VoteAccess.isAuthor;
    if (_votedIds.contains(obstacle.id)) return VoteAccess.alreadyVoted;
    return VoteAccess.canVote;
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

  /// Envia o voto de "Ainda está aí?" para a API e reage à resposta.
  Future<void> _vote({required bool stillExists}) async {
    final obstacle = _selected.value;
    if (obstacle == null || _isVoting.value) return; // evita toques repetidos

    _isVoting.value = true; // painel: botões desligados + barra de progresso
    try {
      final result = await _validationRepository.vote(
        obstacleId: obstacle.id,
        stillExists: stillExists,
      );
      if (!mounted) return;

      // Marca o voto na hora (a seção de voto some já) e depois pede ao
      // servidor a lista oficial de votos (outro GET /ocorrencias/validacoes).
      // Se esse GET falhar, a marcação feita aqui continua valendo.
      _votedIds = {..._votedIds, obstacle.id};
      await _loadVotedIds();
      if (!mounted) return;

      // Este voto fez o pino sair do mapa (2 aparelhos disseram "não está").
      if (!result.obstacleActive) _removeObstacle(obstacle.id);

      _closeDetail();
      _showMessage(
        !result.obstacleActive
            ? 'Obrigado! Com a sua resposta, o obstáculo saiu do mapa.'
            : stillExists
                ? 'Obrigado! Registramos que o obstáculo continua lá.'
                : 'Obrigado! Registramos que o obstáculo não está mais lá.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      // 403: o servidor diz que este aparelho é o autor. Lembramos disso, e o
      // painel passa a mostrar "Você registrou este obstáculo".
      if (error.type == ApiErrorType.forbidden) {
        _forbiddenIds.add(obstacle.id);
      }
      // 404: já foi removido por outras pessoas. Tira do mapa aqui também.
      if (error.type == ApiErrorType.notFound) {
        _removeObstacle(obstacle.id);
        _closeDetail();
      }
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Não foi possível enviar a sua resposta. Tente novamente.');
    } finally {
      if (mounted) _isVoting.value = false;
    }
  }

  /// Tira um pino do cache e da lista renderizada.
  void _removeObstacle(String id) {
    _obstacleCache.remove(id);
    _updateVisibleObstacles();
  }

  void _onRealtimeEvent(MapRealtimeEvent event) {
    if (!mounted) return;

    switch (event) {
      case MapRealtimeObstacleCreated(:final obstacle):
        _upsertObstacle(obstacle);
      case MapRealtimeObstacleRemoved(:final id):
        _handleRealtimeRemoval(id);
      case MapRealtimeReconnected():
        _refreshObstacles(force: true);
    }
  }

  void _upsertObstacle(Obstacle obstacle) {
    if (!mounted) return;
    _obstacleCache[obstacle.id] = obstacle;
    _updateVisibleObstacles();
  }

  void _handleRealtimeRemoval(String id) {
    if (!mounted) return;
    if (_selected.value?.id == id) _closeDetail();
    _removeObstacle(id);
  }

  double _currentViewRadius() {
    const distance = Distance();
    final camera = _mapController.camera;
    final radius = distance.as(
      LengthUnit.Meter,
      camera.center,
      camera.visibleBounds.northEast,
    );
    return radius.isFinite && radius > 0 ? radius : 1;
  }

  void _syncRealtimeArea() {
    if (!mounted) return;
    final camera = _mapController.camera;
    final radius = _currentViewRadius() * AppConstants.loadBufferFactor;
    _realtime.updateArea(camera.center, radius.round());
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Aumenta (+) ou diminui (−) o zoom mantendo o centro atual.
  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    _mapController.move(camera.center, camera.zoom + delta);
  }

  /// Abre o formulário e ESPERA a resposta: se a pessoa registrou um
  /// obstáculo, o formulário se fecha devolvendo ele (`pop(obstacle)`).
  Future<void> _openReportForm() async {
    // Atenção: aqui NÃO se pode escrever `pushNamed<Obstacle>`. Rotas da
    // tabela `routes` do MaterialApp são criadas sem tipo, e pedir um tipo
    // causa um erro de conversão. Então recebemos um `Object?` e conferimos
    // o tipo com `is`.
    final result = await Navigator.of(context).pushNamed(AppRoutes.report);
    if (result is! Obstacle || !mounted) return;
    final created = result; // aqui o Dart já sabe que é um Obstacle

    setState(() => _categoryFilter = null); // garante que o pino novo apareça
    _mapController.move(created.position, AppConstants.defaultZoom);
    _upsertObstacle(created);

    // Pede a lista de novo: o "servidor" já tem o obstáculo novo.
    await _refreshObstacles(force: true);
    if (!mounted) return;
    _syncRealtimeArea();
    _showMessage('Obstáculo registrado. Obrigado por ajudar!');
  }

  // ----------------------------------------------------------------- tela

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones claros (hora, bateria) sobre a barra de status azul.
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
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
          // O mapa vai até as bordas da tela, inclusive atrás da barra de
          // status: os cantos arredondados da faixa azul mostram o mapa.
          top: false,
          bottom: false,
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
                top: StatusBarCap.heightOf(context) + 12,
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

  /// Menor zoom em que o mundo ainda cobre a tela inteira. Abaixo disso o
  /// flutter_map desenharia cópias do planeta lado a lado (o "mapa duplicado").
  ///
  /// Em Web Mercator cada nível de zoom dobra o mundo: 256 * 2^zoom pixels.
  /// Logo, o mundo cabe na tela quando `256 * 2^zoom >= maior lado da tela`.
  static double _minZoomFor(Size viewport) {
    final largestSide = math.max(viewport.width, viewport.height);
    final zoom = math.log(largestSide / AppConstants.tileSize) / math.ln2;
    // +0.001 evita que arredondamentos deixem uma fresta com o mundo repetido.
    return zoom <= 0 ? 0 : zoom + 0.001;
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
        // Limites de zoom. Abaixo do mínimo o mundo deixa de cobrir a tela e
        // o mapa começaria a repetir; acima do máximo os tiles só seriam
        // ampliados (borrados), então travamos no último zoom nativo.
        minZoom: _minZoomFor(MediaQuery.sizeOf(context)),
        maxZoom: MapTiles.maxNativeZoom.toDouble(),
        // Mantém as bordas da câmera dentro do mundo. Isso limita o zoom out
        // ao ponto em que o planeta inteiro cabe na tela, sem repetir mapas.
        cameraConstraint: CameraConstraint.contain(bounds: _worldBounds),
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
        onMapReady: () {
          _refreshObstacles(force: true); // primeira busca (área inicial)
          _startLocationTracking(); // GPS em tempo real + primeira centralização
          unawaited(_realtime.connect());
          _syncRealtimeArea();
        },
        // Toda vez que o mapa mexe, vemos se precisa buscar mais.
        onPositionChanged: _onCameraChanged,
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
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.8,
          ),
          child: RichAttributionWidget(
            alignment: AttributionAlignment.bottomLeft,
            showFlutterMapAttribution: false,
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
                onTap: () => launchUrl(
                  Uri.parse('https://openstreetmap.org'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              TextSourceAttribution(
                'CARTO',
                onTap: () => launchUrl(
                  Uri.parse('https://carto.com/attributions'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
