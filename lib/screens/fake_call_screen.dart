import 'dart:async';
import 'package:flutter/material.dart';

class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen>
    with SingleTickerProviderStateMixin {
  bool _isIncoming = true;
  int _callDuration = 0;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _acceptCall() {
    setState(() {
      _isIncoming = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _callDuration++;
      });
    });
  }

  void _rejectCall() {
    Navigator.pop(context);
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
          child: _isIncoming ? _buildIncomingCall() : _buildActiveCall(),
        ),
      ),
    );
  }

  Widget _buildIncomingCall() {
    return Column(
      children: [
        const SizedBox(height: 48),
        Text(
          'Incoming Call',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
        const Spacer(),
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 176 * (1 + _pulseController.value * 0.5),
                  height: 176 * (1 + _pulseController.value * 0.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3 - _pulseController.value * 0.3),
                      width: 4,
                    ),
                  ),
                ),
                Container(
                  width: 176,
                  height: 176,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.green[500]!, Colors.green[700]!],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.green[400]!, width: 4),
                  ),
                  child: const Icon(Icons.person, size: 80, color: Colors.white),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 32),
        const Text(
          'Mom',
          style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Mobile', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
        const SizedBox(height: 16),
        Text(
          'Incoming call...',
          style: TextStyle(fontSize: 18, color: Colors.green[600], fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.all(48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _CallButton(
                icon: Icons.call_end,
                color: Colors.red,
                label: 'Decline',
                onTap: _rejectCall,
              ),
              _CallButton(
                icon: Icons.call,
                color: Colors.green,
                label: 'Accept',
                onTap: _acceptCall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveCall() {
    return Column(
      children: [
        const SizedBox(height: 32),
        Text(
          'Call Connected',
          style: TextStyle(fontSize: 14, color: Colors.green[600], fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 48),
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.green[500]!, Colors.green[700]!]),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.green[400]!, width: 4),
          ),
          child: const Icon(Icons.person, size: 80, color: Colors.white),
        ),
        const SizedBox(height: 24),
        const Text('Mom', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            _formatDuration(_callDuration),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: Colors.green[600],
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(height: 48),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            border: Border.all(color: Colors.grey[300]!, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green[600],
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Mom', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    SizedBox(height: 8),
                    Text(
                      '"Where are you? I\'m coming to get you."',
                      style: TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ControlButton(icon: Icons.volume_up, label: 'Speaker'),
              _ControlButton(icon: Icons.mic, label: 'Mute'),
              _ControlButton(icon: Icons.videocam, label: 'Video'),
              _ControlButton(icon: Icons.person_add, label: 'Add'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _CallButton(
          icon: Icons.call_end,
          color: Colors.red,
          label: 'End Call',
          onTap: _rejectCall,
        ),
        const SizedBox(height: 48),
      ],
    );
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final MaterialColor color; // FIXED: Changed from Color to MaterialColor
  final String label;
  final VoidCallback onTap;

  const _CallButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              // Bracket indexing [600] now works because color is MaterialColor
              gradient: LinearGradient(colors: [color[600]!, color[700]!]),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.3), blurRadius: 16, spreadRadius: 4),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 36),
          ),
        ),
        const SizedBox(height: 12),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ControlButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!, width: 2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}