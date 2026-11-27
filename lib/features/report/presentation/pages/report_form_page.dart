import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/obstacle_category.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/widgets/status_bar_scaffold.dart';
import '../../data/models/new_report.dart';
import '../../data/report_repository.dart';
import '../widgets/category_dropdown.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/location_field.dart';

/// Tela de novo registro: localização (automática), categoria e foto.
///
/// Ao confirmar com sucesso, a tela se fecha devolvendo o obstáculo criado
/// (`Navigator.pop(obstacle)`), que o mapa mostra como um pino novo.
class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final LocationService _locationService = LocationService();

  // Quem envia (API ou faz de conta) é escolhido no main.dart, no Provider.
  // `late final` = só é lido na primeira vez que usamos, quando o `context`
  // já pode ser usado.
  late final ReportRepository _repository = context.read<ReportRepository>();

  // Localização
  LatLng? _location;
  LocationException? _locationError;
  bool _isLocating = true; // já começa buscando

  // O que a pessoa escolhe
  ObstacleCategory? _category;
  XFile? _photo;

  // Envio
  bool _isSubmitting = false;

  // Só depois da primeira tentativa de enviar é que mostramos o que falta.
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  // ---------------------------------------------------------------- ações

  Future<void> _fetchLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() => _location = position);
    } on LocationException catch (error) {
      if (!mounted) return;
      setState(() => _locationError = error);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _retryLocation() {
    setState(() {
      _isLocating = true;
      _locationError = null;
    });
    _fetchLocation();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (_isLocating) {
      _showMessage('Aguarde: ainda estamos obtendo a sua localização.');
      return;
    }

    final location = _location;
    final category = _category;
    final photo = _photo;

    // Falta alguma coisa? Mostra os erros e para por aqui.
    if (location == null || category == null || photo == null) {
      setState(() => _showErrors = true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final obstacle = await _repository.submit(
        NewReport(
          latitude: location.latitude,
          longitude: location.longitude,
          category: category,
          photoPath: photo.path,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(obstacle); // devolve o obstáculo ao mapa
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Não foi possível enviar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Atalho para resolver o erro de localização (quando existe um).
  VoidCallback? get _settingsAction => switch (_locationError?.failure) {
        LocationFailure.serviceDisabled => _locationService.openLocationSettings,
        LocationFailure.permissionDeniedForever =>
          _locationService.openAppSettings,
        _ => null,
      };

  String? get _settingsLabel => switch (_locationError?.failure) {
        LocationFailure.serviceDisabled => 'Ligar GPS',
        LocationFailure.permissionDeniedForever => 'Abrir ajustes',
        _ => null,
      };

  // ----------------------------------------------------------------- tela

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Enquanto está enviando, não deixa fechar a tela (nem pelo botão de
    // voltar do Android).
    return PopScope(
      canPop: !_isSubmitting,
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
                      _isSubmitting ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              const SizedBox(height: 8),

              const _FieldLabel('Localização*'),
              LocationField(
                location: _location,
                isLoading: _isLocating,
                errorMessage: _locationError?.message,
                onRetry: _retryLocation,
                onOpenSettings: _settingsAction,
                settingsLabel: _settingsLabel,
              ),
              const SizedBox(height: 24),

              const _FieldLabel('Categoria*'),
              CategoryDropdown(
                value: _category,
                onChanged: (value) => setState(() => _category = value),
                errorText: _showErrors && _category == null
                    ? 'Escolha uma categoria.'
                    : null,
              ),
              const SizedBox(height: 24),

              ImagePickerWidget(
                image: _photo,
                onChanged: (file) => setState(() => _photo = file),
                errorText: _showErrors && _photo == null
                    ? 'A foto é obrigatória: ela comprova que o obstáculo existe.'
                    : null,
              ),
              const SizedBox(height: 32),

              Center(
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    minimumSize: const Size(200, 56),
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                    // Enquanto envia, o botão continua azul (e não cinza).
                    disabledBackgroundColor: scheme.primary,
                    disabledForegroundColor: scheme.onPrimary,
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: scheme.onPrimary,
                          ),
                        )
                      : const Text('Confirmar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rótulo em cima do campo ("Localização*", "Categoria*").
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}