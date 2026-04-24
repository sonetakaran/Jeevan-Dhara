import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewAlertsScreen extends StatelessWidget {
  const ViewAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Critical Alerts"),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Color(0xFF4D0000), Colors.black],
          ),
        ),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: Supabase.instance.client
              .from('water_reports')
              .stream(primaryKey: ['id'])
              .order('created_at', ascending: false),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              );
            }

            final alertDocs = (snapshot.data ?? []).where((data) {
              String risk = data['risk_analysis'] ?? "";
              return risk.contains("High") || risk.contains("Moderate");
            }).toList();

            if (alertDocs.isEmpty) {
              return const Center(
                child: Text(
                  "No critical alerts.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: alertDocs.length,
              itemBuilder: (c, i) {
                var data = alertDocs[i];

                double ph = (data['ph'] ?? 0.0).toDouble();
                double tds = (data['tds'] ?? 0.0).toDouble();
                double turb = (data['turbidity'] ?? 0.0).toDouble();
                double temp = (data['temperature'] ?? 0.0).toDouble();
                double lat = (data['latitude'] ?? 0.0).toDouble();
                double lng = (data['longitude'] ?? 0.0).toDouble();

                String fullAnalysis = data['risk_analysis'] ?? "";
                List<String> parts = fullAnalysis.split(':');
                String riskLevel = parts[0].trim();
                String diseases = parts.length > 1 ? parts[1].trim() : "None";
                String source = data['source'] ?? "Unknown Source";

                Color alertCol = riskLevel.contains("High")
                    ? Colors.redAccent
                    : Colors.orangeAccent;

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: GlassmorphicContainer(
                    width: double.infinity,
                    height: 190,
                    borderRadius: 20,
                    blur: 20,
                    alignment: Alignment.center,
                    border: 1,
                    linearGradient: LinearGradient(
                      colors: [
                        Colors.red.withOpacity(0.1),
                        Colors.black.withOpacity(0.2),
                      ],
                    ),
                    borderGradient: LinearGradient(
                      colors: [alertCol, Colors.transparent],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: alertCol,
                            size: 40,
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Loc: ${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  "Source: $source",
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "pH: $ph | TDS: $tds | Turb: $turb | Temp: $temp°C",
                                  style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11,
                                  ),
                                ),
                                const Divider(color: Colors.white10),
                                Text(
                                  riskLevel.toUpperCase(),
                                  style: TextStyle(
                                    color: alertCol,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  "Diseases: $diseases",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}