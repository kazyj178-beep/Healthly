import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'OldRecordsPage.dart';

/// ================= NOTIFICATION SETUP =================
final FlutterLocalNotificationsPlugin notifications =
FlutterLocalNotificationsPlugin();

Future<void> showAlert(String title, String body) async {
  const androidDetails = AndroidNotificationDetails(
    'alerts_channel',
    'ESP32 Alerts',
    importance: Importance.max,
    priority: Priority.high,
  );

  const notiDetails = NotificationDetails(android: androidDetails);

  await notifications.show(
    DateTime.now().millisecondsSinceEpoch ~/ 1000,
    title,
    body,
    notiDetails,
  );
}

/// ================= DASHBOARD =================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DatabaseReference espRef =
  FirebaseDatabase.instance.ref("esp32_data");

  /// Prevent alert spam
  bool lastFall = false;
  bool lastTemp = false;
  bool lastBpm = false;
  bool lastPosture = false;

  /// ================= ALERT HANDLER =================
  void handleAlerts(Map<String, dynamic> data) {
    final name = data['name'] ?? 'Patient';

    if (data['fall_alert'] == true && !lastFall) {
      showAlert("⚠️ Fall Detected", "$name may have fallen.");
      lastFall = true;
    }
    if (data['fall_alert'] == false) lastFall = false;

    if (data['temp_alert'] == true && !lastTemp) {
      showAlert("🔥 High Temperature", "$name temperature crossed limit.");
      lastTemp = true;
    }
    if (data['temp_alert'] == false) lastTemp = false;

    if (data['bpm_alert'] == true && !lastBpm) {
      showAlert("❤️ Abnormal Heart Rate", "$name heart rate abnormal.");
      lastBpm = true;
    }
    if (data['bpm_alert'] == false) lastBpm = false;

    if (data['posture_alert'] == true && !lastPosture) {
      showAlert("🧍 Bad Posture", "$name posture issue detected.");
      lastPosture = true;
    }
    if (data['posture_alert'] == false) lastPosture = false;
  }

  /// ================= UI HELPERS =================
  Widget infoCard(String title, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 15)),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget alertTile(String title, bool status) {
    return ListTile(
      leading: Icon(
        status ? Icons.warning : Icons.check_circle,
        color: status ? Colors.red : Colors.green,
      ),
      title: Text(title),
      trailing: Text(
        status ? "ALERT" : "OK",
        style: TextStyle(
          color: status ? Colors.red : Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live ESP32 Dashboard"),
        centerTitle: true,
        backgroundColor: const Color(0xFF161B22),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {}); // force rebuild
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OldRecordsPage()),
              );
            },
          ),
        ],
      ),

      body: StreamBuilder<DatabaseEvent>(
        stream: espRef.limitToLast(1).onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData ||
              snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final Map<dynamic, dynamic> raw =
          snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

          final Map<String, dynamic> data =
          Map<String, dynamic>.from(raw.values.first);

          handleAlerts(data);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                data['name'] ?? 'Unknown',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              infoCard("🌡 Temperature", "${data['temp']} °C"),
              infoCard("❤️ BPM", "${data['bpm']}"),
              infoCard("📈 HRV", "${data['hrv']}"),
              infoCard("🧠 Stress Index", "${data['stress_index']}"),
              infoCard("🏃 Activity Index", "${data['activity_index']}"),
              infoCard("💚 Wellness Score", "${data['wellness_score']}"),

              const SizedBox(height: 14),

              alertTile("Fall Alert", data['fall_alert'] ?? false),
              alertTile("Temperature Alert", data['temp_alert'] ?? false),
              alertTile("BPM Alert", data['bpm_alert'] ?? false),
              alertTile("Posture Alert", data['posture_alert'] ?? false),

              const SizedBox(height: 12),
              Center(
                child: Text(
                  "⏱ ${data['timestamp']}",
                  style: const TextStyle(color: Colors.white54),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
