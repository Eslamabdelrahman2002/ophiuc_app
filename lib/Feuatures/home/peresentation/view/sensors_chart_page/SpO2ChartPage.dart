import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'package:graduation_project/Core/utils/service_locator.dart';
import '../../../../../Core/utils/api_service/socket_service.dart';
import '../../../../../Core/utils/service_locator/service_locator.dart';
import '../widgets/component_sensor_page.dart';
import '../widgets/back_container.dart'; // Import the BackContainer
import 'package:graduation_project/Feuatures/home/peresentation/view/home_body.dart'; // Import SensorData model

class Spo2chartpage extends StatefulWidget {
  const Spo2chartpage({super.key});

  @override
  State<Spo2chartpage> createState() => _Spo2chartpageState();
}

class _Spo2chartpageState extends State<Spo2chartpage> {
  late SocketService _socketService;
  List<FlSpot> _spo2ChartData = []; // Now mutable
  double _currentSpO2 = 0.0;

  @override
  void initState() {
    super.initState();
    _socketService = getIt.get<SocketService>();
    _socketService.connect();

    _socketService.sensorDataNotifier.addListener(_updateSpO2Data);

    _spo2ChartData = [ // Initialize as mutable
      FlSpot(0.0, 95), FlSpot(1.0, 96), FlSpot(2.0, 94), FlSpot(3.0, 97),
      FlSpot(4.0, 93), FlSpot(5.0, 98), FlSpot(6.0, 92), FlSpot(7.0, 96),
      FlSpot(8.0, 95), FlSpot(9.0, 97),
    ];
    _currentSpO2 = _spo2ChartData.last.y;
  }

  @override
  void dispose() {
    _socketService.sensorDataNotifier.removeListener(_updateSpO2Data);
    super.dispose();
  }

  void _updateSpO2Data() {
    final sensorDataJson = _socketService.sensorDataNotifier.value;
    if (sensorDataJson != null) {
      try {
        final sensorData = SensorData.fromJson(sensorDataJson);
        setState(() {
          // Assuming IR is a raw value, convert to a percentage for SpO2 if needed
          _currentSpO2 = (sensorData.ir / 1000.0).clamp(0.0, 100.0);
          _spo2ChartData.add(FlSpot(_spo2ChartData.length.toDouble(), _currentSpO2));
          if (_spo2ChartData.length > 10) {
            _spo2ChartData = _spo2ChartData.sublist(_spo2ChartData.length - 10);
            for (int i = 0; i < _spo2ChartData.length; i++) {
              _spo2ChartData[i] = FlSpot(i.toDouble(), _spo2ChartData[i].y);
            }
          }
        });
      } catch (e) {
        print('Error parsing sensor data for SpO2ChartPage: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: _socketService.sensorDataNotifier,
            builder: (context, sensorDataJson, child) {
              SensorData? currentSensorData;
              if (sensorDataJson != null) {
                try {
                  currentSensorData = SensorData.fromJson(sensorDataJson);
                } catch (e) {
                  print('Error parsing sensor data in SpO2ChartPage builder: $e');
                }
              }

              final num displaySpO2 = currentSensorData?.ir != null && currentSensorData!.ir > 0
                  ? (currentSensorData.ir / 1000.0).clamp(0.0, 100.0)
                  : _currentSpO2;
              final List<FlSpot> displayChartData = _spo2ChartData;

              return ComponentSensorPage(
                title: "Blood Oxygen Level", // Changed title to reflect SpO2
                titleChart: "SpO2 Level",    // Changed titleChart to reflect SpO2
                result: displaySpO2, // Pass as num, not String
                measuringTool: "%", // Changed measuringTool to % for SpO2
                chartData: displayChartData,
                leftLabels: const [85, 90, 95, 100], // Adjusted labels for SpO2
                bottomLabels: List.generate(displayChartData.length, (index) => index.toString()),
                image: "assets/images/bloodOxygen_sensor.png", // Ensure correct image
                minX: 0,
                maxX: displayChartData.length > 1 ? displayChartData.length.toDouble() - 1 : 1,
                minY: 85,
                maxY: 100,
                curve: true,
              );
            },
          ),
          Positioned(
            top: 40,
            right: 20,
            child: BackContainer(),
          ),
        ],
      ),
    );
  }
}
