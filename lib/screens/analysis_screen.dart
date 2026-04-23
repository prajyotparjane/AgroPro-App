import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'result_page.dart';
import 'login_page.dart';
import 'fields_page.dart';

class SoilInputPage extends StatefulWidget {
  const SoilInputPage({super.key});
  @override
  State<SoilInputPage> createState() => _SoilInputPageState();
}

class _SoilInputPageState extends State<SoilInputPage> {
  final api = ApiService();
  double n = 50, p = 30, k = 40, temp = 25, humidity = 60, ph = 7;
  String selectedSeason = "Kharif";
  bool loading = false;

  /// ✅ NEW: FETCH IOT DATA
  @override
  void initState() {
    super.initState();
    fetchIoTData();
  }

  Future<void> fetchIoTData() async {
    try {
      final data = await api.getLatestIoTData();

      if (data != null) {
        setState(() {
          n = data["N"]?.toDouble() ?? n;
          p = data["P"]?.toDouble() ?? p;
          k = data["K"]?.toDouble() ?? k;
          temp = data["Temperature"]?.toDouble() ?? temp;
          humidity = data["Humidity"]?.toDouble() ?? humidity;
          ph = data["pH"]?.toDouble() ?? ph;
        });
      }
    } catch (e) {
      print("IoT fetch error: $e");
    }
  }

  /// ✅ LOW LEVEL ALERT FUNCTION
  void checkLowLevels() {
    if (n < 30 ||
        p < 30 ||
        k < 30 ||
        ph < 4 ||
        temp < 15 ||
        humidity < 20) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Alert: Low nutrient/environment levels detected"),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Crop Analysis'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await api.logout();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Analysis', icon: Icon(Icons.analytics_outlined)),
              Tab(text: 'Fields', icon: Icon(Icons.grass)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionCard(
                  title: 'Soil Parameters',
                  child: Column(
                    children: [

                      /// ✅ NEW REFRESH BUTTON
                      ElevatedButton(
                        onPressed: fetchIoTData,
                        child: const Text("Refresh Sensor Data"),
                      ),
                      const SizedBox(height: 10),

                      _SliderRow(
                        label: 'Nitrogen (N)',
                        value: n,
                        unit: 'mg/kg',
                        color: Colors.orange,
                        onChanged: (v) => setState(() => n = v),
                      ),

                      _SliderRow(
                        label: 'Phosphorus (P)',
                        value: p,
                        unit: 'mg/kg',
                        color: Colors.deepOrange,
                        onChanged: (v) => setState(() => p = v),
                      ),

                      _SliderRow(
                        label: 'Potassium (K)',
                        value: k,
                        unit: 'mg/kg',
                        color: Colors.blue,
                        onChanged: (v) => setState(() => k = v),
                      ),

                      _SliderRow(
                        label: 'pH Level',
                        value: ph,
                        min: 0,
                        max: 14,
                        unit: 'pH',
                        color: Colors.purple,
                        onChanged: (v) => setState(() => ph = v),
                      ),

                      _SliderRow(
                        label: 'Temperature',
                        value: temp,
                        min: 0,
                        max: 50,
                        unit: '°C',
                        color: Colors.orange,
                        onChanged: (v) => setState(() => temp = v),
                      ),

                      _SliderRow(
                        label: 'Humidity',
                        value: humidity,
                        min: 0,
                        max: 100,
                        unit: '%',
                        color: Colors.cyan,
                        onChanged: (v) => setState(() => humidity = v),
                      ),

                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: selectedSeason,
                        decoration: const InputDecoration(labelText: "Season"),
                        items: ["Kharif", "Rabi", "Annual"]
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => selectedSeason = v!),
                      ),

                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : () async {

                                  /// ✅ ALERT CHECK
                                  checkLowLevels();

                                  setState(() => loading = true);

                                  try {
                                    final results = await api.predictCrop(
                                      n: n,
                                      p: p,
                                      k: k,
                                      temperature: temp,
                                      humidity: humidity,
                                      ph: ph,
                                      season: selectedSeason,
                                    );

                                    if (!mounted) return;

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ResultPage(results: results),
                                      ),
                                    );

                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("$e")),
                                    );
                                  }

                                  setState(() => loading = false);
                                },
                          child: loading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("GET CROP RECOMMENDATION"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const FieldsPage(),
          ],
        ),
      ),
    );
  }
}

/// ✅ SLIDER WIDGET (UNCHANGED)
class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final Color color;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    this.min = 0,
    this.max = 100,
    required this.unit,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text("$label: ${value.toStringAsFixed(0)} $unit"),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: color,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// ✅ CARD WIDGET (UNCHANGED)
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}