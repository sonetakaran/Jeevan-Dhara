import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:async';

class ReportDataScreen extends StatefulWidget {
  const ReportDataScreen({super.key});
  @override
  State<ReportDataScreen> createState() => _ReportDataScreenState();
}

class _ReportDataScreenState extends State<ReportDataScreen> {
  int _inputMethod = 0;
  Position? _currentPosition;
  XFile? _ledPhoto;
  bool _isLocating = false;
  bool _isSubmitting = false;
  String _selectedSource = 'Tap';

  final _ph = TextEditingController();
  final _tds = TextEditingController();
  final _turb = TextEditingController();
  final _temp = TextEditingController();
  final _otherSource = TextEditingController();

  StreamSubscription? _bleSubscription;

  double _parse(String val) => (double.tryParse(val) ?? 0.0).toDouble();

  @override
  void dispose() {
    _bleSubscription?.cancel();
    _ph.dispose();
    _tds.dispose();
    _turb.dispose();
    _temp.dispose();
    _otherSource.dispose();
    super.dispose();
  }

  // --- BLUETOOTH CONNECTION LOGIC ---
  Future<void> _connectToNode() async {
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));

    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        if (r.device.advName == "Jeevan_Dhara_Node") {
          FlutterBluePlus.stopScan();
          await r.device.connect();

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Connected to Jeevan Dhara Node!"),
                backgroundColor: Colors.green),
          );

          List<BluetoothService> services = await r.device.discoverServices();
          for (BluetoothService service in services) {
            if (service.uuid.toString() == "4fafc201-1fb5-459e-8fcc-c5c9c331914b") {
              for (BluetoothCharacteristic characteristic in service.characteristics) {
                if (characteristic.uuid.toString() == "beb5483e-36e1-4688-b7f5-ea07361b26a8") {
                  await characteristic.setNotifyValue(true);
                  _bleSubscription = characteristic.lastValueStream.listen((value) {
                    if (value.isNotEmpty) {
                      String incomingString = String.fromCharCodes(value);
                      List<String> values = incomingString.split(',');
                      
                      if (values.length >= 4) {
                        setState(() {
                          _ph.text = values[0];
                          _tds.text = values[1];
                          _turb.text = values[2];
                          _temp.text = values[3];
                          _inputMethod = 0; 
                        });
                        
                        _bleSubscription?.cancel();
                        r.device.disconnect();
                      }
                    }
                  });
                }
              }
            }
          }
        }
      }
    });
  }

  // --- LOCATION LOGIC ---
  Future<void> _accessLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission p = await Geolocator.requestPermission();
      if (p == LocationPermission.always || p == LocationPermission.whileInUse) {
        Position pos = await Geolocator.getCurrentPosition();
        setState(() => _currentPosition = pos);
      }
    } finally {
      setState(() => _isLocating = false);
    }
  }

  // --- SUBMISSION LOGIC ---
  Future<void> _submitFinalReport() async {
    setState(() => _isSubmitting = true);

    double phVal = _parse(_ph.text);
    double tdsVal = _parse(_tds.text);
    double turbVal = _parse(_turb.text);
    double tempVal = _parse(_temp.text);
    String sourceName = _selectedSource == 'Other' ? _otherSource.text : _selectedSource;

    String finalAnalysis = "Safe : Generally Safe";
    String? base64Image;

    if (_ledPhoto != null) {
      final bytes = await File(_ledPhoto!.path).readAsBytes();
      base64Image = base64Encode(bytes);
    }

    try {
      // MAKE SURE TO CHANGE THIS IP TO YOUR HOTSPOT IP
      final response = await http.post(
        Uri.parse("http://10.50.191.18:5000/predict_risk"), 
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          'ph': phVal,
          'tds': tdsVal,
          'turbidity': turbVal,
          'temperature': tempVal,
          'image': base64Image,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        finalAnalysis = responseData['risk_analysis'];

        phVal = (responseData['ph'] ?? phVal).toDouble();
        tdsVal = (responseData['tds'] ?? tdsVal).toDouble();
        turbVal = (responseData['turbidity'] ?? turbVal).toDouble();
        tempVal = (responseData['temperature'] ?? tempVal).toDouble();

        String warning = responseData['warning'] ?? "";

        if (!mounted) return;
        if (warning.contains("MISMATCH")) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Hardware Override: LCD Data Applied!"),
              backgroundColor: Colors.orange,
            ),
          );
        } else if (warning.contains("Could not read")) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("LCD Scan Failed: Using manual inputs."),
              backgroundColor: Colors.redAccent,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Analysis Complete!"),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      await Supabase.instance.client.from('water_reports').insert({
        'source': sourceName,
        'ph': phVal,
        'tds': tdsVal,
        'turbidity': turbVal,
        'temperature': tempVal,
        'risk_analysis': finalAnalysis,
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Connection Failed: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // --- UI BUILDER ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF004D55),
      appBar: AppBar(
        title: const Text("Health Analysis"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _glassCard(
              child: DropdownButtonFormField<String>(
                value: _selectedSource,
                dropdownColor: const Color(0xFF006D77),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Water Source",
                  labelStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                items: ['Tap', 'Pond', 'Lake', 'Well', 'River', 'Other']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedSource = v!),
              ),
            ),
            if (_selectedSource == 'Other') ...[
              const SizedBox(height: 15),
              _glassCard(
                child: TextField(
                  controller: _otherSource,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: "Enter custom source",
                    hintStyle: TextStyle(color: Colors.white38),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _buildToggle(),
            const SizedBox(height: 30),
            _inputMethod == 0 ? _manualUI() : _bluetoothUI(),
            const SizedBox(height: 40),
            _buildActionSteps(),
          ],
        ),
      ),
    );
  }

  Widget _manualUI() => Column(
        children: [
          _longInput(_ph, "pH Value", Icons.science),
          const SizedBox(height: 15),
          _longInput(_tds, "TDS (ppm)", Icons.opacity),
          const SizedBox(height: 15),
          _longInput(_turb, "Turbidity (NTU)", Icons.waves),
          const SizedBox(height: 15),
          _longInput(_temp, "Temperature (°C)", Icons.thermostat),
          const SizedBox(height: 25),
          _photoArea(),
        ],
      );

  Widget _longInput(TextEditingController c, String l, IconData i) => _glassCard(
        padding: 0,
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            prefixIcon: Icon(i, color: const Color(0xFF83C5BE)),
            labelText: l,
            labelStyle: const TextStyle(color: Colors.white60),
            border: InputBorder.none,
          ),
        ),
      );

  Widget _buildActionSteps() => Column(
        children: [
          if (_currentPosition == null)
            ElevatedButton.icon(
              onPressed: _isLocating ? null : _accessLocation,
              icon: _isLocating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.gps_fixed),
              label: const Text("STEP 1: VERIFY COORDINATES"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE29578),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            )
          else ...[
            _locCard("Lat: ${_currentPosition!.latitude.toStringAsFixed(4)}, Long: ${_currentPosition!.longitude.toStringAsFixed(4)}"),
            const SizedBox(height: 20),
            _isSubmitting
                ? const CircularProgressIndicator(color: Color(0xFF83C5BE))
                : ElevatedButton(
                    onPressed: _submitFinalReport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF83C5BE),
                      foregroundColor: const Color(0xFF004D55),
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text("STEP 2: PREDICT & SUBMIT", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
          ],
        ],
      );

  Widget _locCard(String coords) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.2),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.green.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.greenAccent),
            const SizedBox(width: 15),
            Text(coords, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
          ],
        ),
      );

  Widget _glassCard({required Widget child, double? height, double padding = 10}) => GlassmorphicContainer(
        width: double.infinity,
        height: height ?? 70,
        borderRadius: 20,
        blur: 10,
        alignment: Alignment.center,
        border: 1,
        linearGradient: LinearGradient(colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]),
        borderGradient: LinearGradient(colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)]),
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      );

  Widget _buildToggle() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            _toggleBtn(0, "Manual", Icons.edit_note),
            _toggleBtn(1, "Bluetooth", Icons.bluetooth),
          ],
        ),
      );

  Widget _toggleBtn(int idx, String label, IconData i) => Expanded(
        child: InkWell(
          onTap: () {
            setState(() => _inputMethod = idx);
            if (idx == 1) {
              _connectToNode(); 
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: _inputMethod == idx ? const Color(0xFF83C5BE) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(i, color: _inputMethod == idx ? const Color(0xFF004D55) : Colors.white70, size: 18),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(color: _inputMethod == idx ? const Color(0xFF004D55) : Colors.white70, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );

  Widget _bluetoothUI() => _glassCard(
        height: 150,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF83C5BE)),
            SizedBox(height: 20),
            Text("Syncing with Node...", style: TextStyle(color: Colors.white70)),
          ],
        ),
      );

  Widget _photoArea() => InkWell(
        onTap: () async {
          final pickedPhoto = await ImagePicker().pickImage(source: ImageSource.camera);
          if (pickedPhoto != null) setState(() => _ledPhoto = pickedPhoto);
        },
        child: _glassCard(
          height: 120,
          child: _ledPhoto == null
              ? const Icon(Icons.camera_alt, color: Colors.white38, size: 40)
              : Image.file(File(_ledPhoto!.path), fit: BoxFit.cover),
        ),
      );
}