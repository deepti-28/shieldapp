enum SafetyStatus {
  safe,
  uncomfortable,
  danger;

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

  String get description {
    switch (this) {
      case SafetyStatus.safe:
        return 'Everything is okay';
      case SafetyStatus.uncomfortable:
        return 'Something feels off';
      case SafetyStatus.danger:
        return 'Emergency assistance needed';
    }
  }
}
