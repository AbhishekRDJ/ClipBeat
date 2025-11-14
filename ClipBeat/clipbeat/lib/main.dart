import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

  Future<void> sendUrl() async {
    final url = "http://YOUR_SERVER_IP:5000/convert";

    final res = await http.post(
      Uri.parse(url),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"url": urlController.text}),
    );

    setState(() {
      responseText = res.body.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("YT to MP3 - Phase 1")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: urlController,
              decoration: InputDecoration(labelText: "Paste YouTube URL Here"),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: sendUrl, child: Text("Send to Backend")),
            SizedBox(height: 20),
            Text("Response: $responseText"),
          ],
        ),
      ),
    );
  }
}
