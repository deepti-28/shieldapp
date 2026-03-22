import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnalyzingScreen extends StatefulWidget {
  const AnalyzingScreen({super.key});

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  bool _isActive = true;
  int _threatLevel = 15;
  Map<String, int> _metrics = {
    'environmental': 12,
    'behavioral': 8,
    'contextual': 95,
    'predictive': 87,
  };
  Timer? _metricsTimer;

  @override
  void initState() {
    super.initState();
    _metricsTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_isActive && mounted) {
        setState(() {
          _threatLevel = math.Random().nextInt(21) + 10;
          _metrics = {
            'environmental': math.Random().nextInt(26) + 5,
            'behavioral': math.Random().nextInt(16) + 5,
            'contextual': math.Random().nextInt(16) + 85,
            'predictive': math.Random().nextInt(21) + 75,
          };
        });
      }
    });
  }

  @override
  void dispose() {
    _metricsTimer?.cancel();
    super.dispose();
  }

  Map<String, dynamic> _getThreatInfo() {
    if (_threatLevel < 30) return {'label': 'LOW', 'color': Colors.green};
    if (_threatLevel < 60) return {'label': 'MEDIUM', 'color': Colors.orange};
    return {'label': 'HIGH', 'color': Colors.red};
  }

  @override
  Widget build(BuildContext context) {
    final threat = _getThreatInfo();
    final Color threatColor = threat['color'] as Color;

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
                        Text('AI Analysis',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text('Intelligent threat assessment',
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
                                        Colors.green[500]!,
                                        Colors.green[600]!
                                      ]),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.psychology,
                                        color: Colors.white, size: 28),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text('AI Engine Status',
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
                                                ? 'Actively Analyzing'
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
                                activeColor: Colors.green,
                              ),
                            ],
                          ),
                          if (_isActive) ...[
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Overall Threat Level',
                                    style:
                                    TextStyle(fontWeight: FontWeight.w500)),
                                Row(
                                  children: [
                                    Text(threat['label'],
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: threatColor,
                                            fontSize: 14)),
                                    const SizedBox(width: 8),
                                    Text('$_threatLevel%',
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: threatColor)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Stack(
                              children: [
                                Container(
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                LayoutBuilder(builder: (context, constraints) {
                                  return Container(
                                    height: 16,
                                    width: constraints.maxWidth *
                                        (_threatLevel / 100),
                                    decoration: BoxDecoration(
                                      color: threatColor,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  );
                                }),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Low',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[500])),
                                Text('Medium',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[500])),
                                Text('High',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.grey[500])),
                              ],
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
                              Icon(Icons.trending_up, size: 20),
                              SizedBox(width: 8),
                              Text('Real-Time Metrics',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _MetricBar(
                              label: 'Environmental Risk',
                              value: _metrics['environmental']!,
                              color: Colors.blue),
                          _MetricBar(
                              label: 'Behavioral Patterns',
                              value: _metrics['behavioral']!,
                              color: Colors.purple),
                          _MetricBar(
                              label: 'Contextual Awareness',
                              value: _metrics['contextual']!,
                              color: Colors.green),
                          _MetricBar(
                              label: 'Predictive Accuracy',
                              value: _metrics['predictive']!,
                              color: Colors.orange),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _FeaturesList(),
                    const SizedBox(height: 24),
                    const _InsightsList(),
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

class _MetricBar extends StatelessWidget {
  final String label;
  final int value;
  final MaterialColor color;

  const _MetricBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
              Text('$value%',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: color[600])),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: value / 100,
            backgroundColor: Colors.grey[200],
            color: color[600],
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
          ),
        ],
      ),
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
          Text('Analysis Features',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _FeatureItem(
              title: 'Context Analysis', subtitle: 'Understands your situation'),
          _FeatureItem(
              title: 'Pattern Recognition',
              subtitle: 'Learns from behavior patterns'),
          _FeatureItem(
              title: 'Predictive Alerts',
              subtitle: 'Anticipates potential threats'),
          _FeatureItem(
              title: 'Multi-Input Fusion',
              subtitle: 'Combines audio, visual & location data'),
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

class _InsightsList extends StatelessWidget {
  const _InsightsList();

  final List<Map<String, dynamic>> insights = const [
    {
      'icon': Icons.shield,
      'color': Colors.green,
      'title': 'Safe Environment Detected',
      'subtitle': 'No immediate threats in your vicinity • 2 min ago'
    },
    {
      'icon': Icons.bolt,
      'color': Colors.blue,
      'title': 'Pattern Learning Update',
      'subtitle': 'AI model improved accuracy by 3% • 15 min ago'
    },
    {
      'icon': Icons.warning,
      'color': Colors.orange,
      'title': 'Unusual Activity Noted',
      'subtitle': 'Increased crowd density detected • 1 hour ago'
    },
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
              Text('Recent Insights',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) {
            final color = insight['color'] as MaterialColor;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  border: Border.all(color: color.withOpacity(0.3), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(insight['icon'] as IconData,
                        color: color[700], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(insight['title'],
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: color[900])),
                          const SizedBox(height: 4),
                          Text(insight['subtitle'],
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}