class AlertItem {
  final int id;
  final String message;
  final String severity; // "High", "Medium", "Low"
  final bool isRead;
  final DateTime createdAt;

  const AlertItem({
    required this.id,
    required this.message,
    required this.severity,
    required this.isRead,
    required this.createdAt,
  });
}
