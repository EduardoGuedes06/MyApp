enum OrderStatus {
  pendingPix,
  waitingAdmin,
  waitingSeller,
  waitingAdminDoc,
  inTransit,
  delivered,
  rejected,
}

class Product {
  final String id;
  final String realName;
  final String disguisedName;
  final double price;
  final String description;

  Product({
    required this.id,
    required this.realName,
    required this.disguisedName,
    required this.price,
    this.description =
        "Produto de alta qualidade da nossa curadoria exclusiva.",
  });
}

class OrderItem {
  final Product product;
  final int quantity;

  OrderItem({required this.product, required this.quantity});

  double get total => product.price * quantity;
}

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final DateTime createdAt;
  OrderStatus status;
  final String userLocation;
  String? sellerId;
  bool userConfirmed;
  bool sellerConfirmed;
  bool isReissue;

  final String securityCode;
  final DateTime estimatedDelivery;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.createdAt,
    this.status = OrderStatus.pendingPix,
    required this.userLocation,
    this.sellerId,
    this.userConfirmed = false,
    this.sellerConfirmed = false,
    this.isReissue = false,
    required this.securityCode,
    required this.estimatedDelivery,
  });

  double get totalAmount => items.fold(0, (sum, item) => sum + item.total);
}
