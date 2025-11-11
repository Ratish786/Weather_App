import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:weather/weather_model.dart';

var key = "c7ec28d94091a71fff7fa874950d3c9f";


Future<ApiModel?> getWeatherDataByLocation(double lat, double lon) async{
  
    final response = await http.get(
      Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$key",
      ),
    );

  /*  print("Response Status: ${response.statusCode}");
    print("Response Body: ${response.body}");
    */

   if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return ApiModel.fromJson(data); 
  } else {
    print("Failed to fetch weather data");
    return null;
  }
}
