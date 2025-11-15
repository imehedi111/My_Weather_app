import 'hourly.dart';
import 'daily.dart';

class WeatherResponse {
  final String city;
  final double tempC;
  final double windKph;
  final int weatherCode;
  final List<Hourly> hourly;
  final List<Daily> daily;

  WeatherResponse({
    required this.city,
    required this.tempC,
    required this.windKph,
    required this.weatherCode,
    required this.hourly,
    required this.daily,
  });
}
