import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../models/safety_status.dart';

class AppProvider with ChangeNotifier {
  SafetyStatus _status = SafetyStatus.safe;
  List<Contact> _contacts = [
    Contact(id: '1', name: 'Mom', phone: '+1 (555) 123-4567'),
    Contact(id: '2', name: 'Best Friend', phone: '+1 (555) 987-6543'),
  ];

  bool _autoCallEmergency = true;
  bool _enablePoliceSiren = false;
  bool _enableVoiceAssistant = true;
  String _codeWord = '';
  bool _isListening = true;
  bool _showUncomfortableModal = false;

  // Getters
  SafetyStatus get status => _status;
  List<Contact> get contacts => _contacts;
  bool get autoCallEmergency => _autoCallEmergency;
  bool get enablePoliceSiren => _enablePoliceSiren;
  bool get enableVoiceAssistant => _enableVoiceAssistant;
  String get codeWord => _codeWord;
  bool get isListening => _isListening;
  bool get showUncomfortableModal => _showUncomfortableModal;

  // Setters
  void setStatus(SafetyStatus status) {
    _status = status;
    notifyListeners();
  }

  void addContact(Contact contact) {
    _contacts.add(contact);
    notifyListeners();
  }

  void removeContact(String id) {
    _contacts.removeWhere((contact) => contact.id == id);
    notifyListeners();
  }

  void setAutoCallEmergency(bool value) {
    _autoCallEmergency = value;
    notifyListeners();
  }

  void setEnablePoliceSiren(bool value) {
    _enablePoliceSiren = value;
    notifyListeners();
  }

  void setEnableVoiceAssistant(bool value) {
    _enableVoiceAssistant = value;
    notifyListeners();
  }

  void setCodeWord(String value) {
    _codeWord = value;
    notifyListeners();
  }

  void setIsListening(bool value) {
    _isListening = value;
    notifyListeners();
  }

  void setShowUncomfortableModal(bool value) {
    _showUncomfortableModal = value;
    notifyListeners();
  }
}
