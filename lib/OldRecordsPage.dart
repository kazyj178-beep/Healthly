import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class OldRecordsPage extends StatelessWidget {
  const OldRecordsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseReference espRef =
    FirebaseDatabase.instance.ref("esp32_data");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Old Records"),
        backgroundColor: const Color(0xFF161B22),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: espRef.limitToLast(200).onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData ||
              snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final Map<dynamic, dynamic> raw =
          snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

          final records = raw.values
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
            ..sort((a, b) =>
                b['timestamp'].compareTo(a['timestamp']));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final r = records[index];

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("⏱ ${r['timestamp']}",
                            style: const TextStyle(
                                fontSize: 12, color: Colors.white54)),
                        const SizedBox(height: 6),
                        Text("🌡 Temp: ${r['temp']} °C"),
                        Text("❤️ BPM: ${r['bpm']}"),
                        Text("📈 HRV: ${r['hrv']}"),
                        Text("💚 Wellness: ${r['wellness_score']}"),
                      ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
