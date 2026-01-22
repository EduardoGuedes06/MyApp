import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:app/services/notification_service.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class MockService {
  static final MockService _instance = MockService._internal();
  final NotificationService _notificationService = NotificationService();
  factory MockService() => _instance;

  MockService._internal() {
    resetarBancoCompleto().then((_) {
      _carregarDadosDoDisco();
    });
  }

  String? _usuarioLogadoId;
  void setSessao(String id) {
    _usuarioLogadoId = id;
    print("SESSÃO ATIVA: $_usuarioLogadoId");
  }

  String? get usuarioLogadoId => _usuarioLogadoId;

  Map<String, Map<String, String>> _usuariosAtivos = {
    "teste1": {"senha": "123", "perfil": "ADMIN"},
    "teste2": {"senha": "123", "perfil": "VENDEDOR"},
    "teste3": {"senha": "123", "perfil": "CLIENTE"},
  };
  List<Map<String, dynamic>> _historicoAcessos = [];
  Map<String, List<Map<String, dynamic>>> _enderecosUsuarios = {};
  Map<String, List<Map<String, dynamic>>> _notificacoesUsuarios = {};

  List<String> _codigosConvite = ["VIP2026"];
  Map<String, String> _perfilPorCodigo = {};
  List<Map<String, dynamic>> _filaAnalise = [];
  List<Order> _orders = [];
  final List<Map<String, dynamic>> _carrinhoTemporario = [];

  final _filaStream = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _orderStream = StreamController<List<Order>>.broadcast();
  final _userDataStream = StreamController<void>.broadcast();

  Stream<List<Map<String, dynamic>>> get solicitacoesStream =>
      _filaStream.stream;
  Stream<List<Order>> get ordersStream => _orderStream.stream;
  Stream<void> get userDataStream => _userDataStream.stream;
  List<Map<String, dynamic>> get carrinhoTemporario => _carrinhoTemporario;

  void _notificarStreams() {
    _orderStream.add(List.from(_orders));
    _filaStream.add(List.from(_filaAnalise));
    _userDataStream.add(null);
  }

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/tabacaria_v2_data.json');
  }

  Future<void> _salvarDadosNoDisco() async {
    try {
      final file = await _getFile();

      List<Map<String, dynamic>> ordersJson = _orders
          .map(
            (o) => {
              'id': o.id,
              'userId': o.userId,
              'createdAt': o.createdAt.toIso8601String(),
              'status': o.status.index,
              'userLocation': o.userLocation,
              'historicoAcessos': _historicoAcessos,
              'sellerId': o.sellerId,
              'securityCode': o.securityCode,
              'estimatedDelivery': o.estimatedDelivery.toIso8601String(),
              'items': o.items
                  .map(
                    (i) => {
                      'quantity': i.quantity,
                      'product': {
                        'id': i.product.id,
                        'realName': i.product.realName,
                        'disguisedName': i.product.disguisedName,
                        'price': i.product.price,
                      },
                    },
                  )
                  .toList(),
            },
          )
          .toList();

      final String jsonContent = json.encode({
        'usuarios': _usuariosAtivos,
        'codigos': _codigosConvite,
        'fila': _filaAnalise,
        'enderecos': _enderecosUsuarios,
        'notificacoes': _notificacoesUsuarios,
        'pedidos': ordersJson,
        'perfilPorCodigo': _perfilPorCodigo, // ADICIONE ESTA LINHA
      });
      await file.writeAsString(jsonContent);
    } catch (e) {
      print("ERRO SALVAR: $e");
    }
  }

  List<Order> obterTodosPedidosParaAdmin() {
    return List.from(_orders);
  }

  Future<void> _carregarDadosDoDisco() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = json.decode(content);
        _historicoAcessos =
            List<Map<String, dynamic>>.from(data['historicoAcessos'] ?? []);
        _usuariosAtivos = Map<String, Map<String, String>>.from(
          (data['usuarios'] as Map).map(
            (k, v) => MapEntry(k, Map<String, String>.from(v)),
          ),
        );
        _filaAnalise = List<Map<String, dynamic>>.from(data['fila']);
        _codigosConvite = List<String>.from(data['codigos']);
        _perfilPorCodigo = Map<String, String>.from(
          data['perfilPorCodigo'] ?? {},
        ); // ADICIONE ESTA LINHA

        _enderecosUsuarios = (data['enderecos'] as Map)
            .cast<String, List<dynamic>>()
            .map((k, v) => MapEntry(k, v.cast<Map<String, dynamic>>()));
        _notificacoesUsuarios = (data['notificacoes'] as Map)
            .cast<String, List<dynamic>>()
            .map((k, v) => MapEntry(k, v.cast<Map<String, dynamic>>()));

        if (data['pedidos'] != null) {
          final List listagemJson = data['pedidos'] as List;
          print("DEBUG: Carregando ${listagemJson.length} pedidos do disco...");

          _orders = listagemJson.map((o) {
            int statusIndex = 0;
            try {
              statusIndex = int.parse(o['status'].toString());
            } catch (e) {
              print(
                "DEBUG ERROR: Falha ao converter status do pedido ${o['id']}",
              );
            }

            return Order(
              id: o['id'].toString(),
              userId: o['userId'].toString(),
              createdAt: DateTime.parse(o['createdAt']),
              status: OrderStatus.values[statusIndex],
              userLocation: o['userLocation'].toString(),
              sellerId: o['sellerId']?.toString(),
              securityCode: o['securityCode']?.toString() ?? "0000",
              estimatedDelivery: o['estimatedDelivery'] != null
                  ? DateTime.parse(o['estimatedDelivery'])
                  : DateTime.now().add(const Duration(minutes: 30)),
              items: (o['items'] as List).map((i) {
                return OrderItem(
                  quantity: int.tryParse(i['quantity'].toString()) ?? 1,
                  product: Product(
                    id: i['product']['id'].toString(),
                    realName: i['product']['realName'].toString(),
                    disguisedName: i['product']['disguisedName'].toString(),
                    price: double.tryParse(i['product']['price'].toString()) ??
                        0.0,
                  ),
                );
              }).toList(),
            );
          }).toList();

          print(
            "DEBUG: Carregamento concluído. Total em memória: ${_orders.length}",
          );
        }
        _notificarStreams();
      }
    } catch (e, stack) {
      print("CRITICAL ERROR NO CARREGAMENTO: $e");
      print(stack);
    }
  }

  List<Map<String, dynamic>> obterMeusEnderecos() {
    final id = _usuarioLogadoId;
    return id == null ? [] : _enderecosUsuarios[id] ?? [];
  }

  bool temEnderecoCadastrado() => obterMeusEnderecos().isNotEmpty;

  void adicionarEndereco(String titulo, String rua, String comp) {
    final id = _usuarioLogadoId;
    if (id == null) return;
    _enderecosUsuarios[id] ??= [];
    _enderecosUsuarios[id]!.add({
      "titulo": titulo,
      "rua": rua,
      "comp": comp,
      "selecionado": _enderecosUsuarios[id]!.isEmpty,
    });
    _salvarDadosNoDisco();
    _userDataStream.add(null);
  }

  void selecionarEndereco(int index) {
    final ends = obterMeusEnderecos();
    for (var i = 0; i < ends.length; i++) ends[i]['selecionado'] = (i == index);
    _salvarDadosNoDisco();
    _userDataStream.add(null);
  }

  List<Map<String, dynamic>> obterMinhasNotificacoes() {
    final id = _usuarioLogadoId;
    return id == null ? [] : _notificacoesUsuarios[id] ?? [];
  }

  void criarNotificacao(String titulo, String corpo, String tipoIcone) {
    final id = _usuarioLogadoId;
    if (id == null) return;

    _notificacoesUsuarios[id] ??= [];
    _notificacoesUsuarios[id]!.insert(0, {
      "titulo": titulo,
      "corpo": corpo,
      "icone": tipoIcone,
      "hora":
          "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
    });
    _notificationService.showInstantNotification(titulo, corpo);

    _salvarDadosNoDisco();
    _userDataStream.add(null);
  }

  List<Order> obterMeusPedidos() =>
      _orders.where((o) => o.userId == _usuarioLogadoId).toList();

  bool possuiPedidoAtivo() => _orders.any(
        (o) =>
            o.userId == _usuarioLogadoId &&
            o.status != OrderStatus.delivered &&
            o.status != OrderStatus.rejected,
      );

  void adicionarAoCarrinho(Product product, int quantidade) {
    _carrinhoTemporario.add({'product': product, 'qty': quantidade});
    _notificarStreams();
  }

  void limparCarrinho() {
    _carrinhoTemporario.clear();
    _notificarStreams();
  }

  void criarPedido(String localizacao) {
    if (possuiPedidoAtivo() || _carrinhoTemporario.isEmpty) return;

    final String code =
        (1000 + (DateTime.now().millisecondsSinceEpoch % 9000)).toString();
    final DateTime prediction = DateTime.now().add(const Duration(minutes: 30));

    _orders.add(
      Order(
        id: "ORD-${DateTime.now().millisecondsSinceEpoch}",
        userId: _usuarioLogadoId ?? "anonimo",
        securityCode: code,
        estimatedDelivery: prediction,
        items: _carrinhoTemporario
            .map((i) => OrderItem(product: i['product'], quantity: i['qty']))
            .toList(),
        createdAt: DateTime.now(),
        status: OrderStatus.pendingPix,
        userLocation: localizacao,
      ),
    );
    criarNotificacao("Pedido Criado", "Aguardando pagamento Pix.", "pix");
    _carrinhoTemporario.clear();
    _salvarDadosNoDisco();
    _notificarStreams();
  }

  void confirmarTodosPagamentosPendentes() {
    for (var o in _orders) {
      if (o.status == OrderStatus.pendingPix && o.userId == _usuarioLogadoId)
        o.status = OrderStatus.waitingAdmin;
    }
    criarNotificacao(
      "Pagamento Recebido",
      "Seu pedido está em análise.",
      "timer",
    );
    _salvarDadosNoDisco();
    _notificarStreams();
  }

  void triagemAdminPedido(String orderId, bool aprovado) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status =
          aprovado ? OrderStatus.waitingSeller : OrderStatus.rejected;
      _salvarDadosNoDisco();
      _notificarStreams();
    }
  }

  void aprovacaoFinalAdmin(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.inTransit;
      _salvarDadosNoDisco();
      _notificarStreams();
      criarNotificacao(
        "Saiu para Entrega",
        "O entregador está a caminho!",
        "moped",
      );
    }
  }

  void finalizarPedido(String orderId, bool isUser) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    final order = _orders[index];

    if (!isUser) {
      if (order.status == OrderStatus.inTransit) {
        order.status = OrderStatus.arrived;
        criarNotificacao(
          "Entregador Chegou",
          "O pedido está na sua porta!",
          "location_on",
        );
      } else if (order.status == OrderStatus.arrived) {
        order.status = OrderStatus.waitingCustomerConfirmation;
        criarNotificacao(
          "Entrega Realizada",
          "Confirme o recebimento no app.",
          "check_circle",
        );
      }
    } else {
      if (order.status.index >= 4 && order.status.index <= 6) {
        order.status = OrderStatus.delivered;
        criarNotificacao(
          "Pedido Concluído",
          "Obrigado por comprar conosco!",
          "done_all",
        );
      }
    }

    _salvarDadosNoDisco();
    _notificarStreams();
  }

  String? obterPerfil(String login, String senha) {
    final loginLimpo = login.trim().toLowerCase();
    if (_usuariosAtivos.containsKey(loginLimpo) &&
        _usuariosAtivos[loginLimpo]!['senha'] == senha) {
      setSessao(loginLimpo);
      return _usuariosAtivos[loginLimpo]!['perfil'];
    }
    return null;
  }

  bool validarCodigo(String codigo) => _codigosConvite.contains(codigo.trim());

  void atualizarStreamAdmin() => _notificarStreams();

  void entregadorSolicitaEntrega(String orderId, String sellerId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.waitingAdminDoc;
      _orders[index].sellerId = sellerId;
      _salvarDadosNoDisco();
      _notificarStreams();
    }
  }

  void enviarParaAnalise({
    required String nome,
    required String email,
    required String cpf,
    required String perfil, // Parâmetro adicionado
  }) {
    _filaAnalise.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'nome': nome,
      'email': email.trim().toLowerCase(),
      'cpf': cpf,
      'perfil': perfil, // Salvo na fila
      'data': DateTime.now().toIso8601String(),
    });
    _salvarDadosNoDisco();
    _notificarStreams();
  }

  String aprovarEGerarConvite(String id) {
    final solicitacao = _filaAnalise.firstWhere((item) => item['id'] == id);
    final perfilAprovado = solicitacao['perfil'] ?? "CLIENTE";
    final codigo =
        "CONV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";

    _codigosConvite.add(codigo);
    _perfilPorCodigo[codigo] = perfilAprovado;

    _historicoAcessos.add({
      ...solicitacao,
      'status': 'APROVADO',
      'codigoGerado': codigo,
      'dataHistorico': DateTime.now().toIso8601String(),
    });

    _filaAnalise.removeWhere((item) => item['id'] == id);
    _salvarDadosNoDisco();
    _notificarStreams();
    return codigo;
  }

  Map<String, int> obterContadoresAdmin() {
    return {
      'acessos': _filaAnalise.length,
      'pedidos': _orders
          .where((o) =>
              o.status == OrderStatus.waitingAdmin ||
              o.status == OrderStatus.waitingAdminDoc)
          .length,
    };
  }

  List<Map<String, dynamic>> obterRelatorioMisto() {
    List<Map<String, dynamic>> listagem = [];

    for (var o in _orders) {
      listagem.add({
        'tipo': 'PEDIDO',
        'data': o.createdAt,
        'titulo':
            "PEDIDO #${o.id.split('-').last.substring(0, 5)}", // ADICIONADO
        'subtitulo':
            "Valor: R\$ ${o.totalAmount.toStringAsFixed(2)}", // ADICIONADO
        'item': o
      });
    }

    for (var a in _historicoAcessos) {
      listagem.add({
        'tipo': 'ACESSO',
        'data': DateTime.parse(
            a['dataHistorico'] ?? DateTime.now().toIso8601String()),
        'titulo':
            "ACESSO: ${a['nome']?.toString().toUpperCase() ?? 'N/A'}", // ADICIONADO
        'subtitulo': "Perfil: ${a['perfil'] ?? 'CLIENTE'}", // ADICIONADO
        'item': a
      });
    }

    listagem.sort(
        (a, b) => (b['data'] as DateTime).compareTo(a['data'] as DateTime));
    return listagem;
  }

  void finalizarCadastro(String email, String senha, String codigo) {
    final perfilDefinido = _perfilPorCodigo[codigo.trim()] ?? "CLIENTE";
    _usuariosAtivos[email.trim().toLowerCase()] = {
      "senha": senha,
      "perfil": perfilDefinido,
    };

    setSessao(email.trim().toLowerCase());
    _codigosConvite.remove(codigo.trim());
    _perfilPorCodigo.remove(codigo.trim());
    _salvarDadosNoDisco();
    _notificarStreams();
  }

  Map<String, dynamic> obterDadosDashboard() {
    final entregues =
        _orders.where((o) => o.status == OrderStatus.delivered).toList();

    double faturamentoTotal = 0;
    for (var o in entregues) {
      faturamentoTotal += o.totalAmount;
    }

    final agora = DateTime.now();
    double faturamentoHoje = 0;
    for (var o in entregues) {
      if (o.createdAt.day == agora.day && o.createdAt.month == agora.month) {
        faturamentoHoje += o.totalAmount;
      }
    }

    return {
      'faturamentoTotal': faturamentoTotal,
      'faturamentoHoje': faturamentoHoje,
      'qtdPedidos': _orders.length,
      'qtdAcessos': _historicoAcessos.length,
      'taxaConversao': _filaAnalise.isEmpty
          ? "100%"
          : "${((_historicoAcessos.length / (_filaAnalise.length + _historicoAcessos.length)) * 100).toStringAsFixed(0)}%",
    };
  }

  Future<void> resetarBancoCompleto() async {
    try {
      _orders.clear();
      _filaAnalise.clear();
      _enderecosUsuarios.clear();
      _notificacoesUsuarios.clear();
      _perfilPorCodigo = {};
      _codigosConvite = ["VIP2026"];
      _usuariosAtivos = {
        "teste1": {"senha": "123", "perfil": "ADMIN"},
        "teste2": {"senha": "123", "perfil": "VENDEDOR"},
        "teste3": {"senha": "123", "perfil": "CLIENTE"},
      };

      final file = await _getFile();
      if (await file.exists()) {
        await file.delete();
      }

      _notificarStreams();
      print("SISTEMA: Rollback executado.");
    } catch (e) {
      print("ERRO NO ROLLBACK: $e");
    }
  }

  void iniciarAnalisePedido(String orderId) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index].status = OrderStatus.waitingAdmin;
      _salvarDadosNoDisco();
      _notificarStreams();
    }
  }

  Map<String, dynamic> obterDadosCompletosUsuario(String userId) {
    final enderecos = _enderecosUsuarios[userId] ?? [];
    final totalPedidos = _orders.where((o) => o.userId == userId).length;
    final entregues = _orders
        .where((o) => o.userId == userId && o.status == OrderStatus.delivered)
        .length;

    return {
      'id': userId,
      'enderecos': enderecos,
      'estatisticas': {
        'total': totalPedidos,
        'entregues': entregues,
        'confiabilidade': totalPedidos == 0
            ? "Novo"
            : "${((entregues / totalPedidos) * 100).toStringAsFixed(0)}%",
      },
    };
  }

  Future<String> exportarBancoCompleto() async {
    final file = await _getFile();
    return await file.exists()
        ? await file.readAsString()
        : "Arquivo não encontrado.";
  }
}
