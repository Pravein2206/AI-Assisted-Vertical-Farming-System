import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/farm_data_service.dart';
import '../models/sensor_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FarmDataService>(
      builder: (context, service, _) {
        final alerts = service.alerts;
        final criticals = alerts.where((a) => a.severity == AlertSeverity.critical).toList();
        final warnings = alerts.where((a) => a.severity == AlertSeverity.warning).toList();
        final infos = alerts.where((a) => a.severity == AlertSeverity.info).toList();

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
                      Text('Predictive Alerts',
                        style: Theme.of(context).appBarTheme.titleTextStyle),
                      Text('AI-powered 6-hour forecasting',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 6h forecast banner
                    FadeSlideIn(child: _ForecastBanner(alerts: alerts)),
                    const SizedBox(height: 24),

                    if (alerts.isEmpty)
                      FadeSlideIn(child: _EmptyAlerts()),

                    if (criticals.isNotEmpty) ...[
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 100),
                        child: SectionHeader(
                          title: 'Critical',
                          subtitle: 'Requires immediate attention',
                          trailing: StatusBadge(
                            label: '${criticals.length}',
                            color: AppColors.accentRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(criticals.length, (i) => FadeSlideIn(
                        delay: Duration(milliseconds: 140 + i * 70),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AlertCard(alert: criticals[i]),
                        ),
                      )),
                      const SizedBox(height: 16),
                    ],

                    if (warnings.isNotEmpty) ...[
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 200),
                        child: SectionHeader(
                          title: 'Warnings',
                          subtitle: 'Action recommended within 6 hours',
                          trailing: StatusBadge(label: '${warnings.length}', color: AppColors.accentOrange),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(warnings.length, (i) => FadeSlideIn(
                        delay: Duration(milliseconds: 240 + i * 70),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AlertCard(alert: warnings[i]),
                        ),
                      )),
                      const SizedBox(height: 16),
                    ],

                    if (infos.isNotEmpty) ...[
                      FadeSlideIn(
                        delay: const Duration(milliseconds: 300),
                        child: SectionHeader(
                          title: 'Optimizations',
                          subtitle: 'Energy and efficiency suggestions',
                          trailing: StatusBadge(label: '${infos.length}', color: AppColors.accentBlue),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(infos.length, (i) => FadeSlideIn(
                        delay: Duration(milliseconds: 340 + i * 70),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AlertCard(alert: infos[i]),
                        ),
                      )),
                    ],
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

// ─── Forecast Banner ──────────────────────────────────────────────────────────
class _ForecastBanner extends StatelessWidget {
  final List<PredictiveAlert> alerts;
  const _ForecastBanner({required this.alerts});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final criticals = alerts.where((a) => a.severity == AlertSeverity.critical).length;
    final warnings = alerts.where((a) => a.severity == AlertSeverity.warning).length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
            ? [AppColors.primaryDark, AppColors.darkCard]
            : [AppColors.primary.withValues(alpha: 0.08), AppColors.lightCard],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.accent, size: 18),
              const SizedBox(width: 8),
              Text('6-Hour Forecast', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text('AI Model Active', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ForecastStat(label: 'Critical', value: criticals, color: AppColors.accentRed),
              const SizedBox(width: 12),
              _ForecastStat(label: 'Warnings', value: warnings, color: AppColors.accentOrange),
              const SizedBox(width: 12),
              _ForecastStat(
                label: 'Optimizations',
                value: alerts.where((a) => a.severity == AlertSeverity.info).length,
                color: AppColors.accentBlue,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _TimelineBar(alerts: alerts),
        ],
      ),
    );
  }
}

class _ForecastStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _ForecastStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text('$value', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _TimelineBar extends StatelessWidget {
  final List<PredictiveAlert> alerts;
  const _TimelineBar({required this.alerts});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Next 6 hours', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
        const SizedBox(height: 8),
        Stack(
          children: [
            // Background bar
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.darkBorder,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            // Alert markers
            ...alerts.where((a) => a.hoursUntil > 0).map((a) {
              final frac = (a.hoursUntil / 6).clamp(0.0, 1.0);
              return FractionallySizedBox(
                widthFactor: 1 - frac + 0.04,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: a.severity.color.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              );
            }),
            // Time labels
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Now', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text('+2h', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text('+4h', style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text('+6h', style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ],
    );
  }
}

// ─── Alert Card ───────────────────────────────────────────────────────────────
class _AlertCard extends StatefulWidget {
  final PredictiveAlert alert;
  const _AlertCard({required this.alert});

  @override
  State<_AlertCard> createState() => _AlertCardState();
}

class _AlertCardState extends State<_AlertCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.alert.severity.color;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.withValues(alpha: _expanded ? 0.4 : 0.2), width: 1),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.alert.icon, color: c, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(widget.alert.title,
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c)),
                            ),
                            if (widget.alert.hoursUntil > 0)
                              StatusBadge(label: 'in ${widget.alert.hoursUntil}h', color: c),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(widget.alert.metric,
                          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        Text(widget.alert.message,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: c.withValues(alpha: 0.6),
                    size: 20,
                  ),
                ],
              ),
            ),

            // Expanded section
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(color: c.withValues(alpha: 0.2)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.lightbulb_rounded, color: c, size: 15),
                            const SizedBox(width: 6),
                            Text('Recommendation',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(widget.alert.recommendation,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            if (widget.alert.isAutomatable)
                              Expanded(
                                child: _ActionButton(
                                  label: 'Automate Fix',
                                  icon: Icons.auto_fix_high_rounded,
                                  color: c,
                                  onTap: () {
                                    context.read<FarmDataService>().automateAction(widget.alert.id);
                                    _showAutomatedSnackbar(context, widget.alert.title);
                                  },
                                ),
                              ),
                            if (widget.alert.isAutomatable) const SizedBox(width: 10),
                            Expanded(
                              child: _ActionButton(
                                label: 'Dismiss',
                                icon: Icons.check_rounded,
                                color: Colors.grey,
                                onTap: () => context.read<FarmDataService>().dismissAlert(widget.alert.id),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAutomatedSnackbar(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.auto_fix_high_rounded, color: AppColors.accent, size: 18),
            const SizedBox(width: 10),
            Text('Automated: $title'),
          ],
        ),
        backgroundColor: AppColors.darkCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyAlerts extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco_rounded, color: AppColors.accent, size: 40),
            ),
            const SizedBox(height: 16),
            Text('All Clear!', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.accent)),
            const SizedBox(height: 8),
            Text('No alerts predicted in the next 6 hours.\nYour farm is thriving.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
