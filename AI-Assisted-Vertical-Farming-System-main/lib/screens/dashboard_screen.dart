import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/farm_data_service.dart';
import '../models/sensor_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      context.read<FarmDataService>().tick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FarmDataService>(
      builder: (context, service, _) {
        final sensors = service.sensors;
        final state = service.plantStateObj;
        final score = service.healthScore;
        final criticalCount = service.alerts.where((a) => a.severity == AlertSeverity.critical).length;

        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(context, criticalCount),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Health Score Hero
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 100),
                      child: _HealthScoreHero(score: score, state: state),
                    ),
                    const SizedBox(height: 20),

                    // Active alerts strip
                    if (service.alerts.isNotEmpty)
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 180),
                        child: _AlertsStrip(alerts: service.alerts.take(2).toList()),
                      ),
                    if (service.alerts.isNotEmpty) const SizedBox(height: 20),

                    // Sensor grid
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 240),
                      child: const SectionHeader(
                        title: 'Live Sensors',
                        subtitle: 'Hydroponic monitoring · Updated every 3s',
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...List.generate(sensors.length, (i) => FadeSlideIn(
                      delay: Duration(milliseconds: 280 + i * 60),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SensorCard(sensor: sensors[i]),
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

  SliverAppBar _buildAppBar(BuildContext context, int criticalCount) {
    return SliverAppBar(
      expandedHeight: 80,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FarmOS', style: Theme.of(context).textTheme.titleMedium),
                Row(
                  children: [
                    PulseDot(color: AppColors.accent, size: 5),
                    const SizedBox(width: 6),
                    Text('LIVE', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 9)),
                  ],
                ),
              ],
            ),
            const Spacer(),
            if (criticalCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentRed.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: AppColors.accentRed.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.crisis_alert_rounded, color: AppColors.accentRed, size: 14),
                    const SizedBox(width: 4),
                    Text('$criticalCount critical',
                      style: const TextStyle(color: AppColors.accentRed, fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Health Score Hero ────────────────────────────────────────────────────────
class _HealthScoreHero extends StatelessWidget {
  final double score;
  final PlantState state;

  const _HealthScoreHero({required this.score, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlowCard(
      glowColor: state.color,
      glowIntensity: 0.2,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(state.icon, color: state.color, size: 20),
              const SizedBox(width: 8),
              StatusBadge(label: 'PLANT STATUS', color: state.color),
              const Spacer(),
              const Icon(Icons.info_outline_rounded, size: 16, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: state.color, height: 1.2)),
                    const SizedBox(height: 6),
                    Text(state.description, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _ScoreRing(score: score, color: state.color),
            ],
          ),
          const SizedBox(height: 16),
          _ScoreBar(score: score, color: state.color),
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  final double score;
  final Color color;
  const _ScoreRing({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: v / 100,
              strokeWidth: 6,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(color),
              strokeCap: StrokeCap.round,
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(v.toStringAsFixed(0),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
                Text('/100', style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.6))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  final double score;
  final Color color;
  const _ScoreBar({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Plant Health Score', style: Theme.of(context).textTheme.bodyMedium),
              Text('${score.toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 6,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Alerts Strip ─────────────────────────────────────────────────────────────
class _AlertsStrip extends StatelessWidget {
  final List<PredictiveAlert> alerts;
  const _AlertsStrip({required this.alerts});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Active Alerts', style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            Text('See all →',
              style: TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        ...alerts.map((a) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _AlertBannerSmall(alert: a),
        )),
      ],
    );
  }
}

class _AlertBannerSmall extends StatelessWidget {
  final PredictiveAlert alert;
  const _AlertBannerSmall({required this.alert});

  @override
  Widget build(BuildContext context) {
    final c = alert.severity.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(alert.icon, color: c, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c)),
                Text(alert.metric, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          if (alert.hoursUntil > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: c.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
              child: Text('${alert.hoursUntil}h', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
            ),
        ],
      ),
    );
  }
}

// ─── Sensor Card ──────────────────────────────────────────────────────────────
class _SensorCard extends StatelessWidget {
  final SensorReading sensor;
  const _SensorCard({required this.sensor});

  @override
  Widget build(BuildContext context) {
    final status = sensor.status;
    final sparkData = sensor.history.map((h) => h.y).toList();

    return GlowCard(
      glowColor: sensor.color,
      glowIntensity: status == SensorStatus.optimal ? 0.08 : 0.18,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: sensor.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: sensor.color.withValues(alpha: 0.25)),
            ),
            child: Icon(sensor.icon, color: sensor.color, size: 22),
          ),
          const SizedBox(width: 14),

          // Name + value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(sensor.name, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(width: 8),
                    StatusBadge(label: status.label, color: status.color),
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedNumber(
                  value: sensor.value,
                  unit: sensor.unit,
                  valueStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: sensor.color,
                    letterSpacing: -0.5,
                  ),
                  unitStyle: TextStyle(
                    fontSize: 12,
                    color: sensor.color.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ideal: ${sensor.idealMin}–${sensor.idealMax} ${sensor.unit}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),

          // Sparkline
          if (sparkData.length >= 4)
            SizedBox(
              width: 70,
              child: SparkLine(data: sparkData, color: sensor.color),
            ),
        ],
      ),
    );
  }
}
