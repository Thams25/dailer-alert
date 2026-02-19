import 'dart:async';
import 'package:phone_state/phone_state.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'voice_assistant.dart';
// Note: For actual SMS sending, background_sms or similar would be used in a real environment
// import 'package:background_sms/background_sms.dart'; 

class CallManager {
  final FlutterTts _tts = FlutterTts();
  final VoiceAssistant _voiceAssistant = VoiceAssistant();
  StreamSubscription<PhoneState>? _subscription;
  String? _lastNumber;

  CallManager() {
    _initTts();
    _setupVoiceActions();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.5);
  }

  void _setupVoiceActions() {
    _voiceAssistant.onActionRecognized = (action) async {
      print("Action requested via voice: $action");
      switch (action) {
        case "PICKUP":
          _answerCall();
          break;
        case "REJECT":
          _rejectCall();
          break;
        case "MUTE":
          _muteCall();
          break;
        case "SEND_BUSY_SMS":
          _sendBusySms();
          break;
        case "REPEAT_NAME":
          if (_lastNumber != null) await _announceCaller(_lastNumber!);
          break;
      }
    };
  }

  void startListening() {
    _subscription = PhoneState.stream.listen((PhoneState state) async {
      if (state.status == PhoneStateStatus.CALL_INCOMING) {
        String number = state.number ?? "Unknown";
        if (number != _lastNumber) {
          _lastNumber = number;
          await _announceCaller(number);
          // Start voice assistant to listen for commands
          _voiceAssistant.startListening();
        }
      } else if (state.status == PhoneStateStatus.CALL_ENDED ||
          state.status == PhoneStateStatus.CALL_HANGUP) {
        _lastNumber = null;
        await _tts.stop();
        _voiceAssistant.stopListening();
      }
    });
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _tts.stop();
    _voiceAssistant.stopListening();
  }

  // --- Call Control Methods (Conceptual/Native dependent) ---

  void _answerCall() {
    // In a real app, this would trigger a MethodChannel to the native InCallService
    print("Concept: Answering incoming call...");
    _tts.speak("Answering call...");
  }

  void _rejectCall() {
    print("Concept: Rejecting incoming call...");
    _tts.speak("Rejecting call...");
  }

  void _muteCall() {
    print("Concept: Muting ringer/mic...");
    _tts.speak("Muting call...");
  }

  void _sendBusySms() {
    if (_lastNumber != null) {
      print("Concept: Sending busy SMS to $_lastNumber");
      _tts.speak("Sending busy message...");
      // Implementation would use background_sms:
      // BackgroundSms.sendMessage(phoneNumber: _lastNumber!, message: "I'll call you back.");
    }
  }

  Future<void> _announceCaller(String number) async {
    String displayName = await _getContactName(number);
    String message = "Incoming call from $displayName";
    await _tts.speak(message);
  }

  Future<String> _getContactName(String number) async {
    if (number == "Unknown") return "Unknown Number";

    try {
      if (await FlutterContacts.requestPermission()) {
        final contacts = await FlutterContacts.getContacts(
          withProperties: true,
          withAccounts: true,
        );

        for (var contact in contacts) {
          for (var phone in contact.phones) {
            // Basic normalization for comparison
            if (phone.normalizedNumber.contains(number.replaceAll(RegExp(r'\D'), '')) ||
                number.replaceAll(RegExp(r'\D'), '').contains(phone.normalizedNumber)) {
              return contact.displayName;
            }
          }
        }
      }
    } catch (e) {
      print("Error looking up contact: $e");
    }

    return number; // Return number if contact not found
  }
}
