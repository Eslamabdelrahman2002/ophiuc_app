// home_body.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/SpO2ChartPage.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/heart_rate_chart_page.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/move_chart_page.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/pressure_chart_page.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/sleep_chart_page.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/sensors_chart_page/temperature_chart_page.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/widgets/app_bar_home_screen.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/widgets/container_component_home.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/widgets/health_row.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/widgets/sensors_container.dart';
import 'package:graduation_project/Feuatures/home/peresentation/view/widgets/sleep_container.dart';
import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';

import '../../../../Core/utils/api_service/socket_service.dart'; // Import PatientModel

// Define a simple model for sensor data
class SensorData {
  final double temperatureMpu;
  final double temperatureBody;
  final double bpm;
  final int ir;
  final double bpEst;
  final Map<String, dynamic> accelerometer;
  final List<double> gyroscope;

  SensorData({
    required this.temperatureMpu,
    required this.temperatureBody,
    required this.bpm,
    required this.ir,
    required this.bpEst,
    required this.accelerometer,
    required this.gyroscope,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperatureMpu: (json['temperature_mpu'] as num).toDouble(),
      temperatureBody: (json['temperature_body'] as num).toDouble(),
      bpm: (json['bpm'] as num).toDouble(),
      ir: (json['ir'] as int), // Keep as int if it's an integer value
      bpEst: (json['bp_est'] as num).toDouble(),
      accelerometer: json['accelerometer'] as Map<String, dynamic>,
      gyroscope: (json['gyroscope'] as List).map((e) => (e as num).toDouble()).toList(),
    );
  }
}

class HomeBody extends StatelessWidget {
  final PatientModel patient;
  final SocketService socketService; // Accept SocketService
  final List<Widget> pages; // Declare pages as a final field

  HomeBody({super.key, required this.patient, required this.socketService})
      : pages = _buildPages(socketService); // Initialize pages in the constructor

  // Build pages list here to ensure socketService is available
  static List<Widget> _buildPages(SocketService socketService) {
    return [
      MoveChartPage(socketService: socketService),
      const HeartRateChartPage(), // HeartRateChartPage already uses socketService internally
      const TemperatureChartPage(), // Will need to be updated to use socketService
      const PressureChartPage(), // Will need to be updated to use socketService
      const Spo2chartpage(), // Will need to be updated to use socketService
      MoveChartPage(socketService: socketService),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          AppBarHomeScreen(
            userName: patient.firstName,
            profileImageUrl: patient.img,
          ),
          const ContainerComponentHome(),
          const HealthRow(),
          GestureDetector(
            onTap: (){},
            child: const SleepContainer(),
          ),
          // Use ValueListenableBuilder to rebuild only when sensor data changes
          ValueListenableBuilder<Map<String, dynamic>?>(
            valueListenable: socketService.sensorDataNotifier,
            builder: (context, sensorDataJson, child) {
              SensorData? currentSensorData;
              if (sensorDataJson != null) {
                try {
                  currentSensorData = SensorData.fromJson(sensorDataJson);
                } catch (e) {
                  print('Error parsing sensor data: $e');
                }
              }

              // Default values or loading state if no data yet
              final double defaultBpm = currentSensorData?.bpm ?? 0.0;
              final double defaultTemp = currentSensorData?.temperatureBody ?? 0.0;
              final double defaultBpEst = currentSensorData?.bpEst ?? 0.0;
              // Assuming IR is a raw value, convert to a percentage for SpO2 if needed
              final double defaultSpO2 = currentSensorData?.ir != null && currentSensorData!.ir > 0
                  ? (currentSensorData.ir / 1000.0).clamp(0.0, 100.0) // Example conversion and clamp
                  : 0.0;

              return Column( // REMOVED 'const' and added a Key
                key: const ValueKey('sensor_data_column'), // Add a unique key here
                children: [
                  Padding(
                    padding: const EdgeInsets.all(26.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => navigation(1),
                            child: SensorsContainer(
                              title: 'Heart Rate',
                              time: 0, // Time will be dynamic from socket if available
                              result: defaultBpm, // Pass as double, not int
                              imageSensor: 'heartRategraph.png',
                              measuringTool: 'bpm',
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => navigation(2),
                            child: SensorsContainer(
                              title: 'Temperature',
                              time: 0,
                              result: defaultTemp, // Pass as double, not int
                              imageSensor: 'temperature.png',
                              measuringTool: '°C',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => navigation(3),
                            child: SensorsContainer(
                              title: 'SPO2',
                              time: 0,
                              result: defaultSpO2, // Pass as double, not int
                              imageSensor: 'SPO2.png',
                              measuringTool: '%',
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => navigation(4),
                            child: SensorsContainer(
                              title: 'Pressure',
                              time: 0,
                              result: defaultBpEst, // Pass as double, not int
                              imageSensor: 'Pressure.png',
                              measuringTool: '/80', // You might need to adjust this for systolic/diastolic
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 25,),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: ()=>navigation(5),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 25),
                            child: SensorsContainer(
                              title: "move",
                              time: 0,
                              imageSensor: "move.png",
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void navigation(int index) {
    Get.to(
          () => pages[index],
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}