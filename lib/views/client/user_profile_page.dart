import 'package:flutter/material.dart';

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGold = Color(0xFFD4AF37);
    const Color surfaceDark = Color(0xFF1E1E1E);

    return ListView(
      padding: const EdgeInsets.only(bottom: 50),
      children: [
        // Cabeçalho do Perfil
        Container(
          color: surfaceDark,
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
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
                    const Text(
                      "Olá, Cliente VIP",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, color: primaryGold, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          "Fidelidade Gold",
                          style: TextStyle(color: primaryGold, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Menu Opções
        _buildSectionTitle("MINHA CONTA"),
        _buildMenuOption(Icons.person_outline, "Dados da conta"),
        _buildMenuOption(Icons.payment, "Pagamentos"),
        _buildMenuOption(Icons.location_on_outlined, "Endereços"),
        _buildMenuOption(Icons.star_border, "Fidelidade"),

        _buildSectionTitle("OUTROS"),
        _buildMenuOption(Icons.help_outline, "Ajuda"),
        _buildMenuOption(Icons.settings_outlined, "Configurações"),
        _buildMenuOption(Icons.bug_report_outlined, "Participar do Beta"),
        _buildMenuOption(Icons.security, "Segurança"),

        const SizedBox(height: 30),
        ListTile(
          onTap: () => Navigator.pushReplacementNamed(context, '/'),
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
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildMenuOption(IconData icon, String title) {
    return ListTile(
      onTap: () {},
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
