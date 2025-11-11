import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:weather/services.dart' as weatherService;
import 'package:weather/weather_model.dart';
import 'package:weather/location1.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:weather/7days.dart' as weatherService
    show fetchSevenDayWeatherData;
import 'hourly.dart' as weatherService show fetchHourlyWeatherData;

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  List<dynamic> sevenDayForecast = [];
  List<dynamic> hourlyWeather = [];

  String cityName = "";
  int currTemp = 0;
  int maxTemp = 0;
  int minTemp = 0;
  int humidity = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initLocationAndWeather();
  }

  initLocationAndWeather() async {
    try {
      Position position = await determinePosition();
      await fetchWeatherByCoordinates(position.latitude, position.longitude);
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  Future<void> fetchWeatherByCoordinates(double lat, double lon) async {
    final data = await weatherService.getWeatherDataByLocation(lat, lon);
    if (data != null) {
      setState(() {
        cityName = data.name;
        currTemp = (data.main.temp - 273.15).toInt();
        maxTemp = (data.main.tempMax - 273.15).toInt();
        minTemp = (data.main.tempMin - 273.15).toInt();
        humidity = data.main.humidity;
        isLoading = false;
      });
      fetchHourlyWeatherDataByLatLon(lat, lon);
      fetchSevenDayWeatherDataByLatLon(lat, lon);
    } else {
      print("Failed to fetch weather data");
    }
  }

  Future<void> fetchHourlyWeatherDataByLatLon(double lat, double lon) async {
    try {
      var data = await weatherService.fetchHourlyWeatherData(lat, lon);
      setState(() {
        hourlyWeather = data;
      });
    } catch (e) {
      print("Error fetching hourly data: $e");
    }
  }

  Future<void> fetchSevenDayWeatherDataByLatLon(double lat, double lon) async {
    try {
      var data = await weatherService.fetchSevenDayWeatherData(lat, lon);
      setState(() {
        sevenDayForecast = data;
      });
    } catch (e) {
      print("Error fetching 7-day forecast: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return WillPopScope(
      onWillPop: () async {
        exit(0);
      },
      child: RefreshIndicator(
        onRefresh: () => initLocationAndWeather(),
        child: Scaffold(
          body: Stack(
            children: [
              Container(
                height: size.height,
                width: size.width,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/rt.jpg"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: size.height,
                width: size.width,
                color: Colors.black.withOpacity(0.3),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.01,
                          horizontal: size.width * 0.05,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.home, size: 50, color: Colors.blue),
                            Text(
                              "Weather App",
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                var result =
                                    await Navigator.pushNamed(context, '/next');
                                if (result != null &&
                                    result is Map<String, double>) {
                                  fetchWeatherByCoordinates(
                                      result['lat']!, result['lon']!);
                                }
                              },
                              child: Icon(Icons.add,
                                  size: 30, color: Colors.lightBlue),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30),

                      Center(
                        child: Text(
                          cityName,
                          style: GoogleFonts.questrial(
                            color: Colors.white,
                            fontSize: size.height * 0.03,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 30),

                      // Current Temperature with Humidity
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: size.height * 0.03,
                            horizontal: size.width * 0.1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.6),
                                blurRadius: 10,
                                spreadRadius: 2,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Current Temperature",
                                style: GoogleFonts.questrial(
                                  color: Colors.white,
                                  fontSize: size.height * 0.035,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 20),
                              Text(
                                "$currTemp ℃",
                                style: GoogleFonts.questrial(
                                  color: Colors.white,
                                  fontSize: size.height * 0.1,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Humidity: $humidity%",
                                style: GoogleFonts.questrial(
                                  color: Colors.lightBlue[100],
                                  fontSize: size.height * 0.025,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 30),

                      // Forecast for Today
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: size.width * 0.05),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.black,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.4),
                                spreadRadius: 10,
                                blurRadius: 8,
                                offset: Offset(4, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(size.height * 0.02),
                                child: Text(
                                  "Forecast For Today",
                                  style: GoogleFonts.questrial(
                                    color: Colors.white,
                                    fontSize: size.height * 0.025,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: size.height * 0.18,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: hourlyWeather.length,
                                  itemBuilder: (context, index) {
                                    var hourData = hourlyWeather[index];
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: size.width * 0.02),
                                      child: Container(
                                        width: size.width * 0.2,
                                        padding: EdgeInsets.symmetric(
                                            vertical: size.height * 0.015),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                          color: const Color.fromARGB(
                                              255, 74, 118, 155),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              DateFormat('hh:mm a').format(
                                                  DateTime.parse(
                                                      hourData['time'])),
                                              style: GoogleFonts.questrial(
                                                color: Colors.white,
                                                fontSize: size.height * 0.02,
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            FaIcon(FontAwesomeIcons.cloud,
                                                color: Colors.white,
                                                size: size.height * 0.025),
                                            SizedBox(height: 8),
                                            Text(
                                              '${(hourData['temp_c']).toInt()}°C',
                                              style: GoogleFonts.questrial(
                                                color: Colors.white,
                                                fontSize: size.height * 0.02,
                                              ),
                                            ),
                                            SizedBox(height: 5),
                                            Text(
                                              'Rain: ${hourData['chance_of_rain']}%',
                                              style: GoogleFonts.questrial(
                                                color: Colors.lightBlue[100],
                                                fontSize: size.height * 0.018,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 7-Day Forecast
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: size.width * 0.05,
                          vertical: size.height * 0.04,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.black,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.4),
                                spreadRadius: 10,
                                blurRadius: 8,
                                offset: Offset(4, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                    top: size.height * 0.02,
                                    left: size.width * 0.03),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '7-Day Forecast',
                                      style: GoogleFonts.questrial(
                                        color: Colors.white,
                                        fontSize: size.height * 0.025,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Text(
                                        DateFormat('EEE, d MMM - hh:mm a')
                                            .format(DateTime.now()),
                                        style: GoogleFonts.questrial(
                                          color: Colors.blue,
                                          fontSize: size.height * 0.02,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(color: Colors.white),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: ScrollPhysics(),
                                itemCount: sevenDayForecast.length,
                                itemBuilder: (context, index) {
                                  var dayData = sevenDayForecast[index];
                                  DateTime date =
                                      DateTime.parse(dayData['date']);
                                  String dayName =
                                      DateFormat('EEEE').format(date);
                                  String condition =
                                      dayData['day']['condition']['text'];
                                  int maxTemp =
                                      (dayData['day']['maxtemp_c']).toInt();

                                  IconData icon;
                                  Color iconColor;

                                  if (condition.toLowerCase().contains('sun')) {
                                    icon = FontAwesomeIcons.solidSun;
                                    iconColor = Colors.amber;
                                  } else if (condition
                                      .toLowerCase()
                                      .contains('rain')) {
                                    icon = FontAwesomeIcons.cloudRain;
                                    iconColor = Colors.lightBlue;
                                  } else if (condition
                                      .toLowerCase()
                                      .contains('snow')) {
                                    icon = FontAwesomeIcons.snowflake;
                                    iconColor = Colors.white;
                                  } else if (condition
                                      .toLowerCase()
                                      .contains('cloud')) {
                                    icon = FontAwesomeIcons.cloud;
                                    iconColor = Colors.grey;
                                  } else {
                                    icon = FontAwesomeIcons.cloudSun;
                                    iconColor = Colors.orangeAccent;
                                  }

                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 16),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          dayName,
                                          style: GoogleFonts.questrial(
                                            color: Colors.white,
                                            fontSize: 18,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            FaIcon(icon,
                                                color: iconColor, size: 20),
                                            SizedBox(width: 8),
                                            Text(
                                              condition,
                                              style: GoogleFonts.questrial(
                                                color: Colors.white70,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          "$maxTemp°C",
                                          style: GoogleFonts.questrial(
                                            color: Colors.white,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
