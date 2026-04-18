import 'package:flutter/material.dart';
import 'package:safemate/widgets/home_widgets/emergency/AmbulanceEmergency.dart';
import 'package:safemate/widgets/home_widgets/emergency/ArmyEmergency.dart';
import 'package:safemate/widgets/home_widgets/emergency/FirebrigadeEmergency.dart';
import 'package:safemate/widgets/home_widgets/emergency/policeemergency.dart';

class Emergency extends StatelessWidget {
  const Emergency({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 180,
      child: ListView(
        physics: BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        children: [
          PoliceEmergency(),
          AmbulanceEmergency(),
          FirebrigadeEmergency(),
          ArmyEmergency(),
        ],
      ),
    );
  }
}
