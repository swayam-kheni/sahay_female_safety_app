import 'dart:math';

import 'package:flutter/material.dart';
import 'package:safemate/widgets/home_widgets/CustomCarouel.dart';
import 'package:safemate/widgets/home_widgets/SafeHome.dart';
import 'package:safemate/widgets/home_widgets/custom_appBar.dart';
import 'package:safemate/widgets/home_widgets/emergency.dart';
import 'package:safemate/widgets/home_widgets/live_safe.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // const HomeScreen({super.key});
  int qIndex = 0;

  getRandomQuote() {
    Random random = Random();
    setState(() {
      qIndex = random.nextInt(6);
    });
  }

  @override
  void initState() {
    getRandomQuote();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              CustomAppBar(
                quoteIndex: qIndex,
              onTap: () {
                getRandomQuote();
              }),
              Expanded(child: ListView(
                children: [
                  CustomCarousel(),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text("Emergency",
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.bold,
                    ),),
                  ),
                  Emergency(),

                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text("Explore LiveSafe",
                      style: TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),),
                  ),
                  LiveSafe(),
                  SafeHome(),
                ]
              ))
            ],
          ),
        ),
      ),
    );
  }
}
