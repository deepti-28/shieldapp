import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/contact.dart';
import '../models/safety_status.dart';

class AppProvider extends ChangeNotifier {
  bool _isDangerMode = false;
  String _currentLocation = '';
  double? _latitude;
  double? _longitude;
  List<Contact> _contacts = [];
  bool _isListening = false;
  bool _isScanning = false;
  String _threatLevel = 'Safe';
  Contact? _selectedEmergencyContact;
  SafetyStatus _status = SafetyStatus.safe;
  bool _showUncomfortableModal = false;
  bool _autoCallEmergency = false;
  bool _enablePoliceSiren = false;
  bool _enableVoiceAssistant = false;
  String _codeWord = 'help';

  // Backend URL
  static const String BACKEND_URL = 'http://10.0.2.2:5000';

  // Getters
  bool get isDangerMode => _isDangerMode;
  String get currentLocation => _currentLocation;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  List<Contact> get contacts => _contacts;
  bool get isListening => _isListening;
  bool get isScanning => _isScanning;
  String get threatLevel => _threatLevel;
  Contact? get selectedEmergencyContact => _selectedEmergencyContact;
  SafetyStatus get status => _status;
  bool get showUncomfortableModal => _showUncomfortableModal;
  bool get autoCallEmergency => _autoCallEmergency;
  bool get enablePoliceSiren => _enablePoliceSiren;
  bool get enableVoiceAssistant => _enableVoiceAssistant;
  String get codeWord => _codeWord;

  // Fetch exact address from backend
  Future<String> fetchAddressFromBackend(double latitude, double longitude) async {
    try {
      final url = Uri.parse('$BACKEND_URL/api/location/get-address');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'latitude': latitude,
          'longitude': longitude,
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data['address'] ?? 'Address not available';
        }
      }
      return 'Address not available';
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching address from backend: $e');
      }
      return 'Could not fetch address';
    }
  }

  // Store location for emergency tracking
  Future<bool> storeLocationInBackend(double latitude, double longitude, String address, double accuracy, String userId) async {
    try {
      final url = Uri.parse('$BACKEND_URL/api/location/store');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
          'accuracy': accuracy,
        }),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error storing location: $e');
      }
      return false;
    }
  }

  // Log emergency call to backend
  Future<bool> logEmergencyCallToBackend(
    String phoneNumber,
    String? contactName,
    String userId,
    double? latitude,
    double? longitude,
    String? address,
  ) async {
    try {
      final url = Uri.parse('$BACKEND_URL/api/emergency/call/log');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'contactName': contactName,
          'phoneNumber': phoneNumber,
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        }),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error logging emergency call: $e');
      }
      return false;
    }
  }

  // Send SOS alert to backend
  Future<bool> sendSosAlertToBackend(
    String phoneNumber,
    String? contactName,
    String userId,
    double? latitude,
    double? longitude,
    String? address,
  ) async {
    try {
      final url = Uri.parse('$BACKEND_URL/api/emergency/alert/send');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'contactName': contactName,
          'phoneNumber': phoneNumber,
          'latitude': latitude,
          'longitude': longitude,
          'address': address,
        }),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print('Error sending SOS alert: $e');
      }
      return false;
    }
  }

  // Set safety status
  void setStatus(SafetyStatus status) {
    _status = status;
    _isDangerMode = status == SafetyStatus.danger;
    notifyListeners();
  }

  // Set show uncomfortable modal
  void setShowUncomfortableModal(bool show) {
    _showUncomfortableModal = show;
    notifyListeners();
  }

  // Toggle danger mode
  void toggleDangerMode() {
    _isDangerMode = !_isDangerMode;
    _status = _isDangerMode ? SafetyStatus.danger : SafetyStatus.safe;
    notifyListeners();
  }

  // Update location
  void updateLocation(String location) {
    _currentLocation = location;
    notifyListeners();
  }

  // Update location coordinates
  void updateLocationCoordinates(double latitude, double longitude) {
    _latitude = latitude;
    _longitude = longitude;
    notifyListeners();
  }

  // Add contact
  void addContact(Contact contact) {
    _contacts.add(contact);
    notifyListeners();
  }

  // Remove contact by ID
  void removeContact(String contactId) {
    _contacts.removeWhere((contact) => contact.id == contactId);
    notifyListeners();
  }

  // Remove contact by index
  void removeContactByIndex(int index) {
    if (index >= 0 && index < _contacts.length) {
      _contacts.removeAt(index);
      notifyListeners();
    }
  }

  // Select emergency contact
  void selectEmergencyContact(Contact contact) {
    _selectedEmergencyContact = contact;
    notifyListeners();
  }

  // Clear selected emergency contact
  void clearSelectedEmergencyContact() {
    _selectedEmergencyContact = null;
    notifyListeners();
  }

  // Toggle listening
  void toggleListening() {
    _isListening = !_isListening;
    notifyListeners();
  }

  // Toggle scanning
  void toggleScanning() {
    _isScanning = !_isScanning;
    notifyListeners();
  }

  // Update threat level
  void updateThreatLevel(String level) {
    _threatLevel = level;
    notifyListeners();
  }

  // Set auto call emergency
  void setAutoCallEmergency(bool value) {
    _autoCallEmergency = value;
    notifyListeners();
  }

  // Set enable police siren
  void setEnablePoliceSiren(bool value) {
    _enablePoliceSiren = value;
    notifyListeners();
  }

  // Set enable voice assistant
  void setEnableVoiceAssistant(bool value) {
    _enableVoiceAssistant = value;
    notifyListeners();
  }

  // Set code word
  void setCodeWord(String value) {
    _codeWord = value;
    notifyListeners();
  }

  // Call a contact
  Future<bool> callContact(Contact contact) async {
    try {
      // Log the call to backend
      await logEmergencyCallToBackend(
        contact.phone,
        contact.name,
        'user_001',
        _latitude,
        _longitude,
        _currentLocation,
      );

      // Initiate the phone call
      final Uri phoneUri = Uri(scheme: 'tel', path: contact.phone);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error calling ${contact.phone}: $e');
      }
      return false;
    }
  }

  // Call police (India - 112)
  Future<bool> callPolice() async {
    try {
      // Log the call to backend
      await logEmergencyCallToBackend(
        '112',
        'Police',
        'user_001',
        _latitude,
        _longitude,
        _currentLocation,
      );

      final Uri phoneUri = Uri(scheme: 'tel', path: '112');
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error calling police: $e');
      }
      return false;
    }
  }

  // Call selected emergency contact
  Future<bool> callEmergencyContact() async {
    if (_selectedEmergencyContact != null) {
      return await callContact(_selectedEmergencyContact!);
    } else if (_contacts.isNotEmpty) {
      return await callContact(_contacts.first);
    }
    return false;
  }

  // Send emergency alert to all contacts
  Future<void> sendEmergencyAlert() async {
    if (kDebugMode) {
      print('Emergency alert sent to ${_contacts.length} contacts');
    }

    // Send SOS alert to backend
    await sendSosAlertToBackend(
      '112',
      'Police Emergency',
      'user_001',
      _latitude,
      _longitude,
      _currentLocation,
    );

    // Call police first
    await callPolice();

    // Then call emergency contact if available
    if (_contacts.isNotEmpty) {
      await callEmergencyContact();
    }
  }

  // Check if can make calls
  Future<bool> canMakeCall() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '123');
    return await canLaunchUrl(phoneUri);
  }
}
