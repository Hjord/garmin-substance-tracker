import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wear/wear.dart';
import 'package:intl/intl.dart';
import 'package:flutter_substance_tracker/config/app_config.dart';
import 'package:flutter_substance_tracker/main_common.dart';
import 'package:flutter_substance_tracker/providers/substance_provider.dart';
import 'package:flutter_substance_tracker/services/substance_math.dart';
import 'package:flutter_substance_tracker/models/substance_entry.dart';
import 'package:flutter_substance_tracker/models/substance_settings.dart';
import 'package:flutter_substance_tracker/ui/add_entry_screen.dart';
import 'package:flutter_substance_tracker/ui/settings_screen.dart';
import 'package:flutter_substance_tracker/ui/history_screen.dart';

class MainTrackerScreen extends ConsumerStatefulWidget {
  const MainTrackerScreen({super.key});

  @override
  ConsumerState<MainTrackerScreen> createState() => _MainTrackerScreenState();
}

class _MainTrackerScreenState extends ConsumerState<MainTrackerScreen> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final settings = ref.watch(settingsProvider);
    final entries = ref.watch(entriesProvider).value ?? [];
    final tracker = ref.watch(substanceTrackerProvider);

    final currentLevel = tracker.getCurrentLevel();

    return WatchShape(
      builder: (context, shape, child) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${config.substanceName} ${formatLevel(currentLevel, settings, config)}',
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  ProjectionWidget(entries: entries, settings: settings, config: config),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: SubstanceGraph(entries: entries, settings: settings, config: config),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Colors.orange),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AddEntryScreen()),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.history, color: Colors.blue),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const HistoryScreen()),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.settings, color: Colors.grey),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String formatLevel(double level, SubstanceSettings settings, AppConfig config) {
    if (config.supportsConcentration && settings.showConcentration) {
      double conc = SubstanceMath.getConcentration(
        totalAmount: level,
        weight: config.defaultWeight,
        supportsConcentration: true,
        volumeOfDistribution: config.volumeOfDistribution,
      );
      return '${conc.toStringAsFixed(1)} ${config.concentrationUnitLabel}';
    }
    return '${level.toStringAsFixed(0)} ${config.unitLabel}';
  }
}

class ProjectionWidget extends StatelessWidget {
  final List<SubstanceEntry> entries;
  final SubstanceSettings settings;
  final AppConfig config;

  const ProjectionWidget({
    super.key,
    required this.entries,
    required this.settings,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    DateTime? projectionTime;

    final currentLevel = SubstanceMath.getLevelAtTime(
      targetTime: now,
      entries: entries,
      halfLife: settings.halfLife,
      eliminationRate: settings.eliminationRate,
      type: config.substanceType,
    );

    if (currentLevel > settings.sleepThreshold) {
      int low = 0;
      int high = 24 * 3600;
      while (high - low > 60) {
        int mid = (low + high) ~/ 2;
        final futureLevel = SubstanceMath.getLevelAtTime(
          targetTime: now.add(Duration(seconds: mid)),
          entries: entries,
          halfLife: settings.halfLife,
          eliminationRate: settings.eliminationRate,
          type: config.substanceType,
        );
        if (futureLevel > settings.sleepThreshold) {
          low = mid;
        } else {
          high = mid;
        }
      }
      projectionTime = now.add(Duration(seconds: high));
    }

    final text = projectionTime == null
        ? 'Below threshold'
        : 'Safe at ${DateFormat('HH:mm').format(projectionTime)}';

    return Text(
      text,
      style: const TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}

class SubstanceGraph extends StatelessWidget {
  final List<SubstanceEntry> entries;
  final SubstanceSettings settings;
  final AppConfig config;

  const SubstanceGraph({
    super.key,
    required this.entries,
    required this.settings,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GraphPainter(
        entries: entries,
        settings: settings,
        config: config,
      ),
    );
  }
}

class GraphPainter extends CustomPainter {
  final List<SubstanceEntry> entries;
  final SubstanceSettings settings;
  final AppConfig config;

  GraphPainter({
    required this.entries,
    required this.settings,
    required this.config,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startTime = startOfDay.millisecondsSinceEpoch / 1000;
    final endTime = startTime + 24 * 3600;

    final currentLevel = SubstanceMath.getLevelAtTime(
      targetTime: now,
      entries: entries,
      halfLife: settings.halfLife,
      eliminationRate: settings.eliminationRate,
      type: config.substanceType,
    );

    final maxY = max(settings.maxThreshold, max(currentLevel * 1.2, 1.0));

    // Draw sleep threshold
    final sleepY = size.height - (settings.sleepThreshold / maxY * size.height);
    final sleepPaint = Paint()..color = Colors.green.withOpacity(0.5)..strokeWidth = 1;
    canvas.drawLine(Offset(0, sleepY), Offset(size.width, sleepY), sleepPaint);

    // Draw max threshold
    final maxYPos = size.height - (settings.maxThreshold / maxY * size.height);
    final maxPaint = Paint()..color = Colors.red.withOpacity(0.5)..strokeWidth = 1;
    canvas.drawLine(Offset(0, maxYPos), Offset(size.width, maxYPos), maxPaint);

    // Draw curve
    final path = Path();
    const numPoints = 50;
    final step = (endTime - startTime) / numPoints;

    for (int i = 0; i <= numPoints; i++) {
      final t = startTime + i * step;
      final level = SubstanceMath.getLevelAtTime(
        targetTime: DateTime.fromMillisecondsSinceEpoch((t * 1000).toInt()),
        entries: entries,
        halfLife: settings.halfLife,
        eliminationRate: settings.eliminationRate,
        type: config.substanceType,
      );
      final x = (t - startTime) / (endTime - startTime) * size.width;
      final y = size.height - (level / maxY * size.height);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final curvePaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, curvePaint);

    // Draw current time line
    final nowX = (now.millisecondsSinceEpoch / 1000 - startTime) / (endTime - startTime) * size.width;
    if (nowX >= 0 && nowX <= size.width) {
      final nowPaint = Paint()..color = Colors.blue..strokeWidth = 2;
      canvas.drawLine(Offset(nowX, 0), Offset(nowX, size.height), nowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) => true;
}
