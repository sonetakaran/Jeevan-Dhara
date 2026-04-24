import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewReportsScreen extends StatelessWidget {
  const ViewReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recent Health Reports"),
        backgroundColor: const Color(0xFF006D77),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Color(0xFF004D55), Color(0xFF006D77)],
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
                child: CircularProgressIndicator(color: Color(0xFF83C5BE)),
              );
            }
            
            final reportDocs = snapshot.data ?? [];
            
            if (reportDocs.isEmpty) {
              return const Center(
                child: Text(
                  "No reports found.",
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: reportDocs.length,
              itemBuilder: (c, i) {
                var data = reportDocs[i];

                // Data Extraction
                double ph = (data['ph'] ?? 0.0).toDouble();
                double tds = (data['tds'] ?? 0.0).toDouble();
                double turb = (data['turbidity'] ?? 0.0).toDouble();
                double temp = (data['temperature'] ?? 0.0).toDouble();
                double lat = (data['latitude'] ?? 0.0).toDouble();
                double lng = (data['longitude'] ?? 0.0).toDouble();
                String source = data['source'] ?? "Unknown Source";

                // Risk Parsing Logic
                String fullAnalysis =
                    data['risk_analysis'] ?? "Safe : Generally Safe";
                String riskLevel = "Safe";
                String diseaseInfo = "Generally Safe";

                if (fullAnalysis.contains(':')) {
                  var parts = fullAnalysis.split(':');
                  riskLevel = parts[0].trim();
                  diseaseInfo = parts[1].trim();
                } else {
                  riskLevel = fullAnalysis; // Fallback for old data
                }

                // Color Logic
                Color statusColor = riskLevel.contains("High")
                    ? Colors.redAccent
                    : riskLevel.contains("Moderate")
                    ? Colors.orangeAccent
                    : Colors.greenAccent;

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: GlassmorphicContainer(
                    width: double.infinity,
                    height: 190, // Slightly taller to fit all info
                    borderRadius: 25,
                    blur: 15,
                    alignment: Alignment.center,
                    border: 1,
                    linearGradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.05),
                      ],
                    ),
                    borderGradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.white.withOpacity(0.1),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: statusColor,
                            child: const Icon(
                              Icons.water_drop,
                              color: Colors.white,
                            ),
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
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  "Diseases: $diseaseInfo",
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