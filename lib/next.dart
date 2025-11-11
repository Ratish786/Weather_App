import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

class Next extends StatefulWidget {
  const Next({super.key});

  @override
  State<Next> createState() => _NextState();
}

class _NextState extends State<Next> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _iconAnimationController;

  @override
  void initState() {
    super.initState();
    _iconAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
      lowerBound: 0.8,
      upperBound: 1.2,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _iconAnimationController.dispose();
    super.dispose();
  }

  void searchWeather() async {
    String location = _searchController.text.trim();
    if (location.isNotEmpty) {
      try {
        _iconAnimationController.forward().then((_) => _iconAnimationController.reverse());

        List<Location> locations = await locationFromAddress(location);
        if (locations.isNotEmpty) {
          double lat = locations.first.latitude;
          double lon = locations.first.longitude;
          Navigator.pop(context, {'lat': lat, 'lon': lon});
        } else {
          _showSnackBar("Could not find location.");
        }
      } catch (e) {
        _showSnackBar("Error getting coordinates: $e");
      }
    } else {
      _showSnackBar("Please enter a location");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/rt.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Gradient overlay for readability
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.7), Colors.black.withOpacity(0.3)],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),

          // Main content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Search City',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          offset: Offset(2, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 25),

                  // Search box
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => searchWeather(),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        hintText: 'Enter city name',
                        border: InputBorder.none,
                        suffixIcon: ScaleTransition(
                          scale: Tween(begin: 1.0, end: 1.3)
                              .animate(CurvedAnimation(parent: _iconAnimationController, curve: Curves.easeOut)),
                          child: IconButton(
                            icon: Icon(Icons.search, color: Colors.blueAccent),
                            onPressed: searchWeather,
                          ),
                        ),
                      ),
                      style: TextStyle(fontSize: 18, color: Colors.black87),
                    ),
                  ),

                  SizedBox(height: 40),

                  // Info text
                  Text(
                    'Type a city name and tap the search icon to see the weather forecast.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
