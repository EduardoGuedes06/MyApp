import 'dart:async';
import '../models/models.dart';

class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;
  MockService._internal();

  // 1. USUÁRIOS ATIVOS (Mapeamento de Login -> Dados)
  final Map<String, Map<String, String>> _usuariosAtivos = {
    "teste1": {"senha": "123", "perfil": "ADMIN"},
    "teste2": {"senha": "123", "perfil": "VENDEDOR"},
  };

  // 2. CÓDIGOS DE CONVITE (Chaves que permitem registro)
  final List<String> _codigosConvite = ["VIP2026"];

  // 3. FILA DE ANÁLISE (Nome, CPF, Email)
  final List<Map<String, dynamic>> _filaAnalise = [];

  // STREAMS
  final _filaStream = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _orderStream = StreamController<List<Order>>.broadcast();
  final List<Order> _orders = [];

  Stream<List<Map<String, dynamic>>> get solicitacoesStream =>
      _filaStream.stream;
  Stream<List<Order>> get ordersStream => _orderStream.stream;

  // --- MÉTODOS DE ACESSO ---

  // Retorna o perfil se o login for bem sucedido
  String? obterPerfil(String login, String senha) {
    final loginLimpo = login.trim().toLowerCase();
    if (_usuariosAtivos.containsKey(loginLimpo)) {
      if (_usuariosAtivos[loginLimpo]!['senha'] == senha) {
        return _usuariosAtivos[loginLimpo]!['perfil'];
      }
    }
    return null;
  }

  // Verifica se o código de convite existe
  bool validarCodigo(String codigo) {
    return _codigosConvite.contains(codigo.trim());
  }

  // Finaliza o cadastro e transforma o convidado em um CLIENTE ativo
  void finalizarCadastro(String email, String senha, String codigo) {
    final emailLimpo = email.trim().toLowerCase();
    _usuariosAtivos[emailLimpo] = {"senha": senha, "perfil": "CLIENTE"};
    // Remove o código para que ele não seja usado duas vezes
    _codigosConvite.remove(codigo.trim());
  }

  // --- MÉTODOS DE TRIAGEM (ADMIN) ---

  void enviarParaAnalise({
    required String nome,
    required String email,
    required String cpf,
  }) {
    _filaAnalise.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'nome': nome,
      'email': email.trim().toLowerCase(),
      'cpf': cpf,
      'data': DateTime.now(),
    });
    _filaStream.add(List.from(_filaAnalise));
  }

  String aprovarEGerarConvite(String id) {
    final codigo = "CONV-${DateTime.now().millisecond}";
    _codigosConvite.add(codigo);
    _filaAnalise.removeWhere((item) => item['id'] == id);
    _filaStream.add(List.from(_filaAnalise));
    return codigo;
  }

  // --- MÉTODOS DE PEDIDOS (MANTIDOS) ---

  void placeOrder(Product product) {
    final newOrder = Order(
      id: "ORD-${DateTime.now().millisecondsSinceEpoch}",
      product: product,
      createdAt: DateTime.now(),
      status: OrderStatus.pending,
    );
    _orders.add(newOrder);
    _orderStream.add(List.from(_orders));
  }

  void acceptOrder(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index].status = OrderStatus.accepted;
      _orderStream.add(List.from(_orders));
    }
  }
}
