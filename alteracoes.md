# Alterações recentes — Frontend Flutter

> Documento para o próximo agente de IA. Data: 2026-11-27.
> Repositório: `app_acessibilidade_urbana`.
> Contexto: integração do mapa com a API FastAPI, tempo real por WebSocket e remoção do limite rígido de 300 pinos.

---

## Resumo

- Adicionado `web_socket_channel` e criado `MapRealtimeService`.
- Integrado o WebSocket ao `MapHomePage` para inserir, remover e ressincronizar pinos.
- Substituído o carregamento de uma lista única de 300 pinos por **cache por ID + culling por viewport**.
- Removidos os limites fixos de zoom mínimo/máximo e o teto de raio de 8.000 m no app.
- Adicionada restrição de câmera aos limites do mundo Web Mercator para impedir que o mapa se repita lado a lado no zoom out.
- Atualizados `env.example.json`, `README.md` e criado este `alteracoes.md`.
- `dart format` e `flutter analyze` passam sem issues.
- `flutter test` continua com falha pré-existente no teste da splash (timer de 1,2 s pendente).

### Estado do Git no momento da escrita

Mudanças ainda não commitadas:

- `README.md`;
- `env.example.json`;
- `lib/core/constants/app_constants.dart`;
- `lib/features/map/presentation/pages/map_home_page.dart`;
- `pubspec.yaml` e `pubspec.lock`;
- `alteracoes.md` (novo);
- `lib/features/map/data/map_realtime_service.dart` (novo).

---

## 1. Dependência de WebSocket

Arquivo: `pubspec.yaml`

- Adicionado `web_socket_channel: ^3.0.3`.
- `pubspec.lock` atualizado pelo `flutter pub get`.

---

## 2. Novo serviço de tempo real

Arquivo novo: `lib/features/map/data/map_realtime_service.dart`

Responsabilidades:

- conectar em `ApiConstants.webSocketUrl` (`https` vira `wss`);
- enviar a área visível no formato `{latitude, longitude, radius_m}`;
- reenviar a área quando ela muda;
- emitir eventos tipados:
  - `MapRealtimeObstacleCreated` (com `Obstacle` completo);
  - `MapRealtimeObstacleRemoved` (com `id`);
  - `MapRealtimeReconnected`;
- reconectar com backoff exponencial de 1 s até 30 s;
- reenviar a área e emitir `MapRealtimeReconnected` após reconexão;
- fechar canal, subscription e controller em `dispose()`.

Arquivo: `lib/core/constants/api_constants.dart`

- Já possuía `webSocketPath = '/ws'` e `webSocketUrl`; não foi necessário alterar a lógica, mas o serviço passou a consumir esse valor.
- O `updateArea` não aplica teto de 8.000 m; apenas garante raio mínimo de 1 m.

---

## 3. Integração no mapa

Arquivo: `lib/features/map/presentation/pages/map_home_page.dart`

### Ciclo de vida

- `initState`: assina `_realtime.events`.
- `onMapReady`:
  - primeira busca (`_refreshObstacles(force: true)`);
  - localização silenciosa;
  - `_realtime.connect()`;
  - `_syncRealtimeArea()`.
- `dispose`: cancela subscription, chama `_realtime.dispose()`, cancela timers e libera controllers.

### Eventos

- `MapRealtimeObstacleCreated`: insere/atualiza no cache via `_upsertObstacle`.
- `MapRealtimeObstacleRemoved`: fecha o painel se for o pino selecionado e remove do cache.
- `MapRealtimeReconnected`: força `_refreshObstacles(force: true)`.

### Área do WebSocket

- `_syncRealtimeArea()` usa o centro e o raio visível com `loadBufferFactor`.
- Não há mais limite de 8.000 m.
- É chamado após a câmera parar e após criar um obstáculo.

---

## 4. Cache + culling (substitui o limite rígido de 300)

Arquivo: `lib/features/map/presentation/pages/map_home_page.dart`

Antes:

- `_obstacles` era a única lista, substituída inteira a cada `GET /ocorrencias`;
- `_loadedCenter`/`_loadedRadius` controlavam a área já carregada;
- o app pedia no máximo 8.000 m e desenhava o que viesse.

Agora:

- `_obstacleCache`: `Map<String, Obstacle>` com tudo que veio da API/WebSocket.
- `_visibleObstacles`: lista derivada, apenas com pinos próximos do centro atual.
- `_lastFetchCenter`, `_lastFetchRadius`, `_lastFetchZoom`, `_lastFetchTruncated`: estado da última busca.
- `_requestId`: descarta respostas antigas.

Métodos novos/alterados:

- `_refreshObstacles({force})`:
  - recalcula visíveis;
  - decide se busca com `_shouldFetch`;
  - pede `viewRadius * 1.5` ao backend;
  - mescla resultados no cache;
  - poda o cache e recalcula visíveis.
- `_shouldFetch(...)`:
  - força na primeira carga ou `force`;
  - zoom mudou `>= 0.5`;
  - raio mudou mais de `20%`;
  - deslocamento maior que `min(viewRadius * 0.25, 1000 m)`;
  - se a última resposta veio truncada em 300, o gatilho de deslocamento é reduzido pela metade.
- `_recomputeVisible(...)`:
  - filtra por categoria;
  - mantém pinos até `viewRadius * 1.1`;
  - ordena por distância e limita a 300;
  - `setState` na lista visível.
- `_updateVisibleObstacles()`: recalcula usando a câmera atual.
- `_pruneCache(...)`:
  - remove pinos além de `max(viewRadius * 2.5, 2000 m)`;
  - se passar de 1.500 pinos, mantém os mais próximos.
- `_currentViewRadius()`: distância do centro até o canto nordeste; garante valor positivo/finito.
- `_syncRealtimeArea()`: envia centro + raio para o WebSocket.

Integrações:

- `_selectCategory` chama `_updateVisibleObstacles`.
- `_removeObstacle` e `_upsertObstacle` operam no cache.
- `_openReportForm`:
  - marca o pino como "meu";
  - move a câmera;
  - insere o pino criado no cache;
  - força nova busca;
  - sincroniza a área do WebSocket.
- `MarkerLayer` passou a usar `_visibleObstacles`.

Constantes novas em `lib/core/constants/app_constants.dart`:

- `renderBufferFactor = 1.1`
- `cacheBufferFactor = 2.5`
- `minCacheRadiusMeters = 2000`
- `maxCachedPins = 1500`
- `refetchMoveFactor = 0.25`
- `maxRefetchMoveMeters = 1000`

Constantes removidas:

- `minZoom`
- `maxZoom`
- `maxLoadRadiusMeters`

---

## 5. Remoção dos limites fixos de zoom/raio e restrição do mundo

Arquivos: `lib/features/map/presentation/pages/map_home_page.dart` e `lib/core/constants/app_constants.dart`

### Problema

Depois de remover `minZoom`/`maxZoom`, era possível afastar o zoom até o mundo ficar menor que a tela. O `flutter_map` então passava a desenhar várias cópias do planeta lado a lado.

### Correção

- `MapOptions` não recebe mais `minZoom`/`maxZoom` fixos.
- `MapOptions` agora recebe:
  `cameraConstraint: CameraConstraint.contain(bounds: _worldBounds)`.
- `_worldBounds` é montado com `AppConstants.worldMinLatitude`, `worldMaxLatitude`, `worldMinLongitude` e `worldMaxLongitude` (limites do Web Mercator).
- Com isso, as bordas da câmera ficam dentro do mundo. O zoom out para de avançar quando o planeta inteiro cabe na tela e não aparecem mapas repetidos ao lado.
- A solução é dinâmica por tamanho de tela; não foi reintroduzido um `minZoom` fixo.
- `_zoomBy` continua sem `clamp`; usa `camera.zoom + delta` e o `MapController` aplica a restrição.
- `_syncRealtimeArea` e a busca não limitam mais o raio a 8.000 m.
- `MapTiles.maxNativeZoom` continua existindo, mas só controla a ampliação dos tiles; não limita o zoom do usuário.

Constantes adicionadas em `app_constants.dart`:

- `worldMinLatitude = -85.05112878`
- `worldMaxLatitude = 85.05112878`
- `worldMinLongitude = -180`
- `worldMaxLongitude = 180`

---

## 6. Documentação

- `README.md` reescrito com visão geral, arquitetura, fluxos, configuração, integração com o backend, cache/culling, WebSocket, testes e limitações.
- `env.example.json` passou a incluir `API_BASE_URL`.
- `alteracoes.md` criado (este arquivo).

---

## Verificação executada

```bash
dart format lib
flutter analyze
```

Resultado: `No issues found!`

A correção da câmera não tem teste automatizado. Validar manualmente no emulador/aparelho: ao afastar o zoom, o mapa deve parar quando o mundo inteiro couber na tela e não deve mostrar cópias lado a lado.

```bash
flutter test
```

Resultado: falha pré-existente no teste `App smoke test`:

```text
A Timer is still pending even after the widget tree was disposed.
```

Causa: `SplashPage._bootstrap` agenda `Future.delayed(AppConstants.splashDuration)` (1,2 s), e o teste termina sem avançar o tempo fake. Não tem relação com o WebSocket ou com o cache do mapa.

Correção sugerida para o próximo agente:

1. Criar um `FakeDeviceAuthRepository` que devolve um ID fixo.
2. Montar `MaterialApp` com `SplashPage` e uma rota `/map` falsa.
3. Verificar a splash, avançar `AppConstants.splashDuration` com `tester.pump` e verificar a rota falsa.
4. Evitar montar `MapHomePage` no teste de splash para não disparar GPS, rede e timers.

---

## Pendências e observações para o próximo agente

- O filtro de categoria ainda é aplicado no cliente sobre os 300 pinos mais próximos. O backend já aceita `categorias` em `GET /ocorrencias`; enviar o filtro na requisição melhoraria a cobertura.
- O backend continua limitando a resposta a 300 itens. O app agora cobre isso com cache e novas buscas, mas não remove o limite do servidor.
- `nearbyRadiusMeters` e `mapRefreshInterval` continuam em `app_constants.dart` sem uso.
- `HashUtil` não é usado; o hash SHA-256 é feito no backend.
- `AGENTS.md` e `PASTAS.md` estão desatualizados e com problemas de codificação; o `README.md` é a fonte atual.
- iOS não declara `NSCameraUsageDescription` nem `NSPhotoLibraryUsageDescription`; o `image_picker` pode falhar em iOS até isso ser adicionado.
- O backend mantém as conexões WebSocket em memória; rode com um único worker.
- Em aparelho físico, use `API_BASE_URL` HTTPS (ngrok). O fallback `http://10.0.2.2:8000` é para emulador Android e pode ser bloqueado por políticas de cleartext.
