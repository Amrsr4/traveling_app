import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = "ac432da20b72d41971d3eb6fd4f95171"; 
  final String baseUrl = "https://api.openweathermap.org/data/2.5/weather";

  Future<Map<String, dynamic>?> fetchWeather(double lat, double lon) async {
    final url = Uri.parse(
        "$baseUrl?lat=$lat&lon=$lon&appid=$apiKey&units=metric");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("❌ Weather API error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("⚠️ Weather fetch error: $e");
      return null;
    }
  }
}
