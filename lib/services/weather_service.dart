import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "ff82534dba7461f9005c82e33c93e7ad";

  Future<Map<String, dynamic>> getLatLon(String city) async {
    final url =
        "https://api.openweathermap.org/geo/1.0/direct?q=$city&limit=1&appid=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.isEmpty) throw Exception("City not found");
      return {"lat": data[0]['lat'], "lon": data[0]['lon']};
    } else {
      throw Exception("Location error");
    }
  }

  Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather"
        "?lat=$lat&lon=$lon&units=metric&appid=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Weather error");
    }
  }

  Future<Map<String, dynamic>> getForecast(double lat, double lon) async {
    final url =
        "https://api.openweathermap.org/data/2.5/forecast"
        "?lat=$lat&lon=$lon&units=metric&appid=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Forecast error");
    }
  }

  // 🌫 AQI
  Future<Map<String, dynamic>> getAQI(double lat, double lon) async {
    final url =
        "https://api.openweathermap.org/data/2.5/air_pollution"
        "?lat=$lat&lon=$lon&appid=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("AQI error");
    }
  }
}
