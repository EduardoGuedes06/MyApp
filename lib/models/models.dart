enum OrderStatus { pending, accepted, rejected }

enum UserStatus { guest, pending, approved }

class AppUser {
  final String id;
  final String name;
  final String phone;
  UserStatus status;

  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.status = UserStatus.pending,
  });
}

class Product {
  final String id;
  final String realName;
  final String disguisedName;
  final double price;

  Product({
    required this.id,
    required this.realName,
    required this.disguisedName,
    required this.price,
  });
}

class Order {
  final String id;
  final Product product;
  final DateTime createdAt;
  OrderStatus status;

  Order({
    required this.id,
    required this.product,
    required this.createdAt,
    this.status = OrderStatus.pending,
  });
}
