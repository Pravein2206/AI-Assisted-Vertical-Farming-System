import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/farm_data_service.dart';
import '../models/sensor_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PlantDatabaseScreen extends StatefulWidget {
  const PlantDatabaseScreen({super.key});

  @override
  State<PlantDatabaseScreen> createState() => _PlantDatabaseScreenState();
}

class _PlantDatabaseScreenState extends State<PlantDatabaseScreen> {
  String _filter = 'all';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  static const stages = ['all', 'seedling', 'vegetative', 'flowering', 'mature'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FarmDataService>(
      builder: (context, service, _) {
        var plants = service.plants;
        if (_filter != 'all') plants = plants.where((p) => p.growthStage == _filter).toList();
        if (_searchQuery.isNotEmpty) {
          plants = plants.where((p) =>
            p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            p.species.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
        }

        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 80,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Plant Database', style: Theme.of(context).appBarTheme.titleTextStyle),
                      Text('${service.plants.length} plants tracked · CSV-driven',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // CSV plug-in notice
                    FadeSlideIn(child: _CsvPluginBanner()),
                    const SizedBox(height: 16),

                    // Search
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      child: _SearchBar(
                        controller: _searchCtrl,
                        onChanged: (q) => setState(() => _searchQuery = q),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Stage filter
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      child: _StageFilter(
                        selected: _filter,
                        onChanged: (f) => setState(() => _filter = f),
                        stages: stages,
                        plants: service.plants,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Summary cards
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: _SummaryRow(plants: service.plants),
                    ),
                    const SizedBox(height: 20),

                    // Plants list
                    if (plants.isEmpty)
                      _EmptyState(hasSearch: _searchQuery.isNotEmpty),

                    ...List.generate(plants.length, (i) => FadeSlideIn(
                      delay: Duration(milliseconds: 200 + i * 60),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PlantCard(plant: plants[i]),
                      ),
                    )),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── CSV Banner ───────────────────────────────────────────────────────────────
class _CsvPluginBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accentBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.table_chart_rounded, color: AppColors.accentBlue, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CSV Ready — Plug in your plant data',
                  style: TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.w700, fontSize: 12)),
                Text(
                  'Place plants.csv in assets/data/ with columns: id, name, species, growthStage, tempMin, tempMax, humidityMin, humidityMax, phMin, phMax, ecMin, ecMax, daysInStage, healthScore',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 10),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: const InputDecoration(
          hintText: 'Search plant or species...',
          hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

// ─── Stage Filter ─────────────────────────────────────────────────────────────
class _StageFilter extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final List<String> stages;
  final List<PlantProfile> plants;

  const _StageFilter({
    required this.selected,
    required this.onChanged,
    required this.stages,
    required this.plants,
  });

  Color _stageColor(String stage) {
    switch (stage) {
      case 'seedling': return AppColors.accentWarm;
      case 'vegetative': return AppColors.primaryLight;
      case 'flowering': return const Color(0xFFFF6EC7);
      case 'mature': return AppColors.accent;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: stages.map((stage) {
          final count = stage == 'all'
              ? plants.length
              : plants.where((p) => p.growthStage == stage).length;
          final isSelected = selected == stage;
          final color = stage == 'all' ? AppColors.accent : _stageColor(stage);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(stage),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.withValues(alpha: 0.3),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      stage == 'all' ? 'All' : stage[0].toUpperCase() + stage.substring(1),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? color : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (isSelected ? color : Colors.grey).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text('$count',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? color : Colors.grey,
                        )),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final List<PlantProfile> plants;
  const _SummaryRow({required this.plants});

  @override
  Widget build(BuildContext context) {
    final avgHealth = plants.isEmpty ? 0.0
        : plants.map((p) => p.healthScore).reduce((a, b) => a + b) / plants.length;
    final healthy = plants.where((p) => p.healthScore >= 80).length;

    return Row(
      children: [
        Expanded(child: _SumCard(label: 'Total Plants', value: '${plants.length}', color: AppColors.accent)),
        const SizedBox(width: 10),
        Expanded(child: _SumCard(label: 'Avg Health', value: '${avgHealth.toStringAsFixed(0)}%', color: AppColors.primaryLight)),
        const SizedBox(width: 10),
        Expanded(child: _SumCard(label: 'Thriving', value: '$healthy', color: AppColors.accentWarm)),
      ],
    );
  }
}

class _SumCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SumCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glowColor: color,
      glowIntensity: 0.08,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ─── Plant Card ───────────────────────────────────────────────────────────────
class _PlantCard extends StatelessWidget {
  final PlantProfile plant;
  const _PlantCard({required this.plant});

  Color get _stageColor {
    switch (plant.growthStage) {
      case 'seedling': return AppColors.accentWarm;
      case 'vegetative': return AppColors.primaryLight;
      case 'flowering': return const Color(0xFFFF6EC7);
      case 'mature': return AppColors.accent;
      default: return Colors.grey;
    }
  }

  Color get _healthColor {
    if (plant.healthScore >= 80) return AppColors.accent;
    if (plant.healthScore >= 60) return AppColors.accentOrange;
    return AppColors.accentRed;
  }

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glowColor: _stageColor,
      glowIntensity: 0.07,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _stageColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.eco_rounded, color: _stageColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(plant.name, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: plant.growthStage[0].toUpperCase() + plant.growthStage.substring(1),
                          color: _stageColor,
                        ),
                      ],
                    ),
                    Text(plant.species,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${plant.healthScore.toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _healthColor)),
                  Text('/ 100', style: TextStyle(fontSize: 10, color: _healthColor.withValues(alpha: 0.6))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Health bar
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: plant.healthScore / 100),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 5,
                backgroundColor: _healthColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(_healthColor),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Ideal ranges
          Text('IDEAL RANGES', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 10)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _RangeChip(label: 'Temp', value: '${plant.idealTempMin}–${plant.idealTempMax}°C', color: AppColors.accentOrange),
              _RangeChip(label: 'Humidity', value: '${plant.idealHumidityMin}–${plant.idealHumidityMax}%', color: AppColors.accentBlue),
              _RangeChip(label: 'pH', value: '${plant.idealPhMin}–${plant.idealPhMax}', color: AppColors.primaryLight),
              _RangeChip(label: 'EC', value: '${plant.idealEcMin}–${plant.idealEcMax} mS', color: AppColors.accent),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 13, color: Colors.grey),
              const SizedBox(width: 4),
              Text('Day ${plant.daysInCurrentStage} in ${plant.growthStage} stage',
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RangeChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.7), fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasSearch;
  const _EmptyState({required this.hasSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, color: Colors.grey, size: 48),
            const SizedBox(height: 12),
            Text(
              hasSearch ? 'No plants match your search' : 'No plants in this stage',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
