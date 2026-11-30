import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_routes.dart';
import '../../data/device_auth_repository.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final auth = context.read<DeviceAuthRepository>();
    final minimumDelay = Future<void>.delayed(AppConstants.splashDuration);

    // Já deixa o ID do aparelho pronto para a primeira requisição do mapa.
    try {
      await auth.getDeviceId();
    } catch (_) {
      // Sem problema: o interceptador tenta de novo na primeira requisição.
    }

    await minimumDelay;
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.map);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Semantics(
          label: 'Carregando ${AppConstants.appName}',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo_app.png',
                width: 96,
                height: 96,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                  children: [
                    TextSpan(
                      text:
                          'Urb', // Ex: primeira metade de AppConstants.appName
                      style: TextStyle(color: scheme.tertiary),
                    ),
                    TextSpan(
                      text:
                          'Inclusiva', // Ex: segunda metade de AppConstants.appName
                      style:
                          TextStyle(color: scheme.primary), // Sua segunda cor
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: scheme.tertiary),
            ],
          ),
        ),
      ),
    );
  }
}
