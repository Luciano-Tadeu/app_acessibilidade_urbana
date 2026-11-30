import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/status_bar_scaffold.dart';
import '../../data/account_repository.dart';

/// Confirmação da exclusão da conta anônima e de todos os dados do aparelho.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  bool _isDeleting = false;

  Future<void> _deleteAccount() async {
    if (_isDeleting) return;
    setState(() => _isDeleting = true);

    try {
      await context.read<AccountRepository>().deleteAccount();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showMessage(error.message);
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showMessage('Não foi possível excluir a conta. Tente novamente.');
      return;
    }

    if (!mounted) return;

    // Fecha o app. A conta será recriada na próxima abertura, mas sem os
    // pinos e validações antigos (o backend já apagou tudo).
    try {
      await SystemNavigator.pop();
    } catch (_) {
      // Plataforma sem suporte ao fechamento: segue para liberar a tela.
    }

    // Em plataformas onde o fechamento não é permitido (ex.: iOS), a tela
    // continua aberta; libera os botões e informa que a conta já foi apagada.
    if (!mounted) return;
    setState(() => _isDeleting = false);
    _showMessage('Conta excluída. Feche o app para concluir.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_isDeleting,
      child: StatusBarScaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Voltar',
                  color: scheme.primary,
                  onPressed:
                      _isDeleting ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Excluir conta e dados',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Esta ação é permanente e não pode ser desfeita.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.exitAction,
                    width: 2,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DeleteItem('Sua conta anônima deste aparelho'),
                    _DeleteItem('Todos os pinos que você criou'),
                    _DeleteItem('As fotos dos seus pinos'),
                    _DeleteItem('Todas as validações que você enviou'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Se você abrir o app novamente, uma nova conta anônima será '
                'criada, mas sem os pinos e dados anteriores.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface.withAlpha(170),
                    ),
              ),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed:
                    _isDeleting ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isDeleting ? null : _deleteAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.exitAction,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.exitAction,
                  disabledForegroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(56),
                ),
                child: _isDeleting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Excluir conta e dados'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteItem extends StatelessWidget {
  const _DeleteItem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.delete_forever_outlined,
            size: 20,
            color: AppColors.exitAction,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
