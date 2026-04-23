import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ResultPage extends StatelessWidget {
  final List<CropRecommendation> results;
  const ResultPage({super.key, required this.results});

  double toAcre(double value) {
    return value / 2.471;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Recommendation Result")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: results.length,
        itemBuilder: (_, i) {
          final r = results[i];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.crop,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text("Deficiency (kg/acre):"),

                  ...r.deficiency.entries.map((e) {
                    double value = 0;
                    if (e.value is num) {
                      value = toAcre(e.value.toDouble());
                    }
                    return Text(
                        "${e.key}: ${value.toStringAsFixed(2)}");
                  }),

                  const SizedBox(height: 10),

                  const Text("Organic Fertilizers (kg/acre):"),
                  ...r.fertilizers.map((f) => Text("• $f")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}