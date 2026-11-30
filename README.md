# UrbInclusiva — App Flutter (Frontend)

Aplicativo mobile do **UrbInclusiva**, plataforma colaborativa de mapeamento de barreiras urbanas em Cuiabá e na Baixada Cuiabana. O app permite registrar obstáculos com foto, categoria e GPS, visualizar os pinos no mapa, confirmar se um obstáculo ainda existe e receber atualizações em tempo real da região visível.

Este repositório contém **apenas o app Flutter**. A API FastAPI fica no repositório `back_acessibilidade_urbana`.

> O nome do pacote Dart ainda é o placeholder `nome_do_seu_projeto`. Alterá-lo exige atualizar as referências `package:nome_do_seu_projeto/...` nos testes; o código em `lib/` usa imports relativos.

---

## Sumário

1. [Tecnologias](#tecnologias)
2. [Arquitetura](#arquitetura)
3. [Estrutura de pastas](#estrutura-de-pastas)
4. [Fluxos principais](#fluxos-principais)
5. [Carregamento do mapa](#carregamento-do-mapa)
6. [Tempo real (WebSocket)](#tempo-real-websocket)
7. [Configuração](#configuração)
8. [Como rodar](#como-rodar)
9. [Integração com o backend](#integração-com-o-backend)
10. [Modelos de dados](#modelos-de-dados)
11. [Acessibilidade e design](#acessibilidade-e-design)
12. [Testes e verificação](#testes-e-verificação)
13. [Limitações e próximos passos](#limitações-e-próximos-passos)

---

## Tecnologias

| Camada | Tecnologia |
|---|---|
| App | Flutter + Dart |
| Mapa | `flutter_map` + tiles do OpenStreetMap ou CARTO Voyager |
| Coordenadas | `latlong2` |
| Localização | `geolocator` |
| HTTP | `dio` |
| Tempo real | `web_socket_channel` |
| Estado | `provider` + `StatefulWidget`/`setState` |
| Persistência local | `shared_preferences` |
| Fotos | `image_picker` |
| Ícones/imagens | `flutter_svg` |
| Tipografia | `google_fonts` (Red Hat Display) |
| Links externos | `url_launcher` |
| Identidade do aparelho | `android_id`, `device_info_plus` |
| Variáveis de ambiente | `flutter_dotenv` e `--dart-define-from-file` |

> O `requirements.txt` na raiz é apenas um inventário de referência das dependências; a fonte oficial é o `pubspec.yaml` (com versões travadas em `pubspec.lock`).

---

## Arquitetura

O projeto segue o padrão **Feature-First**: cada funcionalidade tem suas próprias camadas de `data` e `presentation`. Recursos compartilhados ficam em `core`.

- `data/`: repositórios, modelos e integrações (API, WebSocket, armazenamento local).
- `presentation/`: telas, widgets e controllers.
- `core/`: constantes, tema, cliente HTTP, localização e utilitários.
- `main.dart`: ponto de entrada, rotas e injeção de dependências via `Provider`.

As telas conhecem apenas as **interfaces** dos repositórios (`ObstacleRepository`, `ReportRepository`, `ValidationRepository`, `AccountRepository`). Hoje o `main.dart` injeta as implementações `Api*Repository`; existem implementações mock no repositório, mas a configuração atual não as utiliza.

---

## Estrutura de pastas

```text
lib/
├── main.dart                         # App, rotas e providers
├── core/
│   ├── constants/
│   │   ├── api_constants.dart        # URLs, timeouts e header X-Device-Id
│   │   ├── app_colors.dart           # Paleta padrão + cores de alto contraste
│   │   ├── app_constants.dart        # Constantes do mapa, cache e splash
│   │   ├── app_routes.dart           # Nomes das rotas
│   │   ├── map_tiles.dart            # Tiles OSM/CARTO e zoom nativo
│   │   └── obstacle_category.dart    # As 11 categorias fixas
│   ├── network/
│   │   ├── api_client.dart           # Dio configurado
│   │   ├── api_exception.dart        # Tradução de erros HTTP
│   │   └── device_id_interceptor.dart# Injeta X-Device-Id em toda requisição
│   ├── services/
│   │   └── location_service.dart     # GPS + permissões
│   ├── theme/
│   │   ├── app_theme.dart            # Temas claro e alto contraste
│   │   └── text_scale.dart           # Limites do tamanho de texto
│   ├── utils/
│   │   ├── date_formatter.dart
│   │   └── hash_util.dart            # SHA-256 local (comparação de autoria)
│   └── widgets/
│       ├── status_bar_cap.dart
│       └── status_bar_scaffold.dart
└── features/
    ├── auth/
    │   ├── data/device_auth_repository.dart
    │   └── presentation/pages/splash_page.dart
    ├── map/
    │   ├── data/
    │   │   ├── api_obstacle_repository.dart
    │   │   ├── api_validation_repository.dart
    │   │   ├── map_realtime_service.dart
    │   │   ├── mock_obstacle_repository.dart
    │   │   ├── my_activity_store.dart    # legado (sem uso; votos vêm da API)
    │   │   ├── obstacle_repository.dart
    │   │   ├── validation_repository.dart
    │   │   └── models/{obstacle.dart,vote_result.dart}
    │   └── presentation/
    │       ├── pages/map_home_page.dart
    │       └── widgets/{category_filter_list, custom_drawer, filter_bar,
    │                    map_action_buttons, obstacle_marker,
    │                    pin_bottom_sheet, user_location_marker}.dart
    ├── report/
    │   ├── data/{api_report_repository, mock_report_repository,
    │   │          report_repository}.dart
    │   ├── data/models/new_report.dart
    │   └── presentation/pages/report_form_page.dart
    └── settings/
        ├── data/{account_repository,api_account_repository}.dart
        └── presentation/
            ├── controllers/{high_contrast_controller,text_size_controller}.dart
            └── pages/{delete_account_page,settings_page}.dart
```

---

## Fluxos principais

### Identidade anônima

Não há login nem cadastro.

1. `DeviceAuthRepository` tenta ler o ID nativo:
   - Android: `ANDROID_ID`;
   - iOS: `identifierForVendor`;
   - fallback: ID hexadecimal aleatório de 32 caracteres salvo em `shared_preferences`.
2. O ID original é enviado no header `X-Device-Id` em toda requisição.
3. O backend calcula o SHA-256 e grava apenas o hash de 64 caracteres.
4. O app também calcula o SHA-256 localmente (`HashUtil`) para comparar com o `device_hash` devolvido pela API e reconhecer os próprios pinos. Esse hash local não é enviado.

### Abertura do app

1. `SplashPage` inicia a resolução do ID do aparelho.
2. Aguarda `AppConstants.splashDuration` (1,2 s).
3. Navega para `AppRoutes.map`.

### Mapa

1. Abre centralizado em Cuiabá (`fallbackLat`/`fallbackLng`) e inicia o rastreamento contínuo da localização (`getPositionStream`, a cada 10 m).
2. No primeiro fix de GPS, centraliza a câmera no usuário; depois disso, só atualiza o marcador. O botão de localização recentraliza sob demanda.
3. Faz a primeira busca de obstáculos e conecta o WebSocket.
4. A cada movimento da câmera, espera 500 ms (`cameraSettleDelay`) e então:
   - recalcula os pinos visíveis;
   - decide se precisa buscar novamente;
   - atualiza a área do WebSocket.
5. O usuário pode filtrar por categoria, abrir detalhes de um pino, votar, registrar novo obstáculo, abrir configurações ou sair.

### Registro de obstáculo

1. `ReportFormPage` obtém a localização atual automaticamente.
2. A pessoa escolhe categoria e foto (câmera ou galeria).
3. `ApiReportRepository` executa dois passos:
   - `POST /fotos` com `multipart/form-data` (campo `foto`);
   - `POST /ocorrencias` com categoria, latitude, longitude e `photo_url`.
4. A tela fecha devolvendo o `Obstacle` criado.
5. O mapa marca o pino como "meu", move a câmera, insere o pino no cache e força uma nova busca.

### Votação "Ainda está aí?"

1. O painel do pino mostra os botões apenas para quem pode votar.
2. Os pinos criados por este aparelho são reconhecidos comparando o `device_hash` da ocorrência com o SHA-256 local do `X-Device-Id`.
3. `GET /ocorrencias/validacoes` devolve os IDs em que este aparelho já votou; a lista é mantida em memória (`_votedIds`).
4. `POST /ocorrencias/{id}/validacoes` envia `{"still_exists": true|false}`.
5. Regras do backend:
   - autor recebe `403`;
   - pino inexistente/removido recebe `404`;
   - dois votos "não está mais" de aparelhos diferentes removem o pino.
6. Se a resposta indicar `ocorrencia_ativa == false`, o pino sai do cache e do mapa.

### Configurações

`TextSizeController` controla o tamanho do texto entre `0.85` e `1.6`, persistido em `shared_preferences`. O fator é multiplicado pelo tamanho de fonte do sistema e aplicado globalmente via `MediaQuery` no `main.dart`.

`HighContrastController` controla o switch "Alto contraste", também persistido. Quando ligado, o `main.dart` troca o `ThemeData` para `AppTheme.highContrast` (fundo branco, texto preto e bordas espessas).

O botão "Excluir conta e dados" abre `DeleteAccountPage`. A confirmação chama `DELETE /conta`; o backend apaga o usuário e, por cascade, os pinos e validações, além de agendar a remoção das fotos do bucket. Em caso de sucesso, o app fecha com `SystemNavigator.pop()`. Ao reabrir, o mesmo `device_id` recria a conta automaticamente, mas sem os dados antigos.

---

## Carregamento do mapa

O app não baixa o mapa inteiro. A API devolve até **300 ocorrências ativas**, ordenadas da mais próxima para a mais distante. Para não ficar preso aos 300 pinos da primeira resposta e manter o mapa fluido, o app usa **cache por ID + culling por viewport**: guarda o que já veio, desenha só os pinos próximos da câmera e busca novos recortes conforme o mapa se move.

Constantes em `lib/core/constants/app_constants.dart`:

| Constante | Valor | Papel |
|---|---:|---|
| `loadBufferFactor` | 1.5 | Busca uma área 1,5x maior que a visível |
| `renderBufferFactor` | 1.1 | Só renderiza pinos até 1,1x o raio visível |
| `cacheBufferFactor` | 2.5 | Mantém no cache pinos até 2,5x o raio visível |
| `minCacheRadiusMeters` | 2000 | Raio mínimo de retenção do cache |
| `maxCachedPins` | 1500 | Teto de pinos no cache (os mais próximos ficam) |
| `refetchMoveFactor` | 0.25 | Refaz a busca após mover 25% do raio visível |
| `maxRefetchMoveMeters` | 1000 | Teto de 1 km para o gatilho de movimento |
| `maxPinsOnMap` | 300 | Máximo de pinos pedidos e renderizados |
| `cameraSettleDelay` | 500 ms | Debounce após a câmera parar |

Regras de nova busca:

- primeira carga ou `force: true`;
- variação de zoom maior ou igual a `0.5`;
- variação do raio de busca maior que `20%`;
- deslocamento maior que `min(viewRadius * 0.25, 1000 m)`;
- quando a última resposta veio truncada em 300, o gatilho de deslocamento é reduzido pela metade.

Outros detalhes:

- `_requestId` descarta respostas antigas que chegam depois de uma busca mais nova.
- O cache é podado por distância e, se necessário, pelos `maxCachedPins` mais próximos.
- O filtro de categoria é aplicado no cliente sobre o cache. O backend aceita `categorias`, mas o app ainda não envia esse parâmetro.
- O `minZoom` é calculado para o mundo caber na tela, e a câmera usa `CameraConstraint.contain` com os limites do mundo Web Mercator: o zoom para de afastar quando o planeta inteiro cabe na tela e o mapa não repete várias cópias lado a lado.
- O `maxZoom` é `MapTiles.maxNativeZoom` (18 com CARTO, 19 com OSM), então o gesto de zoom para nesse nível. `maxNativeZoom` também define até onde há tiles nativos; acima disso o `flutter_map` ampliaria o último tile, mas o `maxZoom` impede.

---

## Tempo real (WebSocket)

`MapRealtimeService` mantém uma conexão com `ApiConstants.webSocketUrl`, derivada de `API_BASE_URL` (`https` vira `wss`).

Ao conectar, o app envia a área visível:

```json
{ "latitude": -15.6014, "longitude": -56.0979, "radius_m": 3000 }
```

O backend responde `{"event": "area_set"}` e passa a enviar apenas eventos dentro da área:

```json
{ "event": "occurrence_created", "data": { "id": "...", "category": "...", "latitude": 0, "longitude": 0, "photo_url": "...", "device_hash": "...", "created_at": "..." } }
{ "event": "occurrence_removed", "data": { "id": "..." } }
```

Comportamento do cliente:

- envia a área novamente sempre que a câmera para;
- reconecta com backoff exponencial de 1 s até 30 s;
- ao reconectar, reenvia a área e emite `MapRealtimeReconnected`;
- o mapa reage a `MapRealtimeReconnected` refazendo a busca completa;
- `occurrence_created` insere/atualiza o pino no cache;
- `occurrence_removed` remove o pino e fecha o painel, se estiver aberto.

O WebSocket é complementar: o app continua funcionando com `GET /ocorrencias` se o tempo real cair.

---

## Configuração

O endereço da API e a chave do CARTO vêm de `env.json`, lido em tempo de compilação:

```json
{
  "CARTO_KEY": "sua_chave_do_carto",
  "API_BASE_URL": "https://seu-dominio.ngrok-free.app"
}
```

Passo a passo:

1. Copie `env.example.json` para `env.json`.
2. Preencha `API_BASE_URL` com a URL da API (ngrok ou servidor local).
3. Preencha `CARTO_KEY` se quiser os tiles do CARTO; sem a chave, o app usa OpenStreetMap.
4. Rode com `--dart-define-from-file=env.json`.

`env.json` está no `.gitignore` e não deve ser commitado.

Sem `API_BASE_URL`, o app usa `http://10.0.2.2:8000` (localhost do computador visto pelo emulador Android). Para aparelho físico, use a URL HTTPS do ngrok; HTTP em texto claro pode ser bloqueado pelo Android.

O `main.dart` também tenta carregar um `.env` via `flutter_dotenv`, mas as configurações atuais de API e mapa usam `--dart-define-from-file`.

---

## Como rodar

### Pré-requisitos

- Flutter 3.x com Dart compatível (`sdk: ^3.5.0`).
- Backend rodando (local ou via ngrok).
- Para mapa com CARTO: chave do CARTO.
- Para GPS: permissão de localização no aparelho/emulador.

### Comandos

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

Verificações:

```bash
dart format lib
flutter analyze
flutter test
```

### Permissões

Android (`android/app/src/main/AndroidManifest.xml`):

- `INTERNET`
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`

iOS (`ios/Runner/Info.plist`):

- `NSLocationWhenInUseUsageDescription`

> Para usar câmera/galeria no iOS, adicione `NSCameraUsageDescription` e `NSPhotoLibraryUsageDescription`. No Android, o `image_picker` usa o seletor do sistema e não exige permissão extra no manifesto.

---

## Integração com o backend

| Operação | Método | Rota | Header `X-Device-Id` | Usado hoje |
|---|---|:---:|---|:---:|
| Health check | `GET` | `/saude/banco` | enviado pelo interceptor | não |
| Upload da foto | `POST` | `/fotos` | enviado pelo interceptor | sim |
| Criar ocorrência | `POST` | `/ocorrencias` | enviado pelo interceptor | sim |
| Buscar por raio | `GET` | `/ocorrencias` | enviado pelo interceptor | sim |
| Votar | `POST` | `/ocorrencias/{id}/validacoes` | enviado pelo interceptor | sim |
| Consultar votos do aparelho | `GET` | `/ocorrencias/validacoes` | enviado pelo interceptor | sim |
| Excluir conta e dados | `DELETE` | `/conta` | enviado pelo interceptor | sim |
| Tempo real | `WS` | `/ws` | não (WebSocket não usa o Dio) | sim |

Observações:

- O interceptor adiciona `X-Device-Id` em **todas** as requisições, inclusive nas rotas que o backend não exige.
- `GET /ocorrencias` envia `lat`, `lng` e `raio_m`. O backend limita a resposta a 300 itens.
- `GET /saude/dispositivo` existe no backend, mas o app ainda não o consome.
- Erros HTTP são convertidos em `ApiException` com mensagens em português (`api_exception.dart`).

---

## Modelos de dados

### `Obstacle`

```json
{
  "id": "uuid",
  "category": "rampa_ausente",
  "latitude": -15.6014,
  "longitude": -56.0979,
  "photo_url": "https://...",
  "device_hash": "sha256...",
  "created_at": "2026-12-01T14:32:10Z"
}
```

`Obstacle.fromJson` lê `id`, `category`, `latitude`, `longitude`, `photo_url`, `created_at` e `device_hash`. O hash é usado apenas para reconhecer os pinos criados por este aparelho.

### `NewReport`

Dados do formulário enviados em dois passos: `latitude`, `longitude`, `category` e `photoPath` local.

### `VoteResult`

Resposta do voto: `ocorrencia_id`, `still_exists` e `ocorrencia_ativa`.

### Categorias

As 11 categorias fixas estão em `ObstacleCategory` e usam o `apiValue` (slug) no tráfego com a API:

`calcada_quebrada`, `piso_tatil`, `rampa_ausente`, `rampa_inadequada`, `degrau_elevado`, `obstaculo_fixo`, `bloqueio_temporario`, `semaforo_sonoro`, `boca_de_lobo`, `obra_sem_rota`, `outra_barreira`.

---

## Acessibilidade e design

- Paleta padrão definida em `app_colors.dart` e aplicada via `ThemeData`.
- Alvos de toque com no mínimo 48x48 dp nos temas de botões.
- `Semantics` explícito em pontos-chave (splash, localização, marcadores, filtros, campo de localização e upload); o restante da semântica vem dos widgets Material.
- Layout adapta o painel do pino quando o texto está ampliado.
- Controle de tamanho de texto de 85% a 160%, persistido e combinado com a escala do sistema.
- Modo de alto contraste alternável em Configurações (`AppTheme.highContrast`), persistido; não há tema escuro.

---

## Testes e verificação

- `flutter analyze`: atualmente sem issues.
- `flutter test`: existe um teste de smoke em `test/widget_test.dart` que monta o app e termina antes do timer de 1,2 s da splash. O `flutter_test` acusa `A Timer is still pending even after the widget tree was disposed`. É uma falha pré-existente de ciclo de vida do teste, não do mapa ou do WebSocket.
- `flutter test test/delete_account_page_test.dart`: valida que o botão de confirmação chama `AccountRepository.deleteAccount`.
- Correção sugerida para o smoke: testar a `SplashPage` isoladamente, com um `FakeDeviceAuthRepository` e uma rota `/map` falsa, avançando `AppConstants.splashDuration` com `tester.pump`.

---

## Limitações e próximos passos

- O filtro por categoria é client-side sobre os 300 pinos mais próximos. O backend já aceita `categorias`; enviar o filtro na busca reduziria resultados incompletos (aceito no MVP).
- O backend ainda devolve no máximo 300 itens por consulta; o app mitiga com cache e novas buscas conforme o mapa se move.
- `nearbyRadiusMeters` e `mapRefreshInterval` em `app_constants.dart` são constantes legadas sem uso.
- `MyActivityStore` também é legado: a fonte de verdade dos votos agora é a API.
- `PASTAS.md` descreve uma estrutura antiga; este README reflete o código atual.
- iOS ainda não declara permissões de câmera/galeria.
- O WebSocket do backend é mantido em memória; a API deve rodar com um único worker.
- Não há tratamento de reconexão visual explícito no mapa além do refetch automático.

---

## Documentos relacionados

- Backend: `../back_acessibilidade_urbana/README.md`.
- Histórico técnico desta rodada: `alteracoes.md` (neste repositório).
