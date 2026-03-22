import 'dart:async';
import 'package:flutter/material.dart';

class ScanningScreen extends StatefulWidget {
  const ScanningScreen({super.key});

  @override
  State<ScanningScreen> createState() => _ScanningScreenState();
}

class _ScanningScreenState extends State<ScanningScreen>
    with SingleTickerProviderStateMixin {
  bool _isActive = true;
  int _scanProgress = 0;
  Timer? _scanTimer;
  late AnimationController _scanLineController;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _scanTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_isActive && mounted) {
        setState(() {
          _scanProgress = (_scanProgress + 1) % 101;
        });
      }
    });
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _scanLineController.dispose();
    super.dispose();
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
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Visual Monitoring', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Real-time camera surveillance', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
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
                              Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [Colors.purple[500]!, Colors.purple[600]!]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.videocam, color: Colors.white, size: 28),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Camera Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: _isActive ? Colors.green : Colors.grey,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _isActive ? 'Actively Scanning' : 'Inactive',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: _isActive ? Colors.green[600] : Colors.grey[500],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Switch(
                                value: _isActive,
                                onChanged: (value) => setState(() => _isActive = value),
                                activeColor: Colors.purple,
                              ),
                            ],
                          ),
                          if (_isActive) ...[
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Scan Progress', style: TextStyle(fontWeight: FontWeight.w500)),
                                Text('$_scanProgress%', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple[600])),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: _scanProgress / 100,
                              backgroundColor: Colors.grey[200],
                              color: Colors.purple[600],
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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
                          const Row(
                            children: [
                              Icon(Icons.videocam, color: Colors.purple, size: 20),
                              SizedBox(width: 8),
                              Text('Live Safety Monitoring', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 256,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [Colors.grey[100]!, Colors.grey[200]!]),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey[300]!, width: 2),
                            ),
                            child: Stack(
                              children: [
                                // Scanning line
                                if (_isActive)
                                  AnimatedBuilder(
                                    animation: _scanLineController,
                                    builder: (context, child) {
                                      return Positioned(
                                        top: _scanLineController.value * 256,
                                        left: 0,
                                        right: 0,
                                        child: Container(
                                          height: 4,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [Colors.transparent, Colors.purple[500]!, Colors.transparent],
                                            ),
                                            boxShadow: [
                                              BoxShadow(color: Colors.purple.withOpacity(0.5), blurRadius: 8),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.videocam, size: 64, color: Colors.grey),
                                      const SizedBox(height: 12),
                                      const Text('Camera Feed Active', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey)),
                                      if (_isActive) ...[
                                        const SizedBox(height: 8),
                                        Text('Analyzing surroundings...', style: TextStyle(fontSize: 12, color: Colors.purple[600], fontWeight: FontWeight.w600)),
                                      ],
                                    ],
                                  ),
                                ),
                                // Corner brackets
                                ...[
                                  Positioned(top: 8, left: 8, child: _CornerBracket(Colors.purple[500]!)),
                                  Positioned(top: 8, right: 8, child: Transform.scale(scaleX: -1, child: _CornerBracket(Colors.purple[500]!))),
                                  Positioned(bottom: 8, left: 8, child: Transform.scale(scaleY: -1, child: _CornerBracket(Colors.purple[500]!))),
                                  Positioned(bottom: 8, right: 8, child: Transform.scale(scaleX: -1, scaleY: -1, child: _CornerBracket(Colors.purple[500]!))),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _FeaturesList(),
                    const SizedBox(height: 24),
                    _DetectionsList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final Color color;
  const _CornerBracket(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: color, width: 2),
          left: BorderSide(color: color, width: 2),
        ),
      ),
    );
  }
}

class _FeaturesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Detection Capabilities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _FeatureItem('Person Detection', 'Identifies individuals nearby'),
          _FeatureItem('Threat Recognition', 'Detects suspicious behavior'),
          _FeatureItem('Motion Tracking', 'Follows movement patterns'),
          _FeatureItem('Low-Light Vision', 'Works in dark environments'),
        ],
      ),
    );
  }
}

Widget _FeatureItem(String title, String subtitle) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetectionsList extends StatelessWidget {
  final List<Map<String, dynamic>> detections = [
    {'name': 'Person', 'confidence': 98, 'threat': false, 'time': 'Just now'},
    {'name': 'Unknown Individual', 'confidence': 87, 'threat': true, 'time': '5 sec ago'},
    {'name': 'Vehicle', 'confidence': 92, 'threat': false, 'time': '12 sec ago'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history, size: 20),
              SizedBox(width: 8),
              Text('Recent Detections', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...detections.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: d['threat'] ? Colors.red[50] : Colors.grey[50],
                border: Border.all(color: d['threat'] ? Colors.red[200]! : Colors.grey[300]!, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(d['threat'] ? Icons.person_off : Icons.visibility, color: d['threat'] ? Colors.red : Colors.grey[600], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d['name'], style: TextStyle(fontWeight: FontWeight.w600, color: d['threat'] ? Colors.red[900] : Colors.grey[900])),
                        Text('${d['confidence']}% confidence • ${d['time']}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  if (d['threat']) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.red[600], borderRadius: BorderRadius.circular(12)),
                    child: const Text('ALERT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }
}
