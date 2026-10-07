# Contexto do Projeto
Este é um aplicativo móvel (MVP) de mapeamento colaborativo (crowdsourcing) de acessibilidade urbana. O objetivo é permitir que os cidadãos relatem obstáculos em calçadas e vias públicas de forma extremamente rápida.

# Stack Tecnológica
- **Frontend:** Flutter (Dart)
- **Backend:** REST API (FastAPI) - A ser integrado no futuro.

# Regras de Arquitetura e Negócio
1. **Fricção Zero (Sem Login):** O aplicativo NÃO possui tela de cadastro ou login. A identificação do usuário é feita de forma silenciosa e anônima gerando um `device_id` (UUID) no primeiro acesso e salvando localmente.
2. **Estrutura de Pastas:** Mantenha o código modular. Crie componentes reutilizáveis (botões, cards, text fields) dentro da pasta `lib/widgets/`.
3. **Mapas:** O app utilizará pacotes como `flutter_map` e `geolocator` para a interface principal.
4. **Estado:** Utilize gerenciamento de estado nativo simples ou o padrão da equipe caso especificado nos prompts.

# Design System e Paleta de Cores
A interface deve suportar os temas Claro e Escuro nativamente através do `ThemeData` do Flutter. Sempre utilize as cores abaixo referenciando o tema do aplicativo, NUNCA utilize cores fixas (hardcoded) diretamente nos widgets.

## Tema Claro (Light Mode)
- `bg-principal`: Color(0xFFF7FAFC)
- `bg-surface`: Color(0xFFFFFFFF)
- `text-primary`: Color(0xFF2D3748)
- `text-secondary`: Color(0xFF4A5568)
- `brand-primary`: Color(0xFF1A365D)
- `brand-hover`: Color(0xFF2A4365)
- `alert-action`: Color(0xFFF6AD55)
- `alert-hover`: Color(0xFFDD6B20)
- `border-line`: Color(0xFFE2E8F0)

## Tema Escuro (Dark Mode)
- `bg-principal`: Color(0xFF121212)
- `bg-surface`: Color(0xFF1A202C)
- `text-primary`: Color(0xFFF7FAFC)
- `text-secondary`: Color(0xFFA0AEC0)
- `brand-primary`: Color(0xFF3182CE)
- `brand-hover`: Color(0xFF63B3ED)
- `alert-action`: Color(0xFFFBD38D)
- `alert-hover`: Color(0xFFF6AD55)
- `border-line`: Color(0xFF2D3748)

# Regras de UI/UX
- Sendo um app de acessibilidade, priorize o alto contraste (garantido pela paleta acima).
- Botões e áreas de toque devem ser grandes (no mínimo 48x48 dp) para facilitar o clique.
- Textos devem ser legíveis, sem fontes excessivamente finas.

## 🏗️ Estrutura de Pastas Esperada
Sempre organize os novos arquivos seguindo este padrão:
- `lib/theme/`: Configuração de cores, fontes e ThemeData.
- `lib/models/`: Classes de dados (ex: `OcorrenciaModel`).
- `lib/services/`: Comunicação com API REST (`http`/`dio`) e serviços locais (`geolocator`, `shared_preferences`).
- `lib/views/`: Telas principais do app (`HomeScreen`, `NewOccurrenceScreen`).
- `lib/widgets/`: Componentes reutilizáveis (botões, cards, campos de formulário).

## ⚡ Gerenciamento de Estado
- Para telas e formulários simples: utilize `StatefulWidget` com `setState`.
- Para estado compartilhado (ex: localização atual, lista de ocorrências do mapa): utilize `Provider`.
- Evite criar dependências de pacotes de estado mais complexos (como BLoC ou Riverpod), mantendo o MVP simples.

## ♿ Requisitos de Acessibilidade (A11y)
- **Tamanho mínimo de toque:** Todos os botões e áreas clicáveis devem ter pelo menos `48x48dp`.
- **Leitores de Tela:** Envolva ícones e botões interativos com o widget `Semantics(label: "...")` fornecendo descrição clara do elemento.
- **Contraste:** Mantenha o uso rigoroso das cores do tema definidas neste arquivo.

## 📡 Tratamento de Erros e Conexão
- Toda chamada à API ou uso do GPS deve ser envolvida em `try-catch`.
- Em caso de erro (sem conexão, GPS desligado), exiba feedback imediato via `ScaffoldMessenger.of(context).showSnackBar(...)`.