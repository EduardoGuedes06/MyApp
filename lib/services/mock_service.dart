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

  // 1. DADOS EM MEMÓRIA (Estado Inicial)
  Map<String, Map<String, String>> _usuariosAtivos = {
    "teste1": {"senha": "123", "perfil": "ADMIN"},
    "teste2": {"senha": "123", "perfil": "VENDEDOR"},
  };

  List<String> _codigosConvite = ["VIP2026"];
  List<Map<String, dynamic>> _filaAnalise = [];
  List<Order> _orders = [];

  // STREAMS
  final _filaStream = StreamController<List<Map<String, dynamic>>>.broadcast();
  final _orderStream = StreamController<List<Order>>.broadcast();

  Stream<List<Map<String, dynamic>>> get solicitacoesStream =>
      _filaStream.stream;
  Stream<List<Order>> get ordersStream => _orderStream.stream;

  // --- PERSISTÊNCIA (LÓGICA DE ARQUIVO) ---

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
      print("SISTEMA: Dados persistidos com sucesso.");
    } catch (e) {
      print("SISTEMA ERRO: Falha ao salvar: $e");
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

        // Atualiza as telas que estão ouvindo
        _filaStream.add(List.from(_filaAnalise));
        print("SISTEMA: Dados carregados do armazenamento local.");
      }
    } catch (e) {
      print("SISTEMA: Iniciando com dados padrão (primeira execução).");
    }
  }

  // Adicione isso dentro da classe MockService
  void atualizarStreamAdmin() {
    // Isso força o envio dos dados da lista para a Stream
    _filaStream.add(List.from(_filaAnalise));
    print("SISTEMA: Stream de Admin atualizada manualmente.");
  }

  // --- MÉTODOS DE ACESSO ---

  String? obterPerfil(String login, String senha) {
    final loginLimpo = login.trim().toLowerCase();
    if (_usuariosAtivos.containsKey(loginLimpo)) {
      if (_usuariosAtivos[loginLimpo]!['senha'] == senha) {
        return _usuariosAtivos[loginLimpo]!['perfil'];
      }
    }
    return null;
  }

  bool validarCodigo(String codigo) => _codigosConvite.contains(codigo.trim());

  void finalizarCadastro(String email, String senha, String codigo) {
    final emailLimpo = email.trim().toLowerCase();
    _usuariosAtivos[emailLimpo] = {"senha": senha, "perfil": "CLIENTE"};
    _codigosConvite.remove(codigo.trim());
    _salvarDadosNoDisco();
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

  // --- MÉTODOS DE PEDIDOS (LOGÍSTICA) ---

  void placeOrder(Product product) {
    final newOrder = Order(
      id: "ORD-${DateTime.now().millisecondsSinceEpoch}",
      product: product,
      createdAt: DateTime.now(),
      status: OrderStatus.pending,
    );
    _orders.add(newOrder);
    _orderStream.add(List.from(_orders));
    // Pedidos geralmente não persistimos em protótipo, mas se quiser, pode adicionar aqui
  }

  void acceptOrder(String id) {
    final index = _orders.indexWhere((o) => o.id == id);
    if (index != -1) {
      _orders[index].status = OrderStatus.accepted;
      _orderStream.add(List.from(_orders));
    }
  }
}
