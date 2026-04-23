import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final api = ApiService();
  List history = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    try {
      final data = await api.getHistory();
      setState(() => history = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
    if (mounted) setState(() => loading = false);
  }

  double toAcre(double value) {
    return value / 2.471;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Prediction History")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? const Center(child: Text("No history yet"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (_, i) {
                    final h = history[i];

                    final result = h["result"] is String
                        ? jsonDecode(h["result"])
                        : h["result"];

                    final r = (result as List).isNotEmpty ? result[0] : null;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            /// 🌱 SOIL DATA (UNCHANGED)
                            Text(
                              "N:${h["N"]}  P:${h["P"]}  K:${h["K"]}",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text("Temp: ${h["Temperature"]}"),
                            Text("Humidity: ${h["Humidity"]}"),
                            Text("pH: ${h["pH"]}"),

                            const Divider(),

                            /// 🌾 RECOMMENDED CROP
                            if (r != null)
                              Text(
                                "Recommended Crop: ${r["crop"]}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                            const SizedBox(height: 8),

                            /// ⚠️ DEFICIENCY
                            if (r != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Deficiency (kg/acre):"),
                                  ...((r["deficiency"] ?? {}).entries.map((e) {
                                    double value = 0;
                                    if (e.value is num) {
                                      value = toAcre(e.value.toDouble());
                                    }
                                    return Text(
                                      "${e.key}: ${value.toStringAsFixed(2)}",
                                    );
                                  })),
                                ],
                              ),

                            const SizedBox(height: 8),

                            /// 🌿 FERTILIZERS
                            if (r != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Organic Fertilizers:"),
                                  ...((r["fertilizer_recommendation"] ?? [])
                                      .map((f) => Text("• $f"))),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}