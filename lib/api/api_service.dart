import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/daily.dart';
import '../models/hourly.dart';
import '../models/weather_response.dart';

class ApiServices {
  //-----------------this Api is for geolocation---------------//

  static Future<({String? city, double? lat, double? lon})> geolocation(
    String city,
  ) async {
    try {
      final url = Uri.parse(
        "https://geocoding-api.open-meteo.com/v1/search?name=$city&count=1&format=json",
      );

      final res = await http.get(url);

      if (res.statusCode != 200)
        throw Exception("Geocoding failed ${res.statusCode}");
      final decoData = jsonDecode(res.body) as Map<String, dynamic>;

      final result = (decoData['results'] as List?) ?? [];
      if (result.isEmpty) throw Exception('City Not Found');

      final m = result.first as Map<String, dynamic>;
      final lat = (m['latitude'] as num).toDouble();
      final lon = (m['longitude'] as num).toDouble();
      final name = "${m['name']}, ${m['country']}";

      return (city: name, lat: lat, lon: lon);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  //-----------------this Api is for weather data fetch---------------//

  static Future<WeatherResponse> fetchWeather(String city) async {
    final geo = await ApiServices.geolocation(city);

    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?'
          'latitude=${geo.lat}&longitude=${geo.lon}'
          '&daily=temperature_2m_max,temperature_2m_min'
          '&hourly=temperature_2m,weather_code,wind_speed_10m'
          '&current=temperature_2m,weather_code,wind_speed_10m'
          '&timezone=auto',
    );

    final res = await http.get(url);

    if (res.statusCode != 200) {
      throw Exception("Weather API failed ${res.statusCode}");
    }

    final data = jsonDecode(res.body);

    // CURRENT
    final current = data['current'];
    final tempC = (current['temperature_2m'] as num).toDouble();
    final wind = (current['wind_speed_10m'] as num).toDouble();
    final code = (current['weather_code'] as num).toInt();

    // HOURLY
    final hTimes  = List<String>.from(data['hourly']['time']);
    final hTemps  = List<num>.from(data['hourly']['temperature_2m']);
    final hCodes  = List<num>.from(data['hourly']['weather_code']);

    final hourly = <Hourly>[];
    for (int i = 0; i < hTimes.length; i++) {
      hourly.add(
        Hourly(
          DateTime.parse(hTimes[i]),
          hTemps[i].toDouble(),
          hCodes[i].toInt(),
        ),
      );
    }

    // DAILY
    final dTimes = List<String>.from(data['daily']['time']);
    final dMax   = List<num>.from(data['daily']['temperature_2m_max']);
    final dMin   = List<num>.from(data['daily']['temperature_2m_min']);

    final daily = <Daily>[];
    for (int i = 0; i < dTimes.length; i++) {
      daily.add(
        Daily(
          DateTime.parse(dTimes[i]),
          dMin[i].toDouble(),
          dMax[i].toDouble(),
        ),
      );
    }

    return WeatherResponse(
      city: geo.city ?? city,
      tempC: tempC,
      windKph: wind,
      weatherCode: code,
      hourly: hourly,
      daily: daily,
    );
  }



}
