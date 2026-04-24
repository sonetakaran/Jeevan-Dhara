import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String region;
  const ProfileScreen({super.key, required this.region});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _edit = false;
  late TextEditingController _name, _id, _region;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: "Officer Karan");
    _id = TextEditingController(text: "SIH-2025-GUW-01");
    _region = TextEditingController(text: widget.region);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                colors: [
                  Color(0xFF004D55),
                  Color(0xFF006D77),
                  Color(0xFF83C5BE),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Profile",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _edit = !_edit),
                        icon: Icon(
                          _edit ? Icons.check_circle : Icons.edit_note,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 60),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: GlassmorphicContainer(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 40,
                    blur: 20,
                    alignment: Alignment.topCenter,
                    border: 2,
                    linearGradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.white.withOpacity(0.1),
                      ],
                    ),
                    borderGradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.white.withOpacity(0.1),
                      ],
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(30),
                      children: [
                        _pField("Full Name", _name),
                        _pField("Officer ID", _id),
                        _pField("Assigned Region", _region),
                        const SizedBox(height: 40),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (c) => const AuthWrapper(),
                                ),
                                (r) => false,
                              ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white12,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("Logout"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pField(String l, TextEditingController c) => Padding(
    padding: const EdgeInsets.only(bottom: 25),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        TextField(
          controller: c,
          enabled: _edit,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.transparent,
            border: InputBorder.none,
          ),
        ),
      ],
    ),
  );
}
