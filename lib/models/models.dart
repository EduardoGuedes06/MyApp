enum OrderStatus {
  pendingPix, // Aguardando confirmação do Pix pelo usuário
  waitingAdmin, // Pago, aguardando Admin analisar localização e dados
  waitingSeller, // Aprovado pelo Admin, aguardando um Entregador aceitar
  waitingAdminDoc, // Entregador aceitou, aguardando aprovação final (duplo controle)
  inTransit, // Em curso de entrega
  delivered, // Finalizado (confirmado por ambos)
  rejected, // Recusado (pelo Admin ou por falha na logística)
}

class Product {
  final String id;
  final String realName;
  final String disguisedName;
  final double price;
  final String description; // Nova: Para a página de detalhes

  Product({
    required this.id,
    required this.realName,
    required this.disguisedName,
    required this.price,
    this.description =
        "Produto de alta qualidade da nossa curadoria exclusiva.",
  });
}

class Order {
  final String id;
  final String userId;
  final Product product;
  final DateTime createdAt;
  OrderStatus status;
  final String userLocation; // CEP ou Coordenada do cliente
  String? sellerId; // Quem pegou a entrega
  bool userConfirmed; // Usuário marcou como finalizado
  bool sellerConfirmed; // Entregador marcou como finalizado
  bool isReissue; // Marcar se é uma segunda tentativa após rejeição

  Order({
    required this.id,
    required this.userId,
    required this.product,
    required this.createdAt,
    this.status = OrderStatus.pendingPix,
    required this.userLocation,
    this.sellerId,
    this.userConfirmed = false,
    this.sellerConfirmed = false,
    this.isReissue = false,
  });
}
