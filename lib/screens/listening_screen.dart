import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});@override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  bool _isActive = true;
  double _audioLevel = 0;
  Timer? _audioTimer;

  @override
  void initState() {
    super.initState();
    _startAudioSimulation();
  }

  @override
  void dispose() {
    _audioTimer?.cancel();
    super.dispose();
  }

  void _startAudioSimulation() {
    _audioTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (_isActive && mounted) {
        setState(() {
          _audioLevel = math.Random().nextDouble() * 100;
        });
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
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context)),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Voice Monitoring',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('AI-powered audio detection',
                            style: TextStyle(fontSize: 14, color: Colors.grey)),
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
                                      gradient: LinearGradient(colors: [
                                        Colors.blue[500]!,
                                        Colors.blue[600]!
                                      ]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.mic,
                                        color: Colors.white, size: 28),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text('Microphone Status',
                                          style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold)),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: _isActive
                                                  ? Colors.green
                                                  : Colors.grey,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            _isActive
                                                ? 'Actively Listening'
                                                : 'Inactive',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: _isActive
                                                  ? Colors.green[600]
                                                  : Colors.grey[500],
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
                                onChanged: (value) =>
                                    setState(() => _isActive = value),
                                activeColor: Colors.blue,
                              ),
                            ],
                          ),
                          if (_isActive) ...[
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Audio Level',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500)),
                                Text('${_audioLevel.toInt()}%',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[600])),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: _audioLevel / 100,
                              backgroundColor: Colors.grey[200],
                              color: Colors.blue[600],
                              minHeight: 12,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 80,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: List.generate(
                                    20, (i) => _WaveBar(key: ValueKey(i))),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _FeaturesList(),
                    const SizedBox(height: 24),
                    const _DetectionsList(),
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

class _WaveBar extends StatefulWidget {
  const _WaveBar({super.key});

  @override
  State<_WaveBar> createState() => _WaveBarState();
}

class _WaveBarState extends State<_WaveBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 6,
          height: 20 + _controller.value * 40,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [Colors.blue[600]!, Colors.blue[400]!],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      },
    );
  }
}

class _FeaturesList extends StatelessWidget {
  const _FeaturesList();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detection Features',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          _FeatureItem(
              title: 'Distress Keywords', subtitle: 'Detects "help", "stop", etc.'),
          _FeatureItem(
              title: 'Voice Tone Analysis', subtitle: 'Analyzes stress levels in voice'),
          _FeatureItem(
              title: 'Custom Code Word', subtitle: 'Triggers alert when spoken'),
          _FeatureItem(
              title: 'Scream Detection', subtitle: 'High volume sudden sounds'),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _FeatureItem({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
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
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetectionsList extends StatelessWidget {
  const _DetectionsList();

  final List<Map<String, dynamic>> detections = const [
    {'text': 'Help me!', 'time': '2 min ago', 'threat': true},
    {'text': 'I\'m fine', 'time': '5 min ago', 'threat': false},
    {'text': 'Please stop', 'time': '8 min ago', 'threat': true},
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
              Icon(Icons.history, size: 20), // Fixed: Icons.activity does not exist
              SizedBox(width: 8),
              Text('Recent Detections',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...detections.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: d['threat'] ? Colors.red[50] : Colors.grey[50],
                border: Border.all(
                    color: d['threat'] ? Colors.red[200]! : Colors.grey[300]!,
                    width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    d['threat'] ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                    color: d['threat'] ? Colors.red : Colors.grey[600],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d['text'],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: d['threat'] ? Colors.red[900] : Colors.black87,
                          ),
                        ),
                        Text(
                          d['time'],
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  if (d['threat'])
                    const Badge(
                      label: Text('THREAT'),
                      backgroundColor: Colors.red,
                    ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}