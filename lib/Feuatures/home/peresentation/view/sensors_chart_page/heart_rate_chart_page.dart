import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:graduation_project/Core/utils/service_locator.dart'; // Import GetIt
import '../../../../../Core/utils/api_service/socket_service.dart';
import '../../../../../Core/utils/service_locator/service_locator.dart';
import '../widgets/component_sensor_page.dart';
import '../widgets/back_container.dart'; // Import the BackContainer
import 'package:graduation_project/Feuatures/home/peresentation/view/home_body.dart'; // Import SensorData model

class HeartRateChartPage extends StatefulWidget {
  const HeartRateChartPage({super.key});

  @override
  State<HeartRateChartPage> createState() => _HeartRateChartPageState();
}

class _HeartRateChartPageState extends State<HeartRateChartPage> {
  late SocketService _socketService;
  List<FlSpot> _heartRateChartData = []; // To store dynamic chart data (now mutable)
  double _currentBpm = 0.0; // To store current BPM

  @override
  void initState() {
    super.initState();
    _socketService = getIt.get<SocketService>(); // Get SocketService instance
    _socketService.connect(); // Ensure socket is connected

    // Listen for sensor data updates
    _socketService.sensorDataNotifier.addListener(_updateHeartRateData);

    // Initialize with some default data (now a mutable list)
    _heartRateChartData = [
      FlSpot(0.0, 75), FlSpot(1.0, 78), FlSpot(2.0, 72), FlSpot(3.0, 95),
      FlSpot(4.0, 65), FlSpot(5.0, 75), FlSpot(6.0, 77), FlSpot(7.0, 72),
      FlSpot(8.0, 98), FlSpot(9.0, 64),
    ];
    _currentBpm = _heartRateChartData.last.y; // Set initial BPM
  }

  @override
  void dispose() {
    _socketService.sensorDataNotifier.removeListener(_updateHeartRateData);
    // _socketService.disconnect(); // Disconnect here if this page is the only one using the socket
    // _socketService.dispose(); // Dispose here if this page is the only one using the socket
    super.dispose();
  }

  void _updateHeartRateData() {
    final sensorDataJson = _socketService.sensorDataNotifier.value;
    if (sensorDataJson != null) {
      try {
        final sensorData = SensorData.fromJson(sensorDataJson);
        setState(() {
          _currentBpm = sensorData.bpm;
          // Add new BPM to chart data, keeping a fixed number of points
          _heartRateChartData.add(FlSpot(_heartRateChartData.length.toDouble(), _currentBpm));
          if (_heartRateChartData.length > 10) { // Keep last 10 points
            _heartRateChartData = _heartRateChartData.sublist(_heartRateChartData.length - 10);
            // Adjust x-values to start from 0 if you want the chart to scroll
            for (int i = 0; i < _heartRateChartData.length; i++) {
              _heartRateChartData[i] = FlSpot(i.toDouble(), _heartRateChartData[i].y);
            }
          }
        });
      } catch (e) {
        print('Error parsing sensor data for HeartRateChartPage: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack( // Use Stack to position the BackContainer
        children: [
          // Use ValueListenableBuilder to update ComponentSensorPage when data changes
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: _socketService.sensorDataNotifier,
            builder: (context, sensorDataJson, child) {
              SensorData? currentSensorData;
              if (sensorDataJson != null) {
                try {
                  currentSensorData = SensorData.fromJson(sensorDataJson);
                } catch (e) {
                  print('Error parsing sensor data in HeartRateChartPage builder: $e');
                }
              }

              // Use currentSensorData or default values
              final num displayBpm = currentSensorData?.bpm ?? _currentBpm; // Pass as num
              final List<FlSpot> displayChartData = _heartRateChartData; // Use the dynamically updated list

              return ComponentSensorPage(
                title: "Heart Rate",
                titleChart: "Heart’s bpm",
                result: displayBpm, // Pass as num, not String
                measuringTool: "BPM",
                chartData: displayChartData,
                leftLabels: const [40, 50, 60, 75, 90, 100],
                bottomLabels: List.generate(displayChartData.length, (index) => index.toString()), // Dynamic bottom labels
                image: "assets/images/heart_sensor.png",
                minX: 0,
                maxX: displayChartData.length > 1 ? displayChartData.length.toDouble() - 1 : 1, // Adjust maxX dynamically
                minY: 40,
                maxY: 110,
                curve: false,
              );
            },
          ),
          Positioned(
            top: 45, // Adjust top padding as needed
            right: 20, // Adjust right padding as needed
            child: BackContainer(), // Your BackContainer widget
          ),
        ],
      ),
    );
  }
}
