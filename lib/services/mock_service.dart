import 'dart:async';

class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;
  MockService._internal();

  final List<String> _emailsAutorizados = [
    "admin@bio.com",
    "entregador@bio.com",
  ];

  final List<Map<String, dynamic>> _filaAprovacao = [];

  final _filaStream = StreamController<List<Map<String, dynamic>>>.broadcast();
  Stream<List<Map<String, dynamic>>> get solicitacoesStream =>
      _filaStream.stream;

  bool validarLogin(String email) {
    return _emailsAutorizados.contains(email.trim().toLowerCase());
  }

  void solicitarAcesso({
    required String nome,
    required String email,
    required String tipo,
    required String dispositivoId,
  }) {
    _filaAprovacao.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'nome': nome,
      'email': email.trim().toLowerCase(),
      'tipo': tipo,
      'dispositivo': dispositivoId,
      'data': DateTime.now(),
    });

    _filaStream.add(List.from(_filaAprovacao));
  }

  void liberarAcesso(String email, String id) {
    final emailLimpo = email.trim().toLowerCase();

    if (!_emailsAutorizados.contains(emailLimpo)) {
      _emailsAutorizados.add(emailLimpo);
    }

    _filaAprovacao.removeWhere((item) => item['id'] == id);
    _filaStream.add(List.from(_filaAprovacao));
  }
}
