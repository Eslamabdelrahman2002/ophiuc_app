import 'package:flutter/material.dart';
import 'container_bed_time.dart';
import 'container_heart_bpm.dart';
import 'container_pressure.dart';
import 'container_spo2.dart';
import 'container_temperature.dart';

class ListInformationSensors extends StatefulWidget {
   const ListInformationSensors({super.key});

  @override
  State<ListInformationSensors> createState() => _ListInformationSensorsState();
}

class _ListInformationSensorsState extends State<ListInformationSensors> {
List<Widget>getContainers=[
  // ContainerBedTime(),
 ContainerPressure(),
  ContainerSpo2(),
  ContainerTemperature(),
  ContainerHeartBpm()
];

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView.separated(
          itemBuilder: (context,index){
            return getContainers[index];
          },
          separatorBuilder: (context,index)=>const SizedBox(height: 20,),
          itemCount: getContainers.length),
    );

  }
}
