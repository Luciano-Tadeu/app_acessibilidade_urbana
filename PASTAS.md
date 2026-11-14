# Arquitetura do App UrbInclusiva (Flutter)

A arquitetura escolhida para o MVP é a **Feature-First (Modular por Funcionalidades)**. Esse modelo isola o escopo de cada funcionalidade, facilitando a manutenção, os testes e a comunicação com a API em FastAPI.

## Estrutura de Diretórios (`lib/`)

```text
lib/
├── core/                           # Recursos e configurações globais do app
│   ├── constants/                  # Cores (alto contraste), URLs da API FastAPI, ícones
│   ├── theme/                      # Configurações de tema (ThemeData) e escalonamento de fontes
│   ├── utils/                      # Funções utilitárias (Gerador Hash SHA-256, formatador de datas)
│   └── network/                    # Cliente HTTP (Dio/Http) e interceptadores para consumo de API
│
├── features/                       # Módulos divididos por regras de negócio e domínio
│   │
│   ├── auth/                       # Módulo de Autenticação Anônima
│   │   ├── data/                   # Captura do device_id nativo e geração do hash
│   │   └── presentation/           # Telas iniciais (Splash screen e roteamento base)
│   │
│   ├── map/                        # Módulo principal (Mapa e Pinos)
│   │   ├── data/                   # Repositórios e chamadas para buscar as coordenadas no PostGIS
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── map_home_page.dart        # Tela principal contendo o mapa interativo
│   │       └── widgets/
│   │           ├── custom_drawer.dart        # Menu lateral ("Configurações do App" e "Sair")
│   │           ├── filter_bar.dart           # Barra superior de busca e filtros de categorias
│   │           ├── map_action_buttons.dart   # Botões flutuantes (Localização, Zoom e Novo Registro)
│   │           └── pin_bottom_sheet.dart     # Modal inferior do obstáculo e botões "Ainda está aí?"
│   │
│   ├── report/                     # Módulo de Submissão de Novos Obstáculos
│   │   ├── data/                   # Repositório de envio de formulário multipart (Foto + Coordenadas)
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── report_form_page.dart     # Tela de denúncia (GPS automático, Categoria e Upload)
│   │       └── widgets/
│   │           ├── category_dropdown.dart    # Componente com o menu suspenso das 11 categorias
│   │           └── image_picker_widget.dart  # Componente interativo para acionar a câmera ou galeria
│   │
│   └── settings/                   # Módulo de Acessibilidade e Configurações
│       └── presentation/
│           ├── pages/
│           │   └── settings_page.dart        # Tela com o controle deslizante de "Tamanho do texto"
│           └── controllers/
│               └── text_size_controller.dart # Gerenciador de estado para reatividade das fontes
│
└── main.dart                       # Ponto de entrada, configuração de rotas e injeção de dependências globais