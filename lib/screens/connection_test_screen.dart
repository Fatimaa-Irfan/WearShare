import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

class ConnectionTestScreen extends StatefulWidget {
  const ConnectionTestScreen({super.key});

  @override
  State<ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  String result = 'Loading...';

  @override
  void initState() {
    super.initState();
    http
        .get(Uri.parse('${AppConfig.serverUrl}/'))
        .then((r) => setState(() => result = r.body))
        .catchError((e) => setState(() => result = 'ERROR: $e'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(result, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}