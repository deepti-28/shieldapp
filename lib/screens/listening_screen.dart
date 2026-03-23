import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/safety_status.dart';  // ✅ Use the REAL one from models

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key});

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  bool _isListening = false;
  String _recognizedText = '';
  List<DetectedPhrase> _detectedPhrases = [];
  String _status = 'Ready (Demo Mode)';
  Timer? _listeningTimer;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _listeningTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  Future<void> _startListening() async {
    setState(() {
      _isListening = true;
      _recognizedText = '';
      _status = 'Listening... (demo)';
    });

    _animationController.repeat();

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.toggleListening();

    // Demo: Simulate speech after 3 seconds
    _listeningTimer = Timer(const Duration(seconds: 3), () async {
      setState(() {
        _recognizedText = 'Help! Someone is following me';
        _status = 'Analysis complete';
      });

      _analyzeRecognizedText(_recognizedText);
      await _stopListening();
    });
  }

  Future<void> _stopListening() async {
    _listeningTimer?.cancel();

    setState(() {
      _isListening = false;
      _status = _recognizedText.isEmpty ? 'No audio detected' : 'Analysis complete';
    });

    _animationController.stop();

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.toggleListening();
  }

  void _analyzeRecognizedText(String text) {
    final isThreatKeywordDetected = _detectThreatKeywords(text);
    final isEmotionalKeywordDetected = _detectEmotionalKeywords(text);
    final appProvider = Provider.of<AppProvider>(context, listen: false);

    DetectionType detectionType = DetectionType.normal;
    Color iconColor = Colors.blue;

    if (isThreatKeywordDetected) {
      detectionType = DetectionType.threat;
      iconColor = Colors.red;
      appProvider.setStatus(SafetyStatus.danger);  // ✅ Uses REAL SafetyStatus
    } else if (isEmotionalKeywordDetected) {
      detectionType = DetectionType.emotional;
      iconColor = Colors.orange;
      appProvider.setStatus(SafetyStatus.uncomfortable);  // ✅ Uses REAL SafetyStatus
    }

    final phrase = DetectedPhrase(
      text: text,
      timestamp: DateTime.now(),
      detectionType: detectionType,
      iconfColor: iconColor,
    );

    setState(() {
      _detectedPhrases.insert(0, phrase);
      if (_detectedPhrases.length > 20) {
        _detectedPhrases.removeLast();
      }
    });

    if (isThreatKeywordDetected && mounted) {
      _showThreatDialog();
    }
  }

  bool _detectThreatKeywords(String text) {
    final threatKeywords = [
      'help', 'emergency', 'police', 'danger', 'attack', 'rape', 'assault',
      'robbery', 'kidnap', 'abuse', 'threat', 'violent', 'harass', 'molest',
      'scary', 'afraid', 'terrified', 'panic'
    ];
    final lowerText = text.toLowerCase();
    for (final keyword in threatKeywords) {
      if (lowerText.contains(keyword)) return true;
    }
    return false;
  }

  bool _detectEmotionalKeywords(String text) {
    final emotionalKeywords = [
      'scared', 'worried', 'anxious', 'nervous', 'uncomfortable', 'uneasy',
      'suspicious', 'strange', 'odd', 'wrong', 'off', 'bad', 'terrible',
      'awful', 'horrible'
    ];
    final lowerText = text.toLowerCase();
    for (final keyword in emotionalKeywords) {
      if (lowerText.contains(keyword)) return true;
    }
    return false;
  }

  void _showThreatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Threat Detected'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Emergency keywords detected in audio:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[300]!),
              ),
              child: Text(
                '"$_recognizedText"',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Would you like to activate emergency mode?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final appProvider = Provider.of<AppProvider>(context, listen: false);
              appProvider.setStatus(SafetyStatus.danger);
              Navigator.pushNamed(context, '/danger');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Activate Emergency'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Listening'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Listening Status Card
              Card(
                color: _isListening ? Colors.purple[50] : Colors.grey[100],
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _isListening
                                  ? Colors.purple.withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                              boxShadow: _isListening
                                  ? [
                                      BoxShadow(
                                        color: Colors.purple.withOpacity(
                                          0.5 * _animationController.value,
                                        ),
                                        spreadRadius:
                                            20 * _animationController.value,
                                        blurRadius: 20,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Icon(
                              _isListening ? Icons.mic : Icons.mic_off,
                              size: 60,
                              color: _isListening ? Colors.purple : Colors.grey,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isListening ? 'AI IS LISTENING' : 'LISTENING INACTIVE',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: _isListening
                                      ? Colors.purple
                                      : Colors.grey[700],
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _status,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Current Recognition Text
              if (_recognizedText.isNotEmpty)
                Card(
                  color: Colors.blue[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recognized Text:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _recognizedText,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (_recognizedText.isNotEmpty) const SizedBox(height: 16),

              // Toggle Button
              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _toggleListening,
                  icon: Icon(_isListening ? Icons.stop_circle : Icons.mic),
                  label: Text(
                    _isListening ? 'STOP LISTENING' : 'START LISTENING',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isListening ? Colors.red : Colors.purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Detection History
              const Text(
                'Detection History:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _detectedPhrases.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hearing,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _isListening
                                  ? 'Listening for sounds...'
                                  : 'No detections yet',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _detectedPhrases.length,
                        itemBuilder: (context, index) {
                          final phrase = _detectedPhrases[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(
                                phrase.detectionType == DetectionType.threat
                                    ? Icons.warning
                                    : phrase.detectionType == DetectionType.emotional
                                        ? Icons.sentiment_dissatisfied
                                        : Icons.graphic_eq,
                                color: phrase.iconfColor,
                              ),
                              title: Text(
                                phrase.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${phrase.timestamp.hour}:${phrase.timestamp.minute}:${phrase.timestamp.second}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: phrase.iconfColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  phrase.detectionType.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: phrase.iconfColor,
                                  ),
                                ),
                              ),
                            ),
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

enum DetectionType {
  normal,
  emotional,
  threat;

  String get label {
    switch (this) {
      case DetectionType.normal:
        return 'Normal';
      case DetectionType.emotional:
        return 'Emotional';
      case DetectionType.threat:
        return 'Threat';
    }
  }
}

class DetectedPhrase {
  final String text;
  final DateTime timestamp;
  final DetectionType detectionType;
  final Color iconfColor;

  DetectedPhrase({
    required this.text,
    required this.timestamp,
    required this.detectionType,
    required this.iconfColor,
  });
}
