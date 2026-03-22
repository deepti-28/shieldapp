import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  double _lat = 37.7749;
  double _lng = -122.4194;
  int _accuracy = 12;
  bool _copied = false;
  Set<String> _selectedContacts = {};
  bool _isSharing = false;
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    // Simulate location updates
    _lat += (math.Random().nextDouble() - 0.5) * 0.01;
    _lng += (math.Random().nextDouble() - 0.5) * 0.01;
    _accuracy = math.Random().nextInt(16) + 5;

    _locationTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        _lat += (math.Random().nextDouble() - 0.5) * 0.0001;
        _lng += (math.Random().nextDouble() - 0.5) * 0.0001;
      });
    });
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  void _copyCoordinates() {
    Clipboard.setData(ClipboardData(text: '${_lat.toStringAsFixed(6)}, ${_lng.toStringAsFixed(6)}'));
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _shareLocation(AppProvider provider) {
    if (_selectedContacts.isEmpty) return;
    setState(() => _isSharing = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isSharing = false;
          _selectedContacts.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location shared with ${_selectedContacts.length} contact(s)!')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Colors.white, Color(0xFFFAF5FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 24),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Live Location', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Real-time GPS tracking', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Consumer<AppProvider>(
                  builder: (context, provider, child) {
                    return ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        // Location Status
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [Colors.blue[500]!, Colors.blue[600]!]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.navigation, color: Colors.white),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Location Active', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                        Row(
                                          children: [
                                            Icon(Icons.circle, size: 8, color: Colors.green),
                                            SizedBox(width: 6),
                                            Text('Live tracking', style: TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w500)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('ACCURACY', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                                    Text('±${_accuracy}m', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Map Preview
                        Container(
                          height: 256,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(colors: [Colors.blue[100]!, Colors.purple[100]!]),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(Icons.location_on, size: 64, color: Colors.red),
                              Positioned(
                                top: 16,
                                right: 16,
                                child: ElevatedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(Icons.public, size: 16),
                                  label: const Text('Open in Maps'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.grey[700],
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Coordinates
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('GPS Coordinates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: Icon(_copied ? Icons.check_circle : Icons.copy, color: _copied ? Colors.green : Colors.grey[600]),
                                    onPressed: _copyCoordinates,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Colors.blue[50]!, Colors.blue[100]!]),
                                  border: Border.all(color: Colors.blue[200]!),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('LATITUDE', style: TextStyle(fontSize: 12, color: Colors.blue[600], fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('${_lat.toStringAsFixed(6)}°', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue[900], fontFamily: 'monospace')),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Colors.purple[50]!, Colors.purple[100]!]),
                                  border: Border.all(color: Colors.purple[200]!),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('LONGITUDE', style: TextStyle(fontSize: 12, color: Colors.purple[600], fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text('${_lng.toStringAsFixed(6)}°', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.purple[900], fontFamily: 'monospace')),
                                  ],
                                ),
                              ),
                              if (_copied) ...[
                                const SizedBox(height: 12),
                                const Text('Coordinates copied to clipboard!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500)),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Share with Contacts
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [Colors.green[500]!, Colors.green[600]!]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.share, color: Colors.white, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text('Share Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ...provider.contacts.map((contact) {
                                final isSelected = _selectedContacts.contains(contact.id);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          _selectedContacts.remove(contact.id);
                                        } else {
                                          _selectedContacts.add(contact.id);
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: isSelected ? Colors.blue[50] : Colors.grey[50],
                                        border: Border.all(color: isSelected ? Colors.blue : Colors.grey[300]!, width: 2),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: isSelected ? Colors.blue : Colors.grey[300],
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                contact.name[0],
                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                                Text(contact.phone, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                              ],
                                            ),
                                          ),
                                          if (isSelected) const Icon(Icons.check_circle, color: Colors.blue),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _selectedContacts.isEmpty || _isSharing ? null : () => _shareLocation(provider),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[700],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  minimumSize: const Size(double.infinity, 56),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Text(
                                  _isSharing ? 'Sharing...' : 'Share with ${_selectedContacts.length} ${_selectedContacts.length == 1 ? "Contact" : "Contacts"}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
