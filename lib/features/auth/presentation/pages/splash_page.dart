import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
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

    // Já deixa o hash pronto para a primeira requisição do mapa.
    try {
      await auth.getDeviceHash();
    } catch (_) {
      // Sem problema: o interceptador tenta de novo na primeira requisição.
    }

    await minimumDelay;
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.map);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandPrimary,
      body: Center(
        child: Semantics(
          label: 'Carregando ${AppConstants.appName}',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TODO: trocar pelo logo (Image.asset) quando o asset existir.
              Icon(Icons.accessible_forward, size: 96, color: AppColors.alertAction),
              SizedBox(height: 16),
              Text(
                AppConstants.appName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 32),
              CircularProgressIndicator(color: AppColors.alertAction),
            ],
          ),
        ),
      ),
    );
  }
}