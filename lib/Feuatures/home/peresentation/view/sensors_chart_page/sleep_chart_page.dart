import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../../Core/utils/api_service/socket_service.dart';
import '../home_body.dart'; // Ensure SensorData is accessible from here
import '../widgets/component_sensor_page.dart';
import '../widgets/back_container.dart';

class MoveChartPage extends StatelessWidget {
  final SocketService socketService; // Accept SocketService

  const MoveChartPage({super.key, required this.socketService});

  // Helper to interpret accelerometer data for sleep posture
  String _getSleepPosture(Map<String, dynamic>? accelerometerData) {
    if (accelerometerData == null || accelerometerData.isEmpty) {
      return "No data";
    }

    final double x = (accelerometerData['x'] as num?)?.toDouble() ?? 0.0;
    final double y = (accelerometerData['y'] as num?)?.toDouble() ?? 0.0;
    final double z = (accelerometerData['z'] as num?)?.toDouble() ?? 0.0;

    // Calculate the magnitude of the acceleration vector. Using magnitude squared to avoid sqrt for comparison.
    final double magnitudeSq = (x * x + y * y + z * z);

    // Define thresholds for different movement states in terms of magnitude squared
    // These values are illustrative and would need calibration based on device and placement.
    const double stationaryThresholdSq = 0.25; // 0.5^2
    const double slightMovementThresholdSq = 4.0; // 2.0^2
    const double turningMovementThresholdSq = 16.0; // 4.0^2 (more active turning)

    if (magnitudeSq > turningMovementThresholdSq) {
      return "Active Turning"; // Indicate more vigorous movement during sleep
    } else if (magnitudeSq > slightMovementThresholdSq) {
      return "Fidgeting"; // Slight movements
    } else if (magnitudeSq > stationaryThresholdSq) {
      return "Adjusting Position"; // Minor adjustments
    }


    // If movement is very low, infer static posture
    // Assuming Z is roughly perpendicular to the bed surface when lying down.
    // X and Y define the plane of the bed.
    // Thresholds for axis dominance would depend on sensor orientation in the device.
    const double dominantAxisThreshold = 0.7; // A value close to 1 indicates one axis is dominant

    if (z.abs() > dominantAxisThreshold && z.abs() > x.abs() && z.abs() > y.abs()) {
      if (z > 0) return "On Back"; // Assuming +Z means lying on back
      if (z < 0) return "On Stomach"; // Assuming -Z means lying on stomach
    } else if (y.abs() > dominantAxisThreshold && y.abs() > x.abs() && y.abs() > z.abs()) {
      // If y is dominant, likely on side
      if (y > 0) return "On Right Side";
      if (y < 0) return "On Left Side";
    } else if (x.abs() > dominantAxisThreshold && x.abs() > y.abs() && x.abs() > z.abs()) {
      // This might indicate unusual positions or device orientation if X is primary.
      return "Unusual Posture";
    }

    return "Still (Stable)"; // Default if thresholds for specific postures aren't met but no significant motion
  }


  // Build chart data to show 'activity level' over a simulated time window.
  // In a real app, this would be a sliding window of historical data.
  List<FlSpot> _buildChartData(Map<String, dynamic>? sensorDataJson) {
    // This list will store a short history of activity levels for the chart
    // For a real-time chart, you'd use a state management solution (e.g., Provider, Bloc, GetX, or even StatefulWidget's state)
    // to maintain a list of historical `FlSpot`s and update it as new data arrives.
    // For this Stateless Widget demonstration, we'll create a new list each time,
    // which won't show true historical trends without external state.

    // Let's assume we want to visualize the activity over the last few seconds/minutes
    // and the chart shows a 'level' of motion.
    double currentActivityLevel = 0.0;
    if (sensorDataJson != null) {
      try {
        final SensorData sensorData = SensorData.fromJson(sensorDataJson);
        final double x = (sensorData.accelerometer['x'] as num).toDouble();
        final double y = (sensorData.accelerometer['y'] as num).toDouble();
        final double z = (sensorData.accelerometer['z'] as num).toDouble();
        currentActivityLevel = (x.abs() + y.abs() + z.abs()); // Sum of absolute values as activity indicator
        currentActivityLevel = currentActivityLevel.clamp(0.0, 15.0); // Clamp to a reasonable range
      } catch (e) {
        print('Error parsing sensor data for chart: $e');
      }
    }

    // Simulate 7 data points, with the latest reading being at the end (index 6)
    // This is a simplified simulation for a Stateless Widget.
    // In a real app, you'd push new data and remove old data from a stored list.
    List<FlSpot> simulatedSpots = [];
    // For a better visual, let's make the previous points slightly vary
    // based on the current activity, representing a trend.
    for (int i = 0; i < 7; i++) {
      // Create a slight progression leading up to the current activity level
      double value = currentActivityLevel * (i / 6.0) + (i % 2 == 0 ? 0.1 : -0.1);
      simulatedSpots.add(FlSpot(i.toDouble(), value.clamp(0.0, 10.0)));
    }
    // Ensure the last point is the current activity level more directly, or blend it.
    simulatedSpots[6] = FlSpot(6.0, currentActivityLevel.clamp(0.0, 10.0));


    return simulatedSpots;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder<Map<String, dynamic>?>(
              valueListenable: socketService.sensorDataNotifier,
              builder: (context, sensorDataJson, child) {
                SensorData? currentSensorData;
                if (sensorDataJson != null) {
                  try {
                    currentSensorData = SensorData.fromJson(sensorDataJson);
                  } catch (e) {
                    print('Error parsing sensor data in MoveChartPage: $e');
                  }
                }

                // Get the accelerometer data and convert it to a sleep posture description
                final String sleepPosture = _getSleepPosture(currentSensorData?.accelerometer);
                final List<FlSpot> chartData = _buildChartData(sensorDataJson); // Build dynamic chart data

                return ComponentSensorPage(
                  title: 'Sleep Posture', // Changed title
                  titleChart: 'Activity During Sleep ', // Chart title
                  result: sleepPosture, // Display the sleep posture
                  measuringTool: '', // No specific unit for posture
                  chartData: chartData,
                  // Adjusted leftLabels for activity level (0 to 10 as per clamp)
                  leftLabels: const [0.0, 2.0, 4.0, 6.0, 8.0, 10.0],
                  image: "assets/images/sleep_sensor.png", // Use an appropriate image for sleep
                  // Simplified bottomLabels for 7 points, could represent seconds or minutes
                  bottomLabels: const ["-6", "-5", "-4", "-3", "-2", "-1", "Now"],
                  minX: 0,
                  maxX: 6, // 7 data points from 0 to 6
                  minY: 0,
                  maxY: 10, // Max Y for activity level, consistent with clamp
                  curve: true,
                );
              },
            ),
          ),
          const Positioned(
            top: 40,
            right: 20,
            child: BackContainer(),
          ),
        ],
      ),
    );
  }
}