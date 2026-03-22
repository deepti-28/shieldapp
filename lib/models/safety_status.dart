enum SafetyStatus {
  safe,
  uncomfortable,
  danger,
}

extension SafetyStatusExtension on SafetyStatus {
  String get label {
    switch (this) {
      case SafetyStatus.safe:
        return 'SAFE';
      case SafetyStatus.uncomfortable:
        return 'UNCOMFORTABLE';
      case SafetyStatus.danger:
        return 'DANGER';
    }
  }

  String get color {
    switch (this) {
      case SafetyStatus.safe:
        return '#10b981'; // green
      case SafetyStatus.uncomfortable:
        return '#f59e0b'; // yellow
      case SafetyStatus.danger:
        return '#ef4444'; // red
    }
  }
}
