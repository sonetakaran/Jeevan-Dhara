import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // StreamBuilder listens to the water_reports table live
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('water_reports')
            .stream(primaryKey: ['id'])
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          // 1. Show a loading state while fetching map data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF006D77)),
            );
          }

          List<Marker> mapMarkers = [];
          // Default center (Guwahati) just in case the database is empty
          LatLng centerPoint = const LatLng(26.1445, 91.7362);

          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final docs = snapshot.data!;

            // Optional: Center the map on the most recent report submitted
            var latestData = docs.first;
            if (latestData['latitude'] != null &&
                latestData['longitude'] != null) {
              centerPoint = LatLng(
                (latestData['latitude'] as num).toDouble(),
                (latestData['longitude'] as num).toDouble(),
              );
            }

            // 2. Loop through all database reports and create map pins
            for (var data in docs) {
              if (data['latitude'] != null && data['longitude'] != null) {
                double lat = (data['latitude'] as num).toDouble();
                double lng = (data['longitude'] as num).toDouble();
                String risk = data['risk_analysis'] ?? "";
                String source = data['source'] ?? "Unknown";

                // Color code the map pins based on risk!
                Color pinColor =
                    risk.contains("Risk") || risk.contains("Cholera") || risk.contains("High")
                    ? Colors.redAccent
                    : Colors.greenAccent;

                mapMarkers.add(
                  Marker(
                    point: LatLng(lat, lng),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () {
                        // Show info when the officer taps a pin
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Source: $source | $risk"),
                            backgroundColor: pinColor,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      },
                      child: Icon(Icons.location_on, color: pinColor, size: 45),
                    ),
                  ),
                );
              }
            }
          }

          // 3. Render the Map with the live markers
          return FlutterMap(
            options: MapOptions(initialCenter: centerPoint, initialZoom: 13.0),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.swaminarayan.jeevan_dhara',
              ),
              MarkerLayer(markers: mapMarkers),
            ],
          );
        },
      ),
    );
  }
}