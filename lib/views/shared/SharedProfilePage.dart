import 'package:flutter/material.dart';
import '../../services/mock_service.dart';
import '../client/addresses_view.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);
    const Color surfaceDark = Color(0xFF1E1E1E);

    return ListView(
      padding: const EdgeInsets.only(bottom: 50),
      children: [
        // Cabeçalho do Perfil Dinâmico
        Container(
          color: surfaceDark,
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: primaryGold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 30, color: Colors.black),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Olá, ${service.usuarioLogadoId ?? 'Cliente'}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: primaryGold, size: 14),
                        const SizedBox(width: 4),
                        const Text(
                          "Fidelidade Gold",
                          style: TextStyle(color: primaryGold, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Menu Opções
        _buildSectionTitle("MINHA CONTA"),
        _buildMenuOption(context, Icons.person_outline, "Dados da conta", null),
        _buildMenuOption(context, Icons.payment, "Pagamentos", null),

        // OPÇÃO ENDEREÇOS AGORA FUNCIONA
        _buildMenuOption(
          context,
          Icons.location_on_outlined,
          "Endereços",
          const AddressesView(),
        ),

        _buildMenuOption(context, Icons.star_border, "Fidelidade", null),

        _buildSectionTitle("OUTROS"),
        _buildMenuOption(context, Icons.help_outline, "Ajuda", null),
        _buildMenuOption(
          context,
          Icons.settings_outlined,
          "Configurações",
          null,
        ),
        _buildMenuOption(context, Icons.security, "Segurança", null),

        const SizedBox(height: 30),
        ListTile(
          onTap: () {
            service.setSessao(""); // Limpa sessão
            Navigator.pushReplacementNamed(context, '/');
          },
          leading: const Icon(Icons.logout, color: Colors.redAccent),
          title: const Text(
            "Sair da Conta",
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuOption(
    BuildContext context,
    IconData icon,
    String title,
    Widget? targetPage,
  ) {
    return ListTile(
      onTap: () {
        if (targetPage != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => targetPage),
          );
        }
      },
      leading: Icon(icon, color: Colors.white70, size: 22),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Colors.white24,
        size: 16,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      dense: true,
    );
  }
}
