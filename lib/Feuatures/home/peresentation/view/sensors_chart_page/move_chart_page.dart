// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:model_viewer_plus/model_viewer_plus.dart';
//
// class SmartSleepMonitor extends StatefulWidget {
//   const SmartSleepMonitor({super.key});
//
//   @override
//   State<SmartSleepMonitor> createState() => _SmartSleepMonitorState();
// }
//
// class _SmartSleepMonitorState extends State<SmartSleepMonitor> {
//   final List<Map<String, String>> postures = [
//     {
//       // "label": "مستلقي على الظهر",
//       "cameraOrbit": "0deg 90deg 2.5m",
//     },
//     {
//       "label": "نايم على الجنب الأيسر",
//       "cameraOrbit": "90deg 90deg 2.5m",
//     },
//     {
//       "label": "نايم على الجنب الأيمن",
//       "cameraOrbit": "-90deg 90deg 2.5m",
//     },
//     {
//       "label": "نايم على البطن",
//       "cameraOrbit": "180deg 90deg 2.5m",
//     },
//   ];
//
//   int currentIndex = 0;
//   Timer? _animationTimer;
//   bool isSleeping = true; // الوضع دائمًا نائم
//
//   @override
//   void initState() {
//     super.initState();
//     _startPostureAnimation(); // لتغيير الوضعيات تلقائيًا
//   }
//
//   void _startPostureAnimation() {
//     _animationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
//       setState(() {
//         currentIndex = (currentIndex + 1) % postures.length;
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _animationTimer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final posture = postures[currentIndex];
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text("مراقبة النوم الذكية"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           const SizedBox(height: 20),
//           Text(
//             "الوضع الحالي: ${posture["label"]}",
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 8.0),
//               child: ModelViewer(
//                 src: 'https://modelviewer.dev/shared-assets/models/RobotExpressive.glb',
//                 alt: "نموذج ثلاثي الأبعاد لجسم الإنسان",
//                 cameraControls: true,
//                 autoRotate: true,
//                 disableZoom: false,
//                 cameraOrbit: posture["cameraOrbit"],
//                 backgroundColor: Colors.white,
//                 ar: false,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
