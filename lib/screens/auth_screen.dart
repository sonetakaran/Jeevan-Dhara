import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});
  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool isLogin = true;
  bool showAadhaarStep = false;
  bool isLoading = false; // Prevents UI freezing during network calls
  XFile? _idPhoto;

  // Controllers to capture user input
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();

  // 1. NEW SUPABASE INSTANCE
  final _supabase = Supabase.instance.client;

  // Real Authentication Logic
  Future<void> _submitAuth() async {
    setState(() => isLoading = true);
    try {
      if (isLogin) {
        // Log in existing officer via Supabase
        await _supabase.auth.signInWithPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // Register new officer via Supabase
        await _supabase.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      }

      // If successful, move to the Aadhaar verification step
      if (!mounted) return;
      setState(() {
        showAadhaarStep = true;
        isLoading = false;
      });
      
    // 2. NEW SUPABASE EXCEPTION HANDLING
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("An unexpected error occurred: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF006D77),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF004D55), Color(0xFF006D77)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: GlassmorphicContainer(
              width: 350,
              height: showAadhaarStep ? 600 : 500,
              borderRadius: 30,
              blur: 20,
              alignment: Alignment.center,
              border: 2,
              linearGradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.1),
                  Colors.white.withOpacity(0.05),
                ],
              ),
              borderGradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.5),
                  Colors.white.withOpacity(0.2),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: !showAadhaarStep ? _buildAuthUI() : _buildAadhaarUI(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthUI() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.water_drop, size: 70, color: Colors.white),
        const SizedBox(height: 10),
        Text(
          isLogin ? "OFFICER LOGIN" : "REGISTER",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 30),
        _input("Email", Icons.email_outlined, _emailController),
        const SizedBox(height: 15),
        _input(
          "Password",
          Icons.lock_outline,
          _passwordController,
          obscure: true,
        ),
        const SizedBox(height: 30),

        isLoading
            ? const CircularProgressIndicator(color: Color(0xFF83C5BE))
            : ElevatedButton(
                onPressed: _submitAuth, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF83C5BE),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  "Next Step",
                  style: TextStyle(color: Colors.white),
                ),
              ),

        TextButton(
          onPressed: () => setState(() => isLogin = !isLogin),
          child: Text(
            isLogin ? "New here? Register" : "Have account? Login",
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  Widget _buildAadhaarUI() {
    return Column(
      children: [
        const Text(
          "Aadhaar Verification",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        _input(
          "12-Digit Aadhaar Number",
          Icons.fingerprint,
          _aadhaarController,
        ),
        const SizedBox(height: 20),
        InkWell(
          onTap: () async {
            final photo = await ImagePicker().pickImage(
              source: ImageSource.camera,
            );
            if (photo != null) setState(() => _idPhoto = photo);
          },
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(15),
            ),
            child: _idPhoto == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera_alt, color: Colors.white),
                      Text(
                        "Take Photo of Aadhaar",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(File(_idPhoto!.path), fit: BoxFit.cover),
                  ),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () {
            // 3. SECURE AADHAAR REGEX VALIDATION ADDED HERE
            RegExp regExp = RegExp(r"^[2-9]{1}[0-9]{3}\s*[0-9]{4}\s*[0-9]{4}$");
            if (regExp.hasMatch(_aadhaarController.text.trim())) {
              Navigator.pushReplacementNamed(context, '/home');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Please enter a valid 12-digit Aadhaar"),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
          ),
          child: const Text(
            "Verify & Start",
            style: TextStyle(
              color: Color(0xFF006D77),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _input(
    String h,
    IconData i,
    TextEditingController controller, {
    bool obscure = false,
  }) => TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: h == "Email"
        ? TextInputType.emailAddress
        : h == "Password" 
            ? TextInputType.visiblePassword 
            : TextInputType.number, // Only Aadhaar/Phone get the numpad now
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      prefixIcon: Icon(i, color: Colors.white70),
      hintText: h,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    ),
  );
}