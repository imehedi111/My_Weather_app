import 'package:flutter/material.dart';
import 'package:myweatherapp/weather_home.dart';

class MyWeatherApp extends StatelessWidget {
  const MyWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Weather App',
      debugShowCheckedModeBanner: false,
      home: WeatherHome(),
    );
  }
}
