import 'package:flutter/services.dart';

class NativeService {
  static const _channel = MethodChannel('com.garmin.substancetracker/updates');

  static Future<void> updateNativeData({
    required String label,
    required String substanceName,
    required String decayMode,
    required double halfLife,
    required double eliminationRate,
    required String logsJson,
  }) async {
    try {
      await _channel.invokeMethod('updateData', {
        'label': label,
        'substanceName': substanceName,
        'decayMode': decayMode,
        'halfLife': halfLife,
        'eliminationRate': eliminationRate,
        'logsJson': logsJson,
      });
    } on PlatformException catch (e) {
      print("Failed to update native data: '${e.message}'.");
    }
  }
}
