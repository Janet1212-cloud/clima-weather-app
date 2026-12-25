import 'package:flutter/material.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final TextEditingController cityController =
  TextEditingController();

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  void searchLocation() {
    final cityName = cityController.text.trim();

    if (cityName.isNotEmpty) {
      Navigator.pop(context, cityName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101D3A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF101D3A),
        elevation: 0,
        title: const Text('SEARCH LOCATION'),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 35),

            const Icon(
              Icons.location_on,
              size: 75,
              color: Colors.lightBlueAccent,
            ),

            const SizedBox(height: 25),

            const Text(
              'Where do you want to check the weather?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: cityController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter city name',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF263859),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => searchLocation(),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: searchLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlueAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('SEARCH'),
            ),
          ],
        ),
      ),
    );
  }
}