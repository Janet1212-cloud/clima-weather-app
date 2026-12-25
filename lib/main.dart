import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'services/location.dart';
import 'screens/location_screen.dart';

void main() {
  runApp(const ClimaApp());
}

class ClimaApp extends StatelessWidget {
  const ClimaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Clima Weather',
      theme: ThemeData.dark(),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final Location location = Location();

  String city = 'Abuja';
  double temperature = 0;
  int humidity = 0;
  double windSpeed = 0;
  String weatherDescription = 'Loading...';
  String weatherIcon = '🌤️';
  bool isLoading = false;
  String errorMessage = '';
  List<Map<String, dynamic>> forecast = [];

  @override
  void initState() {
    super.initState();
    getWeatherFromLocation();
  }

  // Convert weather codes into descriptions and icons.
  Map<String, String> getWeatherInfo(int code) {
    if (code == 0) {
      return {'description': 'Clear Sky', 'icon': '☀️'};
    } else if (code <= 3) {
      return {'description': 'Partly Cloudy', 'icon': '⛅'};
    } else if (code == 45 || code == 48) {
      return {'description': 'Foggy', 'icon': '🌫️'};
    } else if (code >= 51 && code <= 67) {
      return {'description': 'Rainy', 'icon': '🌧️'};
    } else if (code >= 71 && code <= 77) {
      return {'description': 'Snowy', 'icon': '❄️'};
    } else if (code >= 80 && code <= 82) {
      return {'description': 'Rain Showers', 'icon': '🌦️'};
    } else if (code >= 85 && code <= 86) {
      return {'description': 'Snow Showers', 'icon': '🌨️'};
    } else if (code >= 95) {
      return {'description': 'Thunderstorm', 'icon': '⛈️'};
    }

    return {'description': 'Cloudy', 'icon': '☁️'};
  }

  // Find the geographical coordinates of a city.
  Future<void> getWeather(String cityName) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final geoUrl = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {
          'name': cityName,
          'count': '1',
          'language': 'en',
          'format': 'json',
        },
      );

      final geoResponse = await http.get(geoUrl);

      if (geoResponse.statusCode != 200) {
        throw Exception('Could not find the city.');
      }

      final geoData = jsonDecode(geoResponse.body);
      final locations = geoData['results'];

      if (locations == null || locations.isEmpty) {
        throw Exception('City not found. Try another city.');
      }

      final selectedLocation = locations[0];

      final latitude =
      (selectedLocation['latitude'] as num).toDouble();
      final longitude =
      (selectedLocation['longitude'] as num).toDouble();

      final weatherUrl = Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'current':

        'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
          'daily':
          'weather_code,temperature_2m_max,temperature_2m_min',
          'forecast_days': '5',
          'timezone': 'auto',
        },
      );

      final weatherResponse = await http.get(weatherUrl);

      if (weatherResponse.statusCode != 200) {
        throw Exception('Unable to retrieve weather data.');
      }

      final weatherData = jsonDecode(weatherResponse.body);
      final current = weatherData['current'];
      final daily = weatherData['daily'];
      final forecastData = List.generate(
        5,
            (index) => {
          'date': daily['time'][index],
          'weather_code': daily['weather_code'][index],
          'max_temp': daily['temperature_2m_max'][index],
          'min_temp': daily['temperature_2m_min'][index],
        },
      );

      final info = getWeatherInfo(
        current['weather_code'] as int,
      );

      if (!mounted) return;

      setState(() {
        city = selectedLocation['name'];
        forecast = forecastData;
        temperature =
            (current['temperature_2m'] as num).toDouble();
        humidity =
            (current['relative_humidity_2m'] as num).toInt();
        windSpeed =
            (current['wind_speed_10m'] as num).toDouble();
        weatherDescription = info['description']!;
        weatherIcon = info['icon']!;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // Get the current weather using the phone's GPS coordinates.
  Future<void> getWeatherFromLocation() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      await location.getCurrentLocation();

      final latitude = location.latitude!;
      final longitude = location.longitude!;

      final weatherUrl = Uri.https(
        'api.open-meteo.com',
        '/v1/forecast',
        {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
          'daily':
          'weather_code,temperature_2m_max,temperature_2m_min',
          'forecast_days': '5',
          'timezone': 'auto',
                  },
      );

      final response = await http.get(weatherUrl);

      if (response.statusCode != 200) {
        throw Exception('Unable to retrieve local weather.');
      }

      final data = jsonDecode(response.body);
      final current = data['current'];
      final daily = data['daily'];

      final forecastData = List.generate(
        5,
            (index) => {
          'date': daily['time'][index],
          'weather_code': daily['weather_code'][index],
          'max_temp': daily['temperature_2m_max'][index],
          'min_temp': daily['temperature_2m_min'][index],
        },
      );

      final info = getWeatherInfo(
        current['weather_code'] as int,
      );

      if (!mounted) return;

      setState(() {
        temperature =
            (current['temperature_2m'] as num).toDouble();
        humidity =
            (current['relative_humidity_2m'] as num).toInt();
        windSpeed =
            (current['wind_speed_10m'] as num).toDouble();
        weatherDescription = info['description']!;
        weatherIcon = info['icon']!;
        city = 'Your Location';
        forecast = forecastData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            e.toString().replaceFirst('Exception: ', '');
      });
    }
  }
  Future<void> searchCity() async {
    final selectedCity = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => const LocationScreen(),
      ),
    );

    if (selectedCity != null && selectedCity.isNotEmpty) {
      getWeather(selectedCity);
    }
  }

  Widget weatherDetail(
      String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xFF263859),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 30,
              color: Colors.lightBlueAccent,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget forecastSection() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF263859),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '5-DAY FORECAST',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 15),

          ...forecast.map((day) {
            final date = DateTime.parse(day['date']);
            final info = getWeatherInfo(
              (day['weather_code'] as num).toInt(),
            );

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      [
                        'Monday',
                        'Tuesday',
                        'Wednesday',
                        'Thursday',
                        'Friday',
                        'Saturday',
                        'Sunday',
                      ][date.weekday - 1],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      info['icon']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 25),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${(day['min_temp'] as num).toStringAsFixed(0)}°',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${(day['max_temp'] as num).toStringAsFixed(0)}°',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101D3A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF101D3A),
        elevation: 0,
        title: const Text(
          'CLIMATE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: searchCity,
            icon: const Icon(Icons.location_city),
          ),
          IconButton(
            onPressed: getWeatherFromLocation,
            icon: const Icon(Icons.my_location),
            tooltip: 'Use my location',
          ),
          IconButton(
            onPressed: () {
              if (city == 'Your Location') {
                getWeatherFromLocation();
              } else {
                getWeather(city);
              }
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(),
          )
              : errorMessage.isNotEmpty
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off,
                    size: 70,
                    color: Colors.white70,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: getWeatherFromLocation,
                    child: const Text('TRY AGAIN'),
                  ),
                ],
              ),
            ),
          )
              : SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),

                Text(
                  city,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  weatherIcon,
                  style: const TextStyle(fontSize: 100),
                ),

                const SizedBox(height: 10),

                Text(
                  '${temperature.toStringAsFixed(1)}°C',
                  style: const TextStyle(
                    fontSize: 65,
                    fontWeight: FontWeight.w300,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  weatherDescription,
                  style: const TextStyle(
                    fontSize: 22,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'WEATHER DETAILS',
                  style: TextStyle(
                    fontSize: 16,
                    letterSpacing: 2,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    weatherDetail(
                      'Humidity',
                      '$humidity%',
                      Icons.water_drop,
                    ),
                    weatherDetail(
                      'Wind Speed',
                      '${windSpeed.toStringAsFixed(1)} km/h',
                      Icons.air,
                    ),
                  ],
                ),
                forecastSection(),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: searchCity,
                      icon: const Icon(
                        Icons.location_city,
                      ),
                      label: const Text(
                        'SEARCH ANOTHER CITY',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        Colors.lightBlueAccent,
                        foregroundColor: Colors.black,
                      ),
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