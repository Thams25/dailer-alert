import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/call_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DailerAlertApp());
}

class DailerAlertApp extends StatelessWidget {
  const DailerAlertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Caller Announcer',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isServiceEnabled = false;
  final CallManager _callManager = CallManager();

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    await [
      Permission.phone,
      Permission.contacts,
      Permission.microphone,
      Permission.sms,
    ].request();
  }

  void _toggleService(bool value) {
    setState(() {
      _isServiceEnabled = value;
    });

    if (_isServiceEnabled) {
      _callManager.startListening();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcer Service Enabled')),
      );
    } else {
      _callManager.stopListening();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcer Service Disabled')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caller Announcer'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.record_voice_over,
              size: 100,
              color: Colors.deepPurpleAccent,
            ),
            const SizedBox(height: 30),
            Text(
              _isServiceEnabled ? 'Service is Active' : 'Service is Inactive',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'The app will announce incoming calls and listen for voice commands when active.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
            const SizedBox(height: 40),
            Switch.adaptive(
              value: _isServiceEnabled,
              onChanged: _toggleService,
              activeColor: Colors.deepPurpleAccent,
            ),
            const SizedBox(height: 40),
            TextButton.icon(
              onPressed: _showSettingsDialog,
              icon: const Icon(Icons.settings),
              label: const Text('Gemini Settings'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gemini API Key'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter your API Key"),
          obscureText: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('gemini_api_key', controller.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings Saved')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
