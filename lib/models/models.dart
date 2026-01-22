enum OrderStatus {
  pendingPix, // 0 - Criado, aguardando pagamento
  waitingAdmin, // 1 - Pago, aguardando triagem
  waitingSeller, // 2 - Aprovado, disponível na fila
  waitingAdminDoc, // 3 - Entregador aceitou, aguarda liberação central
  inTransit, // 4 - Saiu para entrega (Mapa ativo)
  arrived, // 5 - Entregador chegou ao local
  waitingCustomerConfirmation, // 6 - Entregador finalizou sua parte
  delivered, // 7 - Cliente confirmou (Finalizado)
  rejected, // 8 - Cancelado / Expirado / Erro de Código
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
  OrderStatus status; // Máquina de estados centralizada
  final String userLocation;
  String? sellerId;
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
    this.isReissue = false,
    required this.securityCode,
    required this.estimatedDelivery,
  });

  double get totalAmount => items.fold(0, (sum, item) => sum + item.total);
}
