import 'package:flutter/material.dart';
import 'package:location/location.dart';
import 'package:myweatherapp/api/api_service.dart';
import 'models/daily.dart';
import 'models/hourly.dart';


class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final _searchCountry = TextEditingController(text: "Gazipur");
  bool _loading = false;
  String? _error;
  String? _resolvedCityName;

  Location location = Location();

  //Current value.....//
  double? _tempC;
  double? _windKph;
  int? _wthCode;
  String? _wthText;

  //getting high and low value for daily data....//
  double? _highVal;
  double? _lowVal;

  List<Hourly> _hourlyData = [];
  List<Daily> _dailyData = [];

  //-----------------this Api is for weather data fetch---------------//

  Future<void> _fetchWeatherData(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await ApiServices.fetchWeather(city);

      // Calculate global min/max
      double gMin = double.infinity;
      double gMax = -double.infinity;
      for (var d in res.daily) {
        if (d.tempMin < gMin) gMin = d.tempMin;
        if (d.tempMax > gMax) gMax = d.tempMax;
      }

      setState(() {
        _resolvedCityName = res.city;
        _tempC = res.tempC;
        _windKph = res.windKph;
        _wthCode = res.weatherCode;
        _wthText = _codeToText(res.weatherCode);
        _hourlyData = res.hourly;
        _dailyData = res.daily;
        _highVal = gMax;
        _lowVal = gMin;
      });

    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }


  //-----------------this method will get the gps info from device---------------//
  Future<void> _fetchWeatherFromDeviceLocation() async {
    try {
      Location location = Location();

      // here Checking GPS service
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          _fetchWeatherData("Gazipur");
          return;
        }
      }

      // here Checking geo permission
      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          _fetchWeatherData("Gazipur");
          return;
        }
      }

      // here catching device coordinates
      final locationData = await location.getLocation();
      final lat = locationData.latitude;
      final lon = locationData.longitude;

      if (lat != null && lon != null) {

        final geo = await ApiServices.geolocation("$lat,$lon");

        if (geo.city != null && geo.city!.isNotEmpty) {
          _fetchWeatherData(geo.city!);
          return;
        }
      }

      _fetchWeatherData("Gazipur");

    } catch (e) {
      _fetchWeatherData("Gazipur");
    }
  }

  //text as per weather code we have.....//

  String _codeToText(int? c) {
    if (c == null) return "--";
    if (c == 0) return "A weather symbol could not be determined";
    if (c == 1) return "Clear sky";
    if (c == 2) return "Light clouds";
    if (c == 3) return "Partly cloudy";
    if (c == 4) return "Cloudy";
    if (c == 5) return "Rain";
    if (c == 6) return "Rain and snow / sleet";
    if (c == 7) return "Snow";
    if (c == 8) return "Rain shower";
    if (c == 9) return "Snow shower";
    if (c == 10) return "Sleet shower";
    if (c == 11) return "Light Fog";
    if (c == 12) return "Dense Fog";
    if (c == 13) return "Freezing rain";
    if (c == 14) return "Thunderstorms";
    if (c == 15) return "Drizzle";
    if (c == 16) return "Sandstorm";
    return "will be something";
  }

  //weather code status icons based on code we got...//
  IconData _codeToIcons(int? c) {
    if (c == 0) return Icons.cloud;
    if (c == 1) return Icons.sunny;
    if (c == 2) return Icons.wb_cloudy_outlined;
    if (c == 3) return Icons.cloud;
    if (c == 4) return Icons.wb_cloudy;
    if (c == 5) return Icons.water_drop;
    if (c == 6) return Icons.cloudy_snowing;
    if (c == 7) return Icons.snowing;
    if (c == 8) return Icons.cloudy_snowing;
    if (c == 9) return Icons.sunny_snowing;
    if (c == 10) return Icons.shower_sharp;
    if (c == 11) return Icons.foggy;
    if (c == 12) return Icons.foggy;
    if (c == 13) return Icons.severe_cold;
    if (c == 14) return Icons.thunderstorm;
    if (c == 15) return Icons.thunderstorm_outlined;
    if (c == 16) return Icons.storm;
    return Icons.cloudy_snowing;
  }

  @override
  void initState() {
    // TODO: implement initState
    _fetchWeatherFromDeviceLocation();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _fetchWeatherData(_searchCountry.text),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue, Colors.blueAccent, Colors.white70],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: ListView(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: TextStyle(color: Colors.white),
                        controller: _searchCountry,
                        onSubmitted: (v) => _fetchWeatherData(v),
                        decoration: InputDecoration(
                          labelText: 'Enter city (e.g..Gazipur)',
                          labelStyle: TextStyle(color: Colors.white),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 17,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      onPressed: _loading
                          ? null
                          : () => _fetchWeatherData(_searchCountry.text),
                      child: Text('Go'),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                if (_loading)
                  const LinearProgressIndicator(
                    backgroundColor: Colors.white,
                    color: Colors.pink,
                  ),
                if (_error != null)
                  Text(_error!, style: TextStyle(color: Colors.red)),
                SizedBox(height: 10),
                Column(
                  children: [
                    Text(
                      'MY LOCATION',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _resolvedCityName ?? 'Bangladesh',
                      style: TextStyle(
                        fontSize: 28,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    //weather text and status showing here...//
                    SizedBox(height: 8,),
                    if (_wthText != null) ...[
                      Text(
                        _wthText!,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                    // High and Low values showing....//
                    if (_highVal != null && _lowVal != null) ...[
                      SizedBox(height: 6),
                      Text(
                        "H: ${_highVal!.toStringAsFixed(0)}°   L: ${_lowVal!.toStringAsFixed(0)}°",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 12),
                if (_tempC != null) ...[
                  Center(
                    child: Text(
                      '${_tempC!.toStringAsFixed(0)}°C',
                      style: TextStyle(
                        fontSize: 96,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                if(_windKph != null)
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text("Sunny conditions likely through today. wind up to ${_windKph} km/h"),
                    ),
                  ),
                
                SizedBox(height: 12,),
                if(_hourlyData.isNotEmpty)
                //here start hourly datat....//
                  Card(
                    child: SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _hourlyData.length,
                          itemBuilder: (_, __) => const SizedBox(width: 12,), 
                          separatorBuilder: (_, i){
                            final h = _hourlyData[i];
                            final label = i == 0? 'Now': h.t.hour.toString();
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(label),
                                Icon(_codeToIcons(h.code)),
                                Text("${h.temp.toStringAsFixed(0)}°C")
                              ],
                            );
                          },
                      ),
                    ),
                  ),
                SizedBox(height: 12,),
                //here start 10 days daily data...//
                //here start 10 days daily data...//
                if (_dailyData.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "10-Day Forecast",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 12),

                          // 10 days list
                          ..._dailyData.map((d) {
                            final dayName = [
                              "Sun","Mon","Tue","Wed","Thu","Fri","Sat"
                            ][d.date.weekday % 7];

                            final totalRange = _highVal! - _lowVal!;

                            // Normalize positions
                            final minPercent = (d.tempMin - _lowVal!) / totalRange;
                            final maxPercent = (d.tempMax - _lowVal!) / totalRange;

                            // UI pixel width
                            const barTotalWidth = 180.0;

                            final startX = minPercent * barTotalWidth;
                            final barWidth = (maxPercent - minPercent) * barTotalWidth;

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 40,
                                    child: Text(dayName, style: TextStyle(fontSize: 16)),
                                  ),

                                  SizedBox(width: 10),
                                  Icon(
                                    Icons.wb_sunny_outlined,
                                    color: Colors.black,
                                    size: 24,
                                  ),
                                  SizedBox(width: 10),

                                  // Temperature bar
                                  Stack(
                                    children: [
                                      Container(
                                        height: 6,
                                        width: barTotalWidth,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.withOpacity(0.5),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                      ),
                                      Positioned(
                                        left: startX,
                                        child: Container(
                                          height: 6,
                                          width: barWidth,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.black54,
                                                Colors.black,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  Spacer(),

                                  Text(
                                    "${d.tempMax.toStringAsFixed(0)}°",
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    "${d.tempMin.toStringAsFixed(0)}°",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
