import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;

  MockService._internal() {
    _carregarDadosDoDisco();
  }

  // --- CONTROLE DE SESSÃO ---
  String? _usuarioLogadoId;
  void setSessao(String id) {
    _usuarioLogadoId = id;
    print("SESSÃO ATIVA: $_usuarioLogadoId");
  }

  String? get usuarioLogadoId => _usuarioLogadoId;

  // --- DADOS EM MEMÓRIA ---
  Map<String, Map<String, String>> _usuariosAtivos = {
    "teste1": {"senha": "123", "perfil": "ADMIN"},
    "teste2": {"senha": "123", "perfil": "VENDEDOR"},
    "teste3": {"senha": "123", "perfil": "CLIENTE"},
  };

  List<String> _codigosConvite = ["VIP2026"];
  List<Map<String, dynamic>> _filaAnalise = [];
  List<Order> _orders = [];
  final List<Map<String, dynamic>> _carrinhoTemporario = [];

  // STREAMS
  final _filaStream = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _orderStream = StreamController<List<Order>>.broadcast();

  Stream<List<Map<String, dynamic>>> get solicitacoesStream =>
      _filaStream.stream;
  Stream<List<Order>> get ordersStream => _orderStream.stream;
  List<Map<String, dynamic>> get carrinhoTemporario => _carrinhoTemporario;

  // --- PERSISTÊNCIA NO ANDROID ---
  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/tabacaria_data.json');
  }

  Future<void> _salvarDadosNoDisco() async {
    try {
      final file = await _getFile();
      final String jsonContent = json.encode({
        'usuarios': _usuariosAtivos,
        'codigos': _codigosConvite,
        'fila': _filaAnalise,
      });
      await file.writeAsString(jsonContent);
    } catch (e) {
      print("ERRO SALVAR: $e");
    }
  }

  Future<void> _carregarDadosDoDisco() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = json.decode(content);
        _usuariosAtivos = Map<String, Map<String, String>>.from(
          (data['usuarios'] as Map).map(
            (k, v) => MapEntry(k, Map<String, String>.from(v)),
          ),
        );
        _codigosConvite = List<String>.from(data['codigos']);
        _filaAnalise = List<Map<String, dynamic>>.from(data['fila']);
        _filaStream.add(List.from(_filaAnalise));
      }
    } catch (e) {
      print("SISTEMA: Primeira execução.");
    }
  }

  // --- LÓGICA DE FILTROS E SEGURANÇA ---

  // Retorna apenas pedidos do usuário logado (Para a tela de histórico do Cliente)
  List<Order> obterMeusPedidos() {
    return _orders.where((o) => o.userId == _usuarioLogadoId).toList();
  }

  // Retorna todos os pedidos (Para a tela do Admin)
  List<Order> obterTodosPedidosAdmin() {
    return List.from(_orders);
  }

  // Trava: impede novo pedido se já houver um em andamento para este usuário
  bool possuiPedidoAtivo() {
    return _orders.any(
      (o) =>
          o.userId == _usuarioLogadoId &&
          o.status != OrderStatus.delivered &&
          o.status != OrderStatus.rejected,
    );
  }

  // --- CARRINHO ---

  void adicionarAoCarrinho(Product product, int quantidade) {
    _carrinhoTemporario.add({'product': product, 'qty': quantidade});
    _orderStream.add(List.from(_orders));
  }

  void limparCarrinho() => _carrinhoTemporario.clear();

  // --- FLUXO DE PEDIDOS ---

  void criarPedido(String localizacao) {
    if (possuiPedidoAtivo()) {
      print("BLOQUEIO: Usuário $_usuarioLogadoId já tem pedido ativo.");
      return;
    }

    for (var item in _carrinhoTemporario) {
      final product = item['product'] as Product;
      final qty = item['qty'] as int;

      for (int i = 0; i < qty; i++) {
        _orders.add(
          Order(
            id: "ORD-${DateTime.now().millisecondsSinceEpoch}-$i",
            userId: _usuarioLogadoId ?? "anonimo", // VINCULA O DONO
            product: product,
            createdAt: DateTime.now(),
            status: OrderStatus.pendingPix,
            userLocation: localizacao,
          ),
        );
      }
    }
    _carrinhoTemporario.clear();
    _orderStream.add(List.from(_orders));
    _salvarDadosNoDisco();
    print("📦 SISTEMA: Pedido de $_usuarioLogadoId criado.");
  }

  void confirmarTodosPagamentosPendentes() {
    for (var i = 0; i < _orders.length; i++) {
      if (_orders[i].status == OrderStatus.pendingPix &&
          _orders[i].userId == _usuarioLogadoId) {
        _orders[i].status = OrderStatus.waitingAdmin;
      }
    }
    _orderStream.add(List.from(_orders));
  }

  // --- MÉTODOS DE LOGÍSTICA (ADMIN/ENTREGADOR) ---

  void triagemAdminPedido(String orderId, bool aprovado) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = aprovado
          ? OrderStatus.waitingSeller
          : OrderStatus.rejected;
      _orderStream.add(List.from(_orders));
    }
  }

  void entregadorSolicitaEntrega(String orderId, String sellerId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.waitingAdminDoc;
      _orders[index].sellerId = sellerId;
      _orderStream.add(List.from(_orders));
    }
  }

  void aprovacaoFinalAdmin(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.inTransit;
      _orderStream.add(List.from(_orders));
    }
  }

  void finalizarPedido(String orderId, bool isUser) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      if (isUser)
        _orders[index].userConfirmed = true;
      else
        _orders[index].sellerConfirmed = true;

      if (_orders[index].userConfirmed && _orders[index].sellerConfirmed) {
        _orders[index].status = OrderStatus.delivered;
      }
      _orderStream.add(List.from(_orders));
    }
  }

  // --- ACESSO E GESTÃO ---

  void atualizarStreamAdmin() => _filaStream.add(List.from(_filaAnalise));

  String? obterPerfil(String login, String senha) {
    final loginLimpo = login.trim().toLowerCase();
    if (_usuariosAtivos.containsKey(loginLimpo)) {
      if (_usuariosAtivos[loginLimpo]!['senha'] == senha) {
        setSessao(loginLimpo); // ATIVA SESSÃO NO LOGIN
        return _usuariosAtivos[loginLimpo]!['perfil'];
      }
    }
    return null;
  }

  bool validarCodigo(String codigo) => _codigosConvite.contains(codigo.trim());

  void finalizarCadastro(String email, String senha, String codigo) {
    final emailLimpo = email.trim().toLowerCase();
    _usuariosAtivos[emailLimpo] = {"senha": senha, "perfil": "CLIENTE"};
    setSessao(emailLimpo); // ATIVA SESSÃO NO CADASTRO
    _codigosConvite.remove(codigo.trim());
    _salvarDadosNoDisco();
  }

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
      'data': DateTime.now().toIso8601String(),
    });
    _filaStream.add(List.from(_filaAnalise));
    _salvarDadosNoDisco();
  }

  String aprovarEGerarConvite(String id) {
    final codigo = "CONV-${DateTime.now().millisecond}";
    _codigosConvite.add(codigo);
    _filaAnalise.removeWhere((item) => item['id'] == id);
    _filaStream.add(List.from(_filaAnalise));
    _salvarDadosNoDisco();
    return codigo;
  }
}
