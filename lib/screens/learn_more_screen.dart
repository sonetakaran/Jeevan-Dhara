import 'package:flutter/material.dart';

class LearnMoreScreen extends StatelessWidget {
  const LearnMoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Knowledge Hub"),
        backgroundColor: const Color(0xFF006D77),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _info(
            "pH Level",
            "Safe: 6.5 - 8.5",
            "Measures water acidity. High or low levels can cause pipe corrosion and health issues.",
            Icons.science_outlined,
          ),
          _info(
            "Turbidity",
            "Safe: < 5 NTU",
            "Measures cloudiness. High turbidity can hide pathogens and indicates potential pollution.",
            Icons.waves_rounded,
          ),
          _info(
            "TDS",
            "Safe: < 500 ppm",
            "Total Dissolved Solids. High levels lead to a salty taste and mineral buildup in pipes.",
            Icons.opacity_rounded,
          ),
          _info(
            "Temperature",
            "Oxygen Impact",
            "Warmer water holds less oxygen and may speed up bacterial and algae growth.",
            Icons.thermostat_rounded,
          ),
        ],
      ),
    );
  }

  Widget _info(String t, String r, String d, IconData i) => Card(
    margin: const EdgeInsets.only(bottom: 20),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: ListTile(
      contentPadding: const EdgeInsets.all(20),
      leading: Icon(i, color: const Color(0xFF006D77), size: 30),
      title: Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),
          Text(
            r,
            style: const TextStyle(
              color: Color(0xFFE29578),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(d, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    ),
  );
}
