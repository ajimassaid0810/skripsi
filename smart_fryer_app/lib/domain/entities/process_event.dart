class ProcessEvent {
  const ProcessEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.occurredAt,
    this.state,
  });

  final String id;
  final String type;
  final String title;
  final String description;
  final DateTime occurredAt;
  final String? state;
}
