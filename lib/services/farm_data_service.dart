import 'dart:math';
import 'package:flutter/material.dart';
import '../models/sensor_model.dart';
import '../theme/app_theme.dart';

/// FarmDataService — Simulates real-time sensor data.
/// SWAP OUT the mock generators below with your ESP32/MQTT stream.
class FarmDataService extends ChangeNotifier {
  final Random _rng = Random();
  
  // ─── Simulated sensor state ───────────────────────────────────────────────
  double _temp = 24.2;
  double _humidity = 68.0;
  double _ph = 6.3;
  double _ec = 2.1;
  double _waterLevel = 74.0;
  double _flowRate = 1.8;
  double _lightLux = 420.0;
  double _plantHealthScore = 82.0;

  List<FlSpotData> _tempHistory = [];
  List<FlSpotData> _humidityHistory = [];
  List<FlSpotData> _phHistory = [];
  List<FlSpotData> _ecHistory = [];

  List<PlantProfile> _plants = [];
  List<FarmZone> _zones = [];
  List<PredictiveAlert> _alerts = [];

  FarmDataService() {
    _initHistory();
    _initPlants();
    _initZones();
    _generateAlerts();
  }

  // ─── Getters ─────────────────────────────────────────────────────────────
  List<SensorReading> get sensors => _buildSensors();
  List<PlantProfile> get plants => _plants;
  List<FarmZone> get zones => _zones;
  List<PredictiveAlert> get alerts => _alerts;
  double get healthScore => _plantHealthScore;
  String get plantState => _derivePlantState();
  PlantState get plantStateObj => _derivePlantStateObj();

  // ─── Tick (call this on a timer to simulate live data) ───────────────────
  void tick() {
    _temp += (_rng.nextDouble() - 0.5) * 0.4;
    _humidity += (_rng.nextDouble() - 0.5) * 1.2;
    _ph += (_rng.nextDouble() - 0.5) * 0.05;
    _ec += (_rng.nextDouble() - 0.5) * 0.03;
    _waterLevel -= _rng.nextDouble() * 0.2;
    _flowRate += (_rng.nextDouble() - 0.5) * 0.1;
    _lightLux += (_rng.nextDouble() - 0.5) * 15;

    _temp = _temp.clamp(18.0, 34.0);
    _humidity = _humidity.clamp(40.0, 95.0);
    _ph = _ph.clamp(5.0, 8.0);
    _ec = _ec.clamp(0.5, 4.0);
    _waterLevel = _waterLevel.clamp(0.0, 100.0);
    _flowRate = _flowRate.clamp(0.5, 4.0);
    _lightLux = _lightLux.clamp(100.0, 800.0);

    _updateHistory();
    _recalcHealthScore();
    _generateAlerts();
    _updateZones();
    notifyListeners();
  }

  // ─── Private helpers ──────────────────────────────────────────────────────
  void _initHistory() {
    for (int i = 23; i >= 0; i--) {
      _tempHistory.add(FlSpotData(i.toDouble(), 23 + _rng.nextDouble() * 4));
      _humidityHistory.add(FlSpotData(i.toDouble(), 60 + _rng.nextDouble() * 15));
      _phHistory.add(FlSpotData(i.toDouble(), 6.0 + _rng.nextDouble() * 0.8));
      _ecHistory.add(FlSpotData(i.toDouble(), 1.8 + _rng.nextDouble() * 0.6));
    }
  }

  void _updateHistory() {
    void addPoint(List<FlSpotData> list, double val) {
      list.add(FlSpotData(list.last.x + 1, val));
      if (list.length > 24) list.removeAt(0);
    }
    addPoint(_tempHistory, _temp);
    addPoint(_humidityHistory, _humidity);
    addPoint(_phHistory, _ph);
    addPoint(_ecHistory, _ec);
  }

  List<SensorReading> _buildSensors() => [
    SensorReading(
      id: 'temp', name: 'Temperature', value: double.parse(_temp.toStringAsFixed(1)),
      unit: '°C', min: 10, max: 40, idealMin: 20, idealMax: 28,
      icon: Icons.thermostat_rounded, color: AppColors.accentOrange,
      history: _tempHistory,
    ),
    SensorReading(
      id: 'humidity', name: 'Humidity', value: double.parse(_humidity.toStringAsFixed(1)),
      unit: '%', min: 30, max: 100, idealMin: 60, idealMax: 80,
      icon: Icons.water_drop_rounded, color: AppColors.accentBlue,
      history: _humidityHistory,
    ),
    SensorReading(
      id: 'ph', name: 'Water pH', value: double.parse(_ph.toStringAsFixed(2)),
      unit: 'pH', min: 4, max: 9, idealMin: 5.5, idealMax: 7.0,
      icon: Icons.science_rounded, color: AppColors.primaryLight,
      history: _phHistory,
    ),
    SensorReading(
      id: 'ec', name: 'EC (Nutrients)', value: double.parse(_ec.toStringAsFixed(2)),
      unit: 'mS/cm', min: 0, max: 5, idealMin: 1.5, idealMax: 2.5,
      icon: Icons.bolt_rounded, color: AppColors.accent,
      history: _ecHistory,
    ),
    SensorReading(
      id: 'water', name: 'Water Level', value: double.parse(_waterLevel.toStringAsFixed(1)),
      unit: '%', min: 0, max: 100, idealMin: 30, idealMax: 100,
      icon: Icons.water_rounded, color: AppColors.accentBlue,
      history: _tempHistory, // reuse for demo
    ),
    SensorReading(
      id: 'flow', name: 'Flow Rate', value: double.parse(_flowRate.toStringAsFixed(2)),
      unit: 'L/min', min: 0, max: 5, idealMin: 1.0, idealMax: 3.0,
      icon: Icons.stream_rounded, color: AppColors.primaryLight,
      history: _ecHistory,
    ),
    SensorReading(
      id: 'light', name: 'Light (PPFD)', value: double.parse(_lightLux.toStringAsFixed(0)),
      unit: 'lux', min: 0, max: 1000, idealMin: 300, idealMax: 600,
      icon: Icons.light_mode_rounded, color: AppColors.accentWarm,
      history: _humidityHistory,
    ),
  ];

  void _recalcHealthScore() {
    double score = 100;
    final sensors = _buildSensors();
    for (final s in sensors) {
      if (s.status == SensorStatus.warning) score -= 5;
      if (s.status == SensorStatus.critical) score -= 12;
    }
    _plantHealthScore = score.clamp(0, 100);
  }

  String _derivePlantState() {
    if (_plantHealthScore >= 80) return 'Thriving';
    if (_plantHealthScore >= 60) return 'Mild Stress';
    if (_plantHealthScore >= 40) return 'Moderate Stress';
    return 'Critical State';
  }

  PlantState _derivePlantStateObj() {
    final score = _plantHealthScore;
    if (score >= 80) {
      return const PlantState(
        name: 'Thriving', 
        description: 'All parameters within optimal range. Growth rate is excellent.',
        color: AppColors.accent,
        icon: Icons.eco_rounded,
      );
    } else if (score >= 60) {
      return const PlantState(
        name: 'Mild Heat Stress + Elevated Disease Risk',
        description: 'Temperature trending upward. Monitor humidity to prevent fungal growth.',
        color: AppColors.accentOrange,
        icon: Icons.warning_amber_rounded,
      );
    } else if (score >= 40) {
      return const PlantState(
        name: 'Moderate Stress',
        description: 'Multiple parameters out of range. Immediate action recommended.',
        color: AppColors.accentOrange,
        icon: Icons.report_rounded,
      );
    }
    return const PlantState(
      name: 'Critical — Immediate Action',
      description: 'Plant survival at risk. Check all systems immediately.',
      color: AppColors.accentRed,
      icon: Icons.crisis_alert_rounded,
    );
  }

  void _generateAlerts() {
    _alerts = [];
    if (_waterLevel < 30) {
      final hoursLeft = (_waterLevel / 4).ceil();
      _alerts.add(PredictiveAlert(
        id: 'water_low',
        title: 'Water Reservoir Depleting',
        message: 'At current flow rate, reservoir will deplete in ~$hoursLeft hours.',
        recommendation: 'Refill reservoir or reduce flow rate by 15%.',
        severity: _waterLevel < 15 ? AlertSeverity.critical : AlertSeverity.warning,
        hoursUntil: hoursLeft,
        metric: 'Water Level: ${_waterLevel.toStringAsFixed(0)}%',
        icon: Icons.water_drop_rounded,
        isAutomatable: true,
      ));
    }
    if (_humidity > 78) {
      _alerts.add(PredictiveAlert(
        id: 'mold_risk',
        title: 'Mold Risk Increasing',
        message: 'Based on current humidity trends, mold risk increases in ~4 hours.',
        recommendation: 'Increase airflow by 20% or reduce humidity target by 5%.',
        severity: AlertSeverity.warning,
        hoursUntil: 4,
        metric: 'Humidity: ${_humidity.toStringAsFixed(0)}%',
        icon: Icons.air_rounded,
        isAutomatable: true,
      ));
    }
    if (_ph < 5.5 || _ph > 7.0) {
      _alerts.add(PredictiveAlert(
        id: 'ph_out',
        title: 'pH Out of Optimal Range',
        message: 'pH is ${_ph.toStringAsFixed(2)} — outside 5.5–7.0 target for hydroponics.',
        recommendation: 'Adjust nutrient solution. Add pH up/down solution.',
        severity: AlertSeverity.critical,
        hoursUntil: 0,
        metric: 'pH: ${_ph.toStringAsFixed(2)}',
        icon: Icons.science_rounded,
        isAutomatable: false,
      ));
    }
    if (_lightLux > 580) {
      _alerts.add(PredictiveAlert(
        id: 'light_energy',
        title: 'Energy Optimization Available',
        message: 'Reducing lighting by 10% could save ~12% energy with no growth impact.',
        recommendation: 'Dim grow lights from current output to 90%.',
        severity: AlertSeverity.info,
        hoursUntil: 0,
        metric: 'Light: ${_lightLux.toStringAsFixed(0)} lux',
        icon: Icons.light_mode_rounded,
        isAutomatable: true,
      ));
    }
    if (_temp > 27) {
      _alerts.add(PredictiveAlert(
        id: 'heat_stress',
        title: 'Heat Stress Predicted',
        message: 'Temperature trending upward. Risk of heat stress in ~2 hours.',
        recommendation: 'Increase ventilation or reduce lighting intensity.',
        severity: AlertSeverity.warning,
        hoursUntil: 2,
        metric: 'Temp: ${_temp.toStringAsFixed(1)}°C',
        icon: Icons.thermostat_rounded,
        isAutomatable: true,
      ));
    }
  }

  void _initPlants() {
    // PLUG IN CSV HERE:
    // Replace this list with: CsvService.loadPlants('assets/data/plants.csv')
    // See PlantProfile.fromCsv() in sensor_model.dart for the expected format.
    _plants = [
      const PlantProfile(
        id: 'p1', name: 'Lettuce A', species: 'Lactuca sativa',
        growthStage: 'vegetative',
        idealTempMin: 18, idealTempMax: 24,
        idealHumidityMin: 60, idealHumidityMax: 70,
        idealPhMin: 6.0, idealPhMax: 7.0,
        idealEcMin: 0.8, idealEcMax: 1.6,
        daysInCurrentStage: 12, healthScore: 87,
      ),
      const PlantProfile(
        id: 'p2', name: 'Basil B', species: 'Ocimum basilicum',
        growthStage: 'flowering',
        idealTempMin: 20, idealTempMax: 28,
        idealHumidityMin: 55, idealHumidityMax: 75,
        idealPhMin: 5.5, idealPhMax: 6.5,
        idealEcMin: 1.0, idealEcMax: 1.6,
        daysInCurrentStage: 7, healthScore: 74,
      ),
      const PlantProfile(
        id: 'p3', name: 'Spinach C', species: 'Spinacia oleracea',
        growthStage: 'seedling',
        idealTempMin: 15, idealTempMax: 20,
        idealHumidityMin: 60, idealHumidityMax: 80,
        idealPhMin: 6.0, idealPhMax: 7.0,
        idealEcMin: 1.8, idealEcMax: 2.3,
        daysInCurrentStage: 3, healthScore: 91,
      ),
    ];
  }

  void _initZones() {
    _zones = [
      FarmZone(id: 'z1', name: 'Rack A — Top', rack: 1, level: 3, temperature: 25.1, humidity: 67, airflow: 1.8, balance: ZoneBalance.balanced),
      FarmZone(id: 'z2', name: 'Rack A — Mid', rack: 1, level: 2, temperature: 24.3, humidity: 69, airflow: 1.6, balance: ZoneBalance.slightImbalance),
      FarmZone(id: 'z3', name: 'Rack A — Low', rack: 1, level: 1, temperature: 23.0, humidity: 72, airflow: 1.2, balance: ZoneBalance.imbalanced),
      FarmZone(id: 'z4', name: 'Rack B — Top', rack: 2, level: 3, temperature: 25.4, humidity: 65, airflow: 1.9, balance: ZoneBalance.balanced),
      FarmZone(id: 'z5', name: 'Rack B — Mid', rack: 2, level: 2, temperature: 24.8, humidity: 68, airflow: 1.7, balance: ZoneBalance.balanced),
      FarmZone(id: 'z6', name: 'Rack B — Low', rack: 2, level: 1, temperature: 23.5, humidity: 74, airflow: 1.1, balance: ZoneBalance.imbalanced),
    ];
  }

  void _updateZones() {
    _zones = _zones.map((z) {
      final newTemp = z.temperature + (_rng.nextDouble() - 0.5) * 0.3;
      final newHumidity = z.humidity + (_rng.nextDouble() - 0.5) * 0.5;
      final diff = (newTemp - _temp).abs();
      final balance = diff > 2.5 ? ZoneBalance.imbalanced 
                    : diff > 1.0 ? ZoneBalance.slightImbalance 
                    : ZoneBalance.balanced;
      return FarmZone(
        id: z.id, name: z.name, rack: z.rack, level: z.level,
        temperature: newTemp, humidity: newHumidity, airflow: z.airflow,
        balance: balance,
      );
    }).toList();
  }

  // Dismiss an alert manually
  void dismissAlert(String id) {
    _alerts.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // Simulate automation action
  void automateAction(String alertId) {
    dismissAlert(alertId);
    notifyListeners();
  }
}
