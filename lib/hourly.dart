import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as dev;

Future<List<dynamic>> fetchHourlyWeatherData(
    double latitude, double longitude) async {
  var key = "c02b827418fc432681784520250404";

  var url =
      "http://api.weatherapi.com/v1/forecast.json?key=$key&q=$latitude,$longitude&hours=24";

  try {
    var response = await http.get(Uri.parse(url));

    // print("Response Status: ${response.statusCode}");
    // print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      // Debugging the structure of the response data
       dev.log('API Response: ${data.toString()}'); 

      List<dynamic> hourlyData = data['forecast']['forecastday'][0]['hour'];
      return hourlyData;
    } else {
      throw Exception('Failed to fetch hourly forecast data');
    }
  } catch (e) {
    print("Error fetching hourly data: $e");
    throw Exception('Error fetching hourly data: $e');
  }
}
