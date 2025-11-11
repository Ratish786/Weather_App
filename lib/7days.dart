import 'dart:convert';
import 'package:http/http.dart' as http;

/// Fetches 7-day weather data from Open-Meteo API
Future<List<dynamic>> fetchSevenDayWeatherData(double lat, double lon) async {
  final url = Uri.parse(
    'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&daily=temperature_2m_max,temperature_2m_min,weathercode&timezone=auto',
  );

  final response = await http.get(url);

  print('API Response Body:\n${response.body}'); // 🔍 Print full JSON response

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final daily = data['daily'];

    List<dynamic> forecast = [];

    for (int i = 0; i < daily['time'].length; i++) {
      forecast.add({
        'date': daily['time'][i],
        'day': {
          'maxtemp_c': daily['temperature_2m_max'][i].toInt(),
          'mintemp_c': daily['temperature_2m_min'][i].toInt(),
          'condition': {
            'text': getWeatherText(daily['weathercode'][i]),
            'code': daily['weathercode'][i],
          }
        }
      });
    }

    return forecast;
  } else {
    throw Exception('Failed to load 7-day forecast. Status: ${response.statusCode}');
  }
}

/// Converts weather code into readable description
String getWeatherText(int code) {
  if (code == 0) return "Clear";
  if (code == 1 || code == 2) return "Partly Cloudy";
  if (code == 3) return "Cloudy";
  if (code >= 45 && code <= 48) return "Fog";
  if (code >= 51 && code <= 57) return "Drizzle";
  if (code >= 61 && code <= 67) return "Rain";
  if (code >= 71 && code <= 77) return "Snow";
  if (code >= 80 && code <= 82) return "Rain Showers";
  if (code >= 95 && code <= 99) return "Thunderstorm";
  return "Unknown";
}
