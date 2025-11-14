import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TextEditingController urlController = TextEditingController();
  String responseText = "";

  Future<void> downloadMp3() async {
    String ytUrl = urlController.text.trim();

    if (ytUrl.isEmpty) {
      setState(() => responseText = "Please enter a YouTube link");
      return;
    }

    // -----------------------------
    // Request full Downloads access
    // -----------------------------
    if (await Permission.manageExternalStorage.request().isDenied) {
      setState(() => responseText = "Permission denied for Downloads folder");
      return;
    }

    try {
      setState(() {
        responseText = "Downloading...";
      });

      final dio = Dio();
      final backendUrl = "http://192.168.31.73:5000/convert";

      // Send POST and get MP3 bytes
      final response = await dio.post(
        backendUrl,
        data: {"url": ytUrl},
        options: Options(
          responseType: ResponseType.bytes,
          headers: {"Content-Type": "application/json"},
        ),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              responseText =
                  "Downloading: ${(received / total * 100).toStringAsFixed(0)}%";
            });
          }
        },
      );

      // -----------------------------
      // Save MP3 in Downloads folder
      // -----------------------------
      String downloadsPath = "/storage/emulated/0/Download";

      String filePath =
          "$downloadsPath/clipbeat_${DateTime.now().millisecondsSinceEpoch}.mp3";

      final file = File(filePath);
      await file.writeAsBytes(response.data);

      setState(() {
        responseText = "Saved → $filePath";
      });
    } catch (e) {
      setState(() {
        responseText = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ClipBeat - YT to MP3")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: urlController,
              decoration: InputDecoration(labelText: "Paste YouTube URL Here"),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: downloadMp3, child: Text("Download MP3")),
            SizedBox(height: 20),
            Text("Response: $responseText"),
          ],
        ),
      ),
    );
  }
}
