import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:graduation_project/Core/utils/service_locator.dart';
import '../../../../../Core/utils/api_service/socket_service.dart';
import '../../../../../Core/utils/service_locator/service_locator.dart';
import '../widgets/component_sensor_page.dart';
import '../widgets/back_container.dart'; // Import the BackContainer
import 'package:graduation_project/Feuatures/home/peresentation/view/home_body.dart'; // Import SensorData model

class PressureChartPage extends StatefulWidget {
  const PressureChartPage({super.key});

  @override
  State<PressureChartPage> createState() => _PressureChartPageState();
}

class _PressureChartPageState extends State<PressureChartPage> {
  late SocketService _socketService;
  List<FlSpot> _pressureChartData = []; // Now mutable
  double _currentBpEst = 0.0; // Assuming bp_est is the primary pressure value

  @override
  void initState() {
    super.initState();
    _socketService = getIt.get<SocketService>();
    _socketService.connect();

    _socketService.sensorDataNotifier.addListener(_updatePressureData);

    // Initialize with some default data (now a mutable list)
    _pressureChartData = [
      FlSpot(0.0, 95), FlSpot(1.0, 96), FlSpot(2.0, 94), FlSpot(3.0, 97),
      FlSpot(4.0, 93), FlSpot(5.0, 98), FlSpot(6.0, 92), FlSpot(7.0, 96),
      FlSpot(8.0, 95), FlSpot(9.0, 97),
    ];
    _currentBpEst = _pressureChartData.last.y;
  }

  @override
  void dispose() {
    _socketService.sensorDataNotifier.removeListener(_updatePressureData);
    super.dispose();
  }

  void _updatePressureData() {
    final sensorDataJson = _socketService.sensorDataNotifier.value;
    if (sensorDataJson != null) {
      try {
        final sensorData = SensorData.fromJson(sensorDataJson);
        setState(() {
          _currentBpEst = sensorData.bpEst;
          _pressureChartData.add(FlSpot(_pressureChartData.length.toDouble(), _currentBpEst));
          if (_pressureChartData.length > 10) {
            _pressureChartData = _pressureChartData.sublist(_pressureChartData.length - 10);
            for (int i = 0; i < _pressureChartData.length; i++) {
              _pressureChartData[i] = FlSpot(i.toDouble(), _pressureChartData[i].y);
            }
          }
        });
      } catch (e) {
        print('Error parsing sensor data for PressureChartPage: $e');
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
                  print('Error parsing sensor data in PressureChartPage builder: $e');
                }
              }

              final num displayBpEst = currentSensorData?.bpEst ?? _currentBpEst;
              final List<FlSpot> displayChartData = _pressureChartData;

              return ComponentSensorPage(
                title: "Blood Pressure",
                titleChart: "Systolic Pressure",
                result: displayBpEst, // Pass as num, not String
                measuringTool: "mmHg", // This is the unit, not the value itself
                chartData: displayChartData,
                leftLabels: const [80, 90, 100, 110, 120], // Adjusted based on typical BP
                bottomLabels: List.generate(displayChartData.length, (index) => index.toString()),
                image: "assets/images/blood_sensor.png",
                minX: 0,
                maxX: displayChartData.length > 1 ? displayChartData.length.toDouble() - 1 : 1,
                minY: 70, // Adjusted min Y
                maxY: 130, // Adjusted max Y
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
