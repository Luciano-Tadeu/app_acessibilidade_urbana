import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_routes.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/device_auth_repository.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/map/presentation/pages/map_home_page.dart';
import 'features/report/presentation/pages/report_form_page.dart';
import 'features/settings/data/account_repository.dart';
import 'features/settings/data/api_account_repository.dart';
import 'features/settings/presentation/controllers/text_size_controller.dart';
import 'features/settings/presentation/controllers/high_contrast_controller.dart';
import 'features/settings/presentation/pages/delete_account_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'core/widgets/status_bar_cap.dart';
import 'features/map/data/api_obstacle_repository.dart';
import 'features/map/data/obstacle_repository.dart';
import 'features/report/data/api_report_repository.dart';
import 'features/report/data/report_repository.dart';
import 'features/map/data/api_validation_repository.dart';
import 'features/map/data/validation_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega variáveis de ambiente (.env)
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Caso o arquivo .env não exista ou falhe ao carregar, continua a execução
  }

  // Carrega o tamanho de texto salvo antes do primeiro frame,
  // para o app não abrir num tamanho e "pular" para outro.
  final textSizeController = TextSizeController();
  final highContrastController = HighContrastController();
  await Future.wait([
    textSizeController.load(),
    highContrastController.load(),
  ]);

  runApp(UrbInclusivaApp(
    textSizeController: textSizeController,
    highContrastController: highContrastController,
  ));
}

class UrbInclusivaApp extends StatelessWidget {
  const UrbInclusivaApp({
    super.key,
    required this.textSizeController,
    required this.highContrastController,
  });

  final TextSizeController textSizeController;
  final HighContrastController highContrastController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Identidade anônima do dispositivo (hash SHA-256 do device_id).
        Provider<DeviceAuthRepository>(
          create: (_) => DeviceAuthRepository(),
        ),

        // Cliente HTTP único; envia o hash em toda requisição.
        Provider<ApiClient>(
          create: (context) => ApiClient(
            deviceIdProvider: context.read<DeviceAuthRepository>().getDeviceId,
          ),
          dispose: (_, client) => client.dispose(),
        ),

        Provider<ValidationRepository>(
          create: (context) =>
              ApiValidationRepository(context.read<ApiClient>()),
        ),

        Provider<ObstacleRepository>(
          create: (context) => ApiObstacleRepository(context.read<ApiClient>()),
        ),

        Provider<ReportRepository>(
          create: (context) => ApiReportRepository(context.read<ApiClient>()),
        ),

        Provider<AccountRepository>(
          create: (context) => ApiAccountRepository(context.read<ApiClient>()),
        ),

        // Estado global do tamanho do texto (reativo).
        ChangeNotifierProvider<TextSizeController>.value(
          value: textSizeController,
        ),

        // Estado global do modo de alto contraste (reativo).
        ChangeNotifierProvider<HighContrastController>.value(
          value: highContrastController,
        ),
      ],
      child: Consumer<HighContrastController>(
        builder: (context, highContrast, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme:
                highContrast.enabled ? AppTheme.highContrast : AppTheme.light,

            // Idioma fixo em pt-BR (também traduz os widgets do Material).
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            initialRoute: AppRoutes.splash,
            routes: {
              AppRoutes.splash: (_) => const SplashPage(),
              AppRoutes.map: (_) => const MapHomePage(),
              AppRoutes.report: (_) => const ReportFormPage(),
              AppRoutes.settings: (_) => const SettingsPage(),
              AppRoutes.deleteAccount: (_) => const DeleteAccountPage(),
            },

            // Aplica o "Tamanho do texto" no app inteiro. O fator do usuário é
            // multiplicado pelo do sistema, então quem já aumentou a fonte no
            // celular continua sendo respeitado.
            builder: (context, child) {
              final userScale =
                  context.select<TextSizeController, double>((c) => c.scale);
              final media = MediaQuery.of(context);
              final systemScale = media.textScaler.scale(1.0);

              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(systemScale * userScale),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child!, // todas as telas, o menu lateral, etc.
                    const Positioned(
                        top: 0, left: 0, right: 0, child: StatusBarCap()),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
