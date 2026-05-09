import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/farm_data_service.dart';
import '../models/sensor_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class MicroclimateScreen extends StatefulWidget {
  const MicroclimateScreen({super.key});

  @override
  State<MicroclimateScreen> createState() => _MicroclimateScreenState();
}

class _MicroclimateScreenState extends State<MicroclimateScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _selectedMetric = 'temperature';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FarmDataService>(
      builder: (context, service, _) {
        final zones = service.zones;
        final imbalancedCount = zones.where((z) => z.balance != ZoneBalance.balanced).length;

        return Scaffold(
          body: NestedScrollView(
            physics: const BouncingScrollPhysics(),
            headerSliverBuilder: (ctx, _) => [
              SliverAppBar(
                pinned: true,
                expandedHeight: 80,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                actions: [
                  if (imbalancedCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: Center(
                        child: StatusBadge(
                          label: '$imbalancedCount zones imbalanced',
                          color: AppColors.accentOrange,
                        ),
                      ),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Microclimate', style: Theme.of(context).appBarTheme.titleTextStyle),
                      Text('Zone mapping & multivariable control',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                bottom: TabBar(
                  controller: _tabs,
                  indicatorColor: AppColors.accent,
                  indicatorWeight: 2,
                  labelColor: AppColors.accent,
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  tabs: const [
                    Tab(text: 'Zone Map'),
                    Tab(text: 'Control Panel'),
                  ],
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabs,
              children: [
                _ZoneMapTab(zones: zones, selectedMetric: _selectedMetric,
                  onMetricChanged: (m) => setState(() => _selectedMetric = m)),
                _ControlPanelTab(zones: zones),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Zone Map Tab ─────────────────────────────────────────────────────────────
class _ZoneMapTab extends StatelessWidget {
  final List<FarmZone> zones;
  final String selectedMetric;
  final ValueChanged<String> onMetricChanged;

  const _ZoneMapTab({
    required this.zones,
    required this.selectedMetric,
    required this.onMetricChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Metric selector
          FadeSlideIn(
            child: _MetricSelector(selected: selectedMetric, onChanged: onMetricChanged),
          ),
          const SizedBox(height: 20),

          // Visual rack grid
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: SectionHeader(
              title: 'Rack Layout',
              subtitle: 'Tap a zone to inspect',
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            child: _RackGrid(zones: zones, metric: selectedMetric),
          ),
          const SizedBox(height: 24),

          // Zone detail cards
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: const SectionHeader(title: 'Zone Details'),
          ),
          const SizedBox(height: 12),
          ...List.generate(zones.length, (i) => FadeSlideIn(
            delay: Duration(milliseconds: 240 + i * 50),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ZoneCard(zone: zones[i]),
            ),
          )),
        ],
      ),
    );
  }
}

class _MetricSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _MetricSelector({required this.selected, required this.onChanged});

  static const metrics = [
    ('temperature', '🌡️ Temp', AppColors.accentOrange),
    ('humidity', '💧 Humidity', AppColors.accentBlue),
    ('airflow', '🌬️ Airflow', AppColors.primaryLight),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: metrics.map((m) {
          final isSelected = selected == m.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onChanged(m.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? m.$3.withValues(alpha: 0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isSelected ? m.$3 : Colors.grey.withValues(alpha: 0.3),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(m.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? m.$3 : Colors.grey,
                  )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RackGrid extends StatelessWidget {
  final List<FarmZone> zones;
  final String metric;

  const _RackGrid({required this.zones, required this.metric});

  Color _valueColor(FarmZone z) {
    switch (z.balance) {
      case ZoneBalance.balanced: return AppColors.accent;
      case ZoneBalance.slightImbalance: return AppColors.accentOrange;
      case ZoneBalance.imbalanced: return AppColors.accentRed;
    }
  }

  String _metricValue(FarmZone z) {
    switch (metric) {
      case 'temperature': return '${z.temperature.toStringAsFixed(1)}°C';
      case 'humidity': return '${z.humidity.toStringAsFixed(0)}%';
      case 'airflow': return '${z.airflow.toStringAsFixed(1)} L/m';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final rack1 = zones.where((z) => z.rack == 1).toList()
      ..sort((a, b) => b.level.compareTo(a.level));
    final rack2 = zones.where((z) => z.rack == 2).toList()
      ..sort((a, b) => b.level.compareTo(a.level));

    return GlowCard(
      glowColor: AppColors.accent,
      glowIntensity: 0.06,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Center(child: Text('Rack A',
                style: Theme.of(context).textTheme.titleSmall))),
              const SizedBox(width: 12),
              Expanded(child: Center(child: Text('Rack B',
                style: Theme.of(context).textTheme.titleSmall))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Column(children: rack1.map((z) => _ZoneCell(zone: z,
                value: _metricValue(z), color: _valueColor(z))).toList())),
              const SizedBox(width: 12),
              Expanded(child: Column(children: rack2.map((z) => _ZoneCell(zone: z,
                value: _metricValue(z), color: _valueColor(z))).toList())),
            ],
          ),
          const SizedBox(height: 12),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.accent, label: 'Balanced'),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.accentOrange, label: 'Slight imbalance'),
              const SizedBox(width: 16),
              _LegendDot(color: AppColors.accentRed, label: 'Imbalanced'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ZoneCell extends StatelessWidget {
  final FarmZone zone;
  final String value;
  final Color color;
  const _ZoneCell({required this.zone, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('L${zone.level}', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
          Text(value, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}

class _ZoneCard extends StatelessWidget {
  final FarmZone zone;
  const _ZoneCard({required this.zone});

  @override
  Widget build(BuildContext context) {
    final c = zone.balance.color;
    return GlowCard(
      glowColor: c,
      glowIntensity: 0.06,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('R${zone.rack}·L${zone.level}',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: c)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(zone.name, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(width: 8),
                    StatusBadge(label: zone.balance.label, color: c),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MinStat(icon: Icons.thermostat_rounded, value: '${zone.temperature.toStringAsFixed(1)}°', color: AppColors.accentOrange),
                    const SizedBox(width: 16),
                    _MinStat(icon: Icons.water_drop_rounded, value: '${zone.humidity.toStringAsFixed(0)}%', color: AppColors.accentBlue),
                    const SizedBox(width: 16),
                    _MinStat(icon: Icons.air_rounded, value: '${zone.airflow.toStringAsFixed(1)} L/m', color: AppColors.primaryLight),
                  ],
                ),
              ],
            ),
          ),
          if (zone.balance != ZoneBalance.balanced)
            Icon(Icons.arrow_forward_ios_rounded, color: c, size: 14),
        ],
      ),
    );
  }
}

class _MinStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _MinStat({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Text(value, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ─── Control Panel Tab ────────────────────────────────────────────────────────
class _ControlPanelTab extends StatefulWidget {
  final List<FarmZone> zones;
  const _ControlPanelTab({required this.zones});

  @override
  State<_ControlPanelTab> createState() => _ControlPanelTabState();
}

class _ControlPanelTabState extends State<_ControlPanelTab> {
  double _fanSpeed = 0.6;
  double _lightIntensity = 0.75;
  double _irrigationRate = 0.5;
  bool _autoBalance = true;
  String? _lastAction;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Conflict awareness banner
          FadeSlideIn(
            child: _ConflictBanner(zones: widget.zones),
          ),
          const SizedBox(height: 20),

          // Auto-balance toggle
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: GlowCard(
              glowColor: _autoBalance ? AppColors.accent : Colors.grey,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: (_autoBalance ? AppColors.accent : Colors.grey).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.auto_mode_rounded,
                      color: _autoBalance ? AppColors.accent : Colors.grey, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Auto-Balance Mode', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text(_autoBalance ? 'System auto-adjusting zone imbalances' : 'Manual control enabled',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: _autoBalance,
                    onChanged: (v) => setState(() => _autoBalance = v),
                    activeThumbColor: AppColors.accent,
                    activeTrackColor: AppColors.accent.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: const SectionHeader(title: 'Manual Controls', subtitle: 'Applied globally across all zones'),
          ),
          const SizedBox(height: 14),

          // Controls
          FadeSlideIn(
            delay: const Duration(milliseconds: 200),
            child: _ControlSlider(
              label: 'Fan Speed',
              icon: Icons.air_rounded,
              color: AppColors.accentBlue,
              value: _fanSpeed,
              unit: '${(_fanSpeed * 100).toStringAsFixed(0)}%',
              onChanged: _autoBalance ? null : (v) => setState(() {
                _fanSpeed = v;
                _lastAction = 'Fan speed set to ${(v * 100).toStringAsFixed(0)}%';
              }),
            ),
          ),
          const SizedBox(height: 12),

          FadeSlideIn(
            delay: const Duration(milliseconds: 240),
            child: _ControlSlider(
              label: 'Grow Light Intensity',
              icon: Icons.light_mode_rounded,
              color: AppColors.accentWarm,
              value: _lightIntensity,
              unit: '${(_lightIntensity * 100).toStringAsFixed(0)}%',
              onChanged: _autoBalance ? null : (v) => setState(() {
                _lightIntensity = v;
                _lastAction = 'Lights set to ${(v * 100).toStringAsFixed(0)}%';
              }),
            ),
          ),
          const SizedBox(height: 12),

          FadeSlideIn(
            delay: const Duration(milliseconds: 280),
            child: _ControlSlider(
              label: 'Irrigation Rate',
              icon: Icons.water_rounded,
              color: AppColors.primaryLight,
              value: _irrigationRate,
              unit: '${(_irrigationRate * 3).toStringAsFixed(1)} L/min',
              onChanged: _autoBalance ? null : (v) => setState(() {
                _irrigationRate = v;
                _lastAction = 'Irrigation set to ${(v * 3).toStringAsFixed(1)} L/min';
              }),
            ),
          ),
          const SizedBox(height: 20),

          // Last action log
          if (_lastAction != null)
            FadeSlideIn(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 16),
                    const SizedBox(width: 10),
                    Text('Action: $_lastAction',
                      style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConflictBanner extends StatelessWidget {
  final List<FarmZone> zones;
  const _ConflictBanner({required this.zones});

  @override
  Widget build(BuildContext context) {
    final imbalanced = zones.where((z) => z.balance == ZoneBalance.imbalanced).toList();
    if (imbalanced.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: AppColors.accent, size: 18),
            const SizedBox(width: 10),
            Text('No zone conflicts detected', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );
    }

    final tempDiff = imbalanced.map((z) => z.temperature).reduce((a, b) => a > b ? a : b) -
                    imbalanced.map((z) => z.temperature).reduce((a, b) => a < b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accentOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accentOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.accentOrange, size: 18),
              const SizedBox(width: 8),
              const Text('Zone Conflict Detected',
                style: TextStyle(color: AppColors.accentOrange, fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${imbalanced.length} zones show temperature variance of ${tempDiff.toStringAsFixed(1)}°C. '
            'Recommend increasing lower-rack fan speed to equalize airflow.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}

class _ControlSlider extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final double value;
  final String unit;
  final ValueChanged<double>? onChanged;

  const _ControlSlider({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    required this.unit,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;
    return GlowCard(
      glowColor: disabled ? Colors.transparent : color,
      glowIntensity: 0.06,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: disabled ? Colors.grey : color, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(label,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14,
                  color: disabled ? Colors.grey : null))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (disabled ? Colors.grey : color).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(unit,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: disabled ? Colors.grey : color,
                  )),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: disabled ? Colors.grey.withValues(alpha: 0.3) : color,
              inactiveTrackColor: (disabled ? Colors.grey : color).withValues(alpha: 0.12),
              thumbColor: disabled ? Colors.grey : color,
              overlayColor: color.withValues(alpha: 0.1),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
            ),
          ),
          if (disabled)
            const Text('Enable manual mode to adjust',
              style: TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
