class EventSummary {
  const EventSummary({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.participantCount,
    required this.itemCount,
    required this.subtotal,
    required this.paidAmount,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final int participantCount;
  final int itemCount;
  final int subtotal;
  final int paidAmount;

  int get total =>
      subtotal + (subtotal * 10 / 100).round() + (subtotal * 5 / 100).round();

  bool get isPaid => itemCount > 0 && paidAmount >= total;
}
