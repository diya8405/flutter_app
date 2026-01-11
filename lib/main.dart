import 'package:flutter/material.dart';
import 'services/weather_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController cityController = TextEditingController();
  final WeatherService weatherService = WeatherService();

  Map<String, dynamic>? weatherData;
  Map<String, dynamic>? forecastData;
  Map<String, dynamic>? aqiData;
  bool isLoading = false;

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  void fetchWeather() async {
    if (cityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter city name")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final city = cityController.text.trim();

      final location = await weatherService.getLatLon(city);
      final weather =
      await weatherService.getWeather(location['lat'], location['lon']);
      final forecast =
      await weatherService.getForecast(location['lat'], location['lon']);
      final aqi =
      await weatherService.getAQI(location['lat'], location['lon']);

      setState(() {
        weatherData = weather;
        forecastData = forecast;
        aqiData = aqi;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => isLoading = false);
    }
  }

  String aqiText(int aqi) {
    return ["", "Good", "Fair", "Moderate", "Poor", "Very Poor"][aqi];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Weather App"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff2193b0), Color(0xff6dd5ed)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: cityController,
                    decoration: InputDecoration(
                      hintText: "Enter city name",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      prefixIcon: const Icon(Icons.location_city),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: fetchWeather,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text("Get Weather"),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (isLoading)
                    const CircularProgressIndicator(color: Colors.white),

                  if (!isLoading && weatherData != null) ...[
                    weatherCard(),
                    const SizedBox(height: 16),
                    extraInfoCard(),
                    const SizedBox(height: 20),

                    const Text(
                      "1 Day Forecast",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    hourlyForecast(),
                    const SizedBox(height: 20),

                    const Text(
                      "7 Day Forecast",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    dailyForecast(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget weatherCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            weatherData!['name'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Icon(Icons.cloud, color: Colors.white, size: 80),
          Text(
            "${weatherData!['main']['temp']}°C",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            weatherData!['weather'][0]['description']
                .toString()
                .toUpperCase(),
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// ✅ NULL-SAFE Humidity + Wind + AQI
  Widget extraInfoCard() {
    String aqiValue = "--";

    if (aqiData != null &&
        aqiData!['list'] != null &&
        aqiData!['list'].isNotEmpty) {
      final int aqi = aqiData!['list'][0]['main']['aqi'];
      aqiValue = aqiText(aqi);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          infoTile(
              "Humidity", "${weatherData!['main']['humidity']}%"),
          infoTile(
              "Wind", "${weatherData!['wind']['speed']} m/s"),
          infoTile("AQI", aqiValue),
        ],
      ),
    );
  }

  Widget infoTile(String title, String value) {
    return Column(
      children: [
        Text(title,
            style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget hourlyForecast() {
    if (forecastData == null || forecastData!['list'] == null) {
      return const SizedBox();
    }

    final hourly = forecastData!['list'].take(8).toList();

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hourly.length,
        itemBuilder: (context, index) {
          final hour = hourly[index];
          final time = DateTime.parse(hour['dt_txt']);

          return Container(
            width: 80,
            margin: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("${time.hour}:00",
                    style: const TextStyle(color: Colors.white)),
                const Icon(Icons.cloud, color: Colors.white),
                Text("${hour['main']['temp']}°",
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget dailyForecast() {
    if (forecastData == null || forecastData!['list'] == null) {
      return const SizedBox();
    }

    final Map<String, dynamic> dailyMap = {};

    for (var item in forecastData!['list']) {
      final date = item['dt_txt'].split(" ")[0];
      dailyMap[date] ??= item;
    }

    return Column(
      children: dailyMap.values.take(7).map<Widget>((day) {
        final date = DateTime.parse(day['dt_txt']);

        return Card(
          color: Colors.white24,
          child: ListTile(
            leading:
            const Icon(Icons.calendar_today, color: Colors.white),
            title: Text(
              "${date.day}/${date.month}",
              style: const TextStyle(color: Colors.white),
            ),
            trailing: Text(
              "${day['main']['temp']}°C",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }).toList(),
    );
  }
}
