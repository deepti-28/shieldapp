import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/safety_status.dart';

class DangerModeScreen extends StatefulWidget {
  const DangerModeScreen({super.key});

  @override
  State<DangerModeScreen> createState() => _DangerModeScreenState();
}

class _DangerModeScreenState extends State<DangerModeScreen>
    with SingleTickerProviderStateMixin {
  int _timeElapsed = 0;
  Timer? _timer;
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeElapsed++;
      });
    });

    _flashController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flashController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }

  void _handleStopAlarm() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    provider.setStatus(SafetyStatus.safe);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Red pulsing background
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              return Container(
                color: Colors.red.withOpacity(0.05 + _flashController.value * 0.1),
              );
            },
          ),

          // Flashing border
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.red.withOpacity(0.5 + _flashController.value * 0.5),
                    width: 8,
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Close button
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 32),
                    onPressed: _handleStopAlarm,
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Header
                        Icon(
                          Icons.warning,
                          size: 96,
                          color: Colors.red[700],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'DANGER DETECTED',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            letterSpacing: 2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Help Alert Activated',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Time elapsed: ${_formatTime(_timeElapsed)}',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Status Cards
                        _StatusCard(
                          icon: Icons.check_circle,
                          iconColor: Colors.green,
                          title: 'SOS Alert Sent',
                          subtitle: 'Emergency contacts notified',
                          borderColor: Colors.green,
                        ),
                        const SizedBox(height: 16),
                        _StatusCard(
                          icon: Icons.location_on,
                          iconColor: Colors.blue,
                          title: 'Location Sharing Active',
                          subtitle: 'Real-time GPS tracking enabled',
                          borderColor: Colors.blue,
                        ),
                        const SizedBox(height: 16),
                        _StatusCard(
                          icon: Icons.phone,
                          iconColor: Colors.purple,
                          title: 'Emergency Call In Progress',
                          subtitle: 'Calling emergency services...',
                          borderColor: Colors.purple,
                        ),
                        const SizedBox(height: 16),
                        _StatusCard(
                          icon: Icons.volume_up,
                          iconColor: Colors.orange,
                          title: 'Police Siren Active',
                          subtitle: 'Loud alarm sounding',
                          borderColor: Colors.orange,
                        ),

                        const SizedBox(height: 32),

                        // Action Buttons
                        ElevatedButton(
                          onPressed: _handleStopAlarm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[700],
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            minimumSize: const Size(double.infinity, 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.volume_off, size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Stop Alarm & Return Safe',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        OutlinedButton(
                          onPressed: () => Navigator.pushNamed(context, '/fake-call'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            minimumSize: const Size(double.infinity, 60),
                            side: BorderSide(color: Colors.grey[300]!, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.phone, size: 24),
                              SizedBox(width: 12),
                              Text(
                                'Activate Fake Call',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color borderColor;

  const _StatusCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              border: Border.all(color: iconColor, width: 2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
