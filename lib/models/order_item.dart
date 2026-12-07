class OrderItem {
  OrderItem({
    this.id,
    required this.name,
    required this.price,
    required this.people,
    this.private = false,
  });

  final int? id;
  final String name;
  final int price;
  final List<String> people;
  final bool private;

  int get perPerson => people.isEmpty ? price : (price / people.length).round();
}
