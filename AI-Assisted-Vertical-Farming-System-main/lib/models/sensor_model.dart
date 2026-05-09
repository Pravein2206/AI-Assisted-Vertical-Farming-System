import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─── Sensor Reading ───────────────────────────────────────────────────────────

class SensorReading {
  final String id;
  final String name;
  final double value;
  final String unit;
  final double min;
  final double max;
  final double idealMin;
  final double idealMax;
  final IconData icon;
  final Color color;
  final List<FlSpotData> history; // last 24 data points

  const SensorReading({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.idealMin,
    required this.idealMax,
    required this.icon,
    required this.color,
    required this.history,
  });

  SensorStatus get status {
    if (value < idealMin - (idealMin * 0.1) || value > idealMax + (idealMax * 0.1)) {
      return SensorStatus.critical;
    } else if (value < idealMin || value > idealMax) {
      return SensorStatus.warning;
    }
    return SensorStatus.optimal;
  }

  double get normalizedValue => ((value - min) / (max - min)).clamp(0.0, 1.0);
}

class FlSpotData {
  final double x;
  final double y;
  const FlSpotData(this.x, this.y);
}

enum SensorStatus { optimal, warning, critical }

extension SensorStatusExt on SensorStatus {
  Color get color {
    switch (this) {
      case SensorStatus.optimal: return AppColors.accent;
      case SensorStatus.warning: return AppColors.accentOrange;
      case SensorStatus.critical: return AppColors.accentRed;
    }
  }

  String get label {
    switch (this) {
      case SensorStatus.optimal: return 'OPTIMAL';
      case SensorStatus.warning: return 'WARNING';
      case SensorStatus.critical: return 'CRITICAL';
    }
  }
}

// ─── Plant State ──────────────────────────────────────────────────────────────

class PlantState {
  final String name;
  final String description;
  final Color color;
  final IconData icon;

  const PlantState({
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
  });
}

// ─── Predictive Alert ─────────────────────────────────────────────────────────

class PredictiveAlert {
  final String id;
  final String title;
  final String message;
  final String recommendation;
  final AlertSeverity severity;
  final int hoursUntil;
  final String metric;
  final IconData icon;
  final bool isAutomatable;

  const PredictiveAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.recommendation,
    required this.severity,
    required this.hoursUntil,
    required this.metric,
    required this.icon,
    this.isAutomatable = false,
  });
}

enum AlertSeverity { info, warning, critical }

extension AlertSeverityExt on AlertSeverity {
  Color get color {
    switch (this) {
      case AlertSeverity.info: return AppColors.accentBlue;
      case AlertSeverity.warning: return AppColors.accentOrange;
      case AlertSeverity.critical: return AppColors.accentRed;
    }
  }

  String get label {
    switch (this) {
      case AlertSeverity.info: return 'INFO';
      case AlertSeverity.warning: return 'WARNING';
      case AlertSeverity.critical: return 'CRITICAL';
    }
  }
}

// ─── Zone (Microclimate) ──────────────────────────────────────────────────────

class FarmZone {
  final String id;
  final String name;
  final int rack;
  final int level;
  final double temperature;
  final double humidity;
  final double airflow;
  final ZoneBalance balance;

  const FarmZone({
    required this.id,
    required this.name,
    required this.rack,
    required this.level,
    required this.temperature,
    required this.humidity,
    required this.airflow,
    required this.balance,
  });
}

enum ZoneBalance { balanced, slightImbalance, imbalanced }

extension ZoneBalanceExt on ZoneBalance {
  Color get color {
    switch (this) {
      case ZoneBalance.balanced: return AppColors.accent;
      case ZoneBalance.slightImbalance: return AppColors.accentOrange;
      case ZoneBalance.imbalanced: return AppColors.accentRed;
    }
  }

  String get label {
    switch (this) {
      case ZoneBalance.balanced: return 'Balanced';
      case ZoneBalance.slightImbalance: return 'Slight Imbalance';
      case ZoneBalance.imbalanced: return 'Imbalanced';
    }
  }
}

// ─── Plant Database Entry ─────────────────────────────────────────────────────

class PlantProfile {
  final String id;
  final String name;
  final String species;
  final String growthStage; // seedling, vegetative, flowering, mature
  final double idealTempMin;
  final double idealTempMax;
  final double idealHumidityMin;
  final double idealHumidityMax;
  final double idealPhMin;
  final double idealPhMax;
  final double idealEcMin;
  final double idealEcMax;
  final int daysInCurrentStage;
  final double healthScore;

  const PlantProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.growthStage,
    required this.idealTempMin,
    required this.idealTempMax,
    required this.idealHumidityMin,
    required this.idealHumidityMax,
    required this.idealPhMin,
    required this.idealPhMax,
    required this.idealEcMin,
    required this.idealEcMax,
    required this.daysInCurrentStage,
    required this.healthScore,
  });

  // TODO: Factory constructor to build from CSV row
  // factory PlantProfile.fromCsv(List<dynamic> row) { ... }
  // PLUG IN CSV HERE: When you provide the CSV, map columns to fields above.
  // Expected CSV columns: id, name, species, growthStage, tempMin, tempMax,
  //   humidityMin, humidityMax, phMin, phMax, ecMin, ecMax, daysInStage, healthScore
}
