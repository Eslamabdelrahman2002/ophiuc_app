import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:graduation_project/Core/utils/service_locator.dart';
import '../../../../../Core/utils/api_service/socket_service.dart';
import '../../../../../Core/utils/service_locator/service_locator.dart';
import '../widgets/component_sensor_page.dart';
import '../widgets/back_container.dart'; // Import the BackContainer
import 'package:graduation_project/Feuatures/home/peresentation/view/home_body.dart'; // Import SensorData model

class TemperatureChartPage extends StatefulWidget {
  const TemperatureChartPage({super.key});

  @override
  State<TemperatureChartPage> createState() => _TemperatureChartPageState();
}

class _TemperatureChartPageState extends State<TemperatureChartPage> {
  late SocketService _socketService;
  List<FlSpot> _temperatureChartData = []; // Now mutable
  double _currentTemperature = 0.0;

  @override
  void initState() {
    super.initState();
    _socketService = getIt.get<SocketService>();
    _socketService.connect();

    _socketService.sensorDataNotifier.addListener(_updateTemperatureData);

    _temperatureChartData = [ // Initialize as mutable
      FlSpot(0.0, 36.5), FlSpot(1.0, 36.6), FlSpot(2.0, 36.7), FlSpot(3.0, 36.8),
      FlSpot(4.0, 37.0), FlSpot(5.0, 37.2), FlSpot(6.0, 37.5), FlSpot(7.0, 37.8),
      FlSpot(8.0, 38.0), FlSpot(9.0, 37.5),
    ];
    _currentTemperature = _temperatureChartData.last.y;
  }

  @override
  void dispose() {
    _socketService.sensorDataNotifier.removeListener(_updateTemperatureData);
    super.dispose();
  }

  void _updateTemperatureData() {
    final sensorDataJson = _socketService.sensorDataNotifier.value;
    if (sensorDataJson != null) {
      try {
        final sensorData = SensorData.fromJson(sensorDataJson);
        setState(() {
          _currentTemperature = sensorData.temperatureBody; // Using body temperature
          _temperatureChartData.add(FlSpot(_temperatureChartData.length.toDouble(), _currentTemperature));
          if (_temperatureChartData.length > 10) {
            _temperatureChartData = _temperatureChartData.sublist(_temperatureChartData.length - 10);
            for (int i = 0; i < _temperatureChartData.length; i++) {
              _temperatureChartData[i] = FlSpot(i.toDouble(), _temperatureChartData[i].y);
            }
          }
        });
      } catch (e) {
        print('Error parsing sensor data for TemperatureChartPage: $e');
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
                  print('Error parsing sensor data in TemperatureChartPage builder: $e');
                }
              }

              final num displayTemperature = currentSensorData?.temperatureBody ?? _currentTemperature;
              final List<FlSpot> displayChartData = _temperatureChartData;

              return ComponentSensorPage(
                title: "Temperature",
                titleChart: "Body Temperature",
                result: displayTemperature, // Pass as num, not String
                measuringTool: "°C",
                chartData: displayChartData,
                leftLabels: const [35.0, 36.0, 37.0, 38.0, 39.0, 40.0], // Adjusted for typical body temp
                bottomLabels: List.generate(displayChartData.length, (index) => index.toString()),
                image: "assets/images/temperature_sensor.png",
                minX: 0,
                maxX: displayChartData.length > 1 ? displayChartData.length.toDouble() - 1 : 1,
                minY: 35,
                maxY: 40,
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
