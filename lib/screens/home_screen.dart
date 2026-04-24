import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'view_alerts_screen.dart';
import 'view_reports_screen.dart';
import 'learn_more_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              colors: [Color(0xFF004D55), Color(0xFF006D77), Color(0xFF83C5BE)],
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Good morning,\nOfficer",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),
                _dynamicScoreCard(), // New Dynamic Card
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _act(
                      context,
                      "View Alerts",
                      Icons.notifications_active,
                      Colors.redAccent,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => const ViewAlertsScreen(),
                        ),
                      ),
                    ),
                    _act(
                      context,
                      "View Reports",
                      Icons.article_rounded,
                      Colors.blueAccent,
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => const ViewReportsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                _act(
                  context,
                  "Learn More",
                  Icons.info_outline,
                  const Color(0xFFE29578),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (c) => const LearnMoreScreen()),
                  ),
                  full: true,
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // SUPABASE LOGIC: Calculates safety based on real data
  Widget _dynamicScoreCard() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('water_reports')
          .stream(primaryKey: ['id']),
      builder: (context, snapshot) {
        double score = 1.0; // Default 100%
        String displayPercent = "100%";

        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final docs = snapshot.data!;
          int total = docs.length;
          int safeCount = docs.where((doc) {
            String risk = doc['risk_analysis'] ?? "";
            return !risk.contains("Risk") && !risk.contains("High") && !risk.contains("Moderate");
          }).length;

          score = safeCount / total;
          displayPercent = "${(score * 100).toInt()}%";
        }

        return Center(
          child: GlassmorphicContainer(
            width: double.infinity,
            height: 280,
            borderRadius: 35,
            blur: 25,
            alignment: Alignment.center,
            border: 1.5,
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Region Safety Score",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 25),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        value: score,
                        strokeWidth: 14,
                        strokeCap: StrokeCap.round,
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                        backgroundColor: Colors.white10,
                      ),
                    ),
                    Text(
                      displayPercent,
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _act(
    BuildContext c,
    String t,
    IconData i,
    Color col,
    VoidCallback f, {
    bool full = false,
  }) => GestureDetector(
    onTap: f,
    child: GlassmorphicContainer(
      width: full ? double.infinity : MediaQuery.of(c).size.width * 0.43,
      height: 100,
      borderRadius: 25,
      blur: 20,
      alignment: Alignment.center,
      border: 1.5,
      linearGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
      ),
      borderGradient: LinearGradient(
        colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.1)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(i, color: col),
          const SizedBox(width: 10),
          Text(
            t,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}