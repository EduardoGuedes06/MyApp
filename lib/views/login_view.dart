import 'package:flutter/material.dart';
import '../services/mock_service.dart';
import 'client/client_home.dart';
import 'seller/seller_dashboard.dart';
import 'admin/admin_panel.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _service = MockService();

  void _tentarLogar() {
    final email = _emailController.text.trim().toLowerCase();

    if (_service.validarLogin(email)) {
      Widget proximaTela;

      if (email == "admin@bio.com") {
        proximaTela = AdminPanel();
      } else if (email == "entregador@bio.com") {
        proximaTela = SellerDashboard();
      } else {
        proximaTela = ClientHome();
      }

      Navigator.push(context, MaterialPageRoute(builder: (_) => proximaTela));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Acesso Negado. Peça liberação ao Admin."),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 80,
              color: Color(0xFF10B981),
            ),
            const SizedBox(height: 20),
            const Text(
              "BioHearth",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: "E-mail de Acesso",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _tentarLogar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                ),
                child: const Text("ENTRAR NO SISTEMA"),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => _abrirModalSolicitacao(),
              child: const Text("Novo por aqui? Solicitar Acesso"),
            ),
          ],
        ),
      ),
    );
  }

  void _abrirModalSolicitacao() {
    final nameController = TextEditingController();
    final reqEmailController = TextEditingController();
    String tipoSelecionado = 'CLIENTE';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Solicitar Novo Registro"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Nome Completo"),
              ),
              TextField(
                controller: reqEmailController,
                decoration: const InputDecoration(
                  labelText: "E-mail para login",
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: tipoSelecionado,
                items: const [
                  DropdownMenuItem(
                    value: 'CLIENTE',
                    child: Text("Quero Comprar"),
                  ),
                  DropdownMenuItem(
                    value: 'VENDEDOR',
                    child: Text("Quero Vender"),
                  ),
                ],
                onChanged: (val) => tipoSelecionado = val!,
                decoration: const InputDecoration(labelText: "Perfil Desejado"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  reqEmailController.text.isNotEmpty) {
                // Enviando para o serviço com o ID do dispositivo mocado
                _service.solicitarAcesso(
                  nome: nameController.text,
                  email: reqEmailController.text,
                  tipo: tipoSelecionado,
                  dispositivoId: "DEV-${reqEmailController.text.hashCode}",
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Solicitação enviada! Aguarde aprovação."),
                  ),
                );
              }
            },
            child: const Text("Enviar Pedido"),
          ),
        ],
      ),
    );
  }
}
