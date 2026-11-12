import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../services/occurrence_provider.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/occurrence_card.dart';
import '../widgets/quick_alert_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();

  void _centerOnUserLocation(OccurrenceProvider provider) async {
    try {
      await provider.fetchCurrentLocation();
      if (provider.currentPosition != null) {
        _mapController.move(
          LatLng(
            provider.currentPosition!.latitude,
            provider.currentPosition!.longitude,
          ),
          16.0,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erro ao obter localização.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showAddOccurrenceDialog(BuildContext context, String type, String defaultTitle) {
    final provider = Provider.of<OccurrenceProvider>(context, listen: false);
    final titleController = TextEditingController(text: defaultTitle);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Relatar Obstáculo',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Identificação anônima registrada via ID do dispositivo.',
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Semantics(
                textField: true,
                label: "Descrição do obstáculo",
                child: TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Descrição do Alerta',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50, // Área de toque >= 48dp
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.primary,
                    foregroundColor: Theme.of(ctx).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      provider.addQuickOccurrence(type, titleController.text.trim());
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Alerta registrado com sucesso!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Confirmar e Registrar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final occurrenceProvider = Provider.of<OccurrenceProvider>(context);

    final double initialLat = occurrenceProvider.currentPosition?.latitude ?? -23.55052;
    final double initialLng = occurrenceProvider.currentPosition?.longitude ?? -46.633308;
    final LatLng userLatLng = LatLng(initialLat, initialLng);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Mapa interativo com Pins de ocorrências e localização do usuário
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userLatLng,
              initialZoom: 15.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'app_acessibilidade_urbana',
              ),
              MarkerLayer(
                markers: [
                  // Marcador da posição atual do usuário
                  Marker(
                    point: userLatLng,
                    width: 50,
                    height: 50,
                    child: Semantics(
                      label: "Sua localização atual",
                      child: Container(
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Marcadores para cada ocorrência cadastrada
                  ...occurrenceProvider.occurrences.map((occurrence) {
                    return Marker(
                      point: LatLng(occurrence.latitude, occurrence.longitude),
                      width: 48,
                      height: 48,
                      child: Semantics(
                        button: true,
                        label: "Obstáculo: ${occurrence.title}. ${occurrence.confirmations} confirmações.",
                        child: GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${occurrence.title} (${occurrence.confirmations} confirmações)'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorScheme.secondary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // 2. Barra de busca superior acessível
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: CustomSearchBar(
                onSubmitted: (query) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Buscando rotas acessíveis para: $query'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                onFilterPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Filtros de acessibilidade abertos.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
          ),

          // 3. Botão Flutuante de Recentralização no GPS (Tamanho de Toque >= 48x48dp e Semantics)
          Positioned(
            right: 16,
            bottom: 300,
            child: Semantics(
              label: "Centralizar mapa na minha localização atual",
              button: true,
              child: SizedBox(
                width: 52,
                height: 52, // Mínimo 48dp garantido
                child: FloatingActionButton(
                  heroTag: "btn_gps_center",
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.primary,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: colorScheme.outline,
                      width: 1.5,
                    ),
                  ),
                  onPressed: () => _centerOnUserLocation(occurrenceProvider),
                  child: const Icon(Icons.my_location, size: 26),
                ),
              ),
            ),
          ),

          // 4. DraggableScrollableSheet - Painel Inferior de Ocorrências e Relatos Rápido
          DraggableScrollableSheet(
            initialChildSize: 0.35,
            minChildSize: 0.15,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: Border.all(
                    color: colorScheme.outline,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    // Indicador de Arrasto
                    Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    // Cabeçalho e Título do Painel
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        "Relatar Obstáculo Rápido",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Botões de Alerta Rápido em rolagem horizontal (Buracos, Calçadas Irregulares, Rampas, Bloqueios)
                    SizedBox(
                      height: 95,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        children: [
                          QuickAlertButton(
                            label: "Buraco / Piso",
                            icon: Icons.warning_amber_rounded,
                            onTap: () => _showAddOccurrenceDialog(
                              context,
                              'buraco',
                              'Buraco / Calçada Danificada',
                            ),
                          ),
                          QuickAlertButton(
                            label: "Calçada Irregular",
                            icon: Icons.texture_outlined,
                            onTap: () => _showAddOccurrenceDialog(
                              context,
                              'calcada_irregular',
                              'Calçada com desnivelamento ou obstáculo',
                            ),
                          ),
                          QuickAlertButton(
                            label: "Sem Rampa",
                            icon: Icons.accessible_forward_outlined,
                            onTap: () => _showAddOccurrenceDialog(
                              context,
                              'rampa_inexistente',
                              'Rampa ausente ou inacessível',
                            ),
                          ),
                          QuickAlertButton(
                            label: "Obras na Via",
                            icon: Icons.construction_outlined,
                            onTap: () => _showAddOccurrenceDialog(
                              context,
                              'obras',
                              'Bloqueio temporário devido a obras',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1),

                    // Seção de Ocorrências e Relatos Próximos na Região
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Ocorrências na Região",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${occurrenceProvider.occurrences.length} relatos",
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Lista de Cards de Ocorrências
                    if (occurrenceProvider.occurrences.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            "Nenhum obstáculo relatado nesta região ainda.",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: occurrenceProvider.occurrences.length,
                        itemBuilder: (context, index) {
                          final item = occurrenceProvider.occurrences[index];
                          final hasConfirmed = occurrenceProvider.hasUserConfirmed(item.id);

                          return OccurrenceCard(
                            occurrence: item,
                            hasConfirmed: hasConfirmed,
                            onValidate: () {
                              occurrenceProvider.confirmOccurrence(item.id);
                            },
                          );
                        },
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
