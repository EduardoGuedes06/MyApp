# -*- coding: utf-8 -*-

"""
TABACARIA DELIVERY - LOGISTICS & CONTROL CENTER v2.0.26
Documentation Serialized as Python Script
"""

README_CONTENT = """
# 🚬 TABACARIA DELIVERY - LOGISTICS & CONTROL CENTER

Plataforma de delivery de alta segurança desenvolvida em Flutter, focada em rastreabilidade de carga e controle de acesso rigoroso. O sistema utiliza um backend simulado (`MockService`) com persistência em tempo real e integração profunda com o ecossistema Android moderno.

## 🔄 MÁQUINA DE ESTADOS LOGÍSTICA (0-8)

O fluxo de pedidos segue uma máquina de estados linear e imutável, garantindo que nenhuma etapa de segurança seja ignorada:

* **[0] PENDING_PIX:** Pedido gerado. Aguardando confirmação manual de pagamento por parte do cliente.
* **[1] WAITING_ADMIN:** Pagamento sinalizado. O Admin realiza a triagem financeira e análise de risco.
* **[2] WAITING_SELLER:** Pedido liberado para a rede. Aparece no "Radar de Disponíveis" para os entregadores.
* **[3] WAITING_ADMIN_DOC:** Um entregador aceitou o pedido. Aguardando liberação documental/física na central.
* **[4] IN_TRANSIT:** Produto em rota. O entregador utiliza o **Slider Moped UI** para gerenciar a viagem.
* **[5] ARRIVED:** Entregador no local (detectado via GPS). O campo de **Código de Segurança** é desbloqueado.
* **[6] WAITING_CUSTOMER:** Código de 4 dígitos validado pelo entregador. Aguardando confirmação final do cliente no app.
* **[7] DELIVERED:** Ciclo encerrado com sucesso. Pedido movido para os relatórios financeiros e histórico.
* **[8] REJECTED:** Pedido cancelado ou falha na validação. Carga deve retornar imediatamente à central.

## 🛠️ ARQUITETURA TÉCNICA ENRIQUECIDA

### 📱 INTEGRAÇÃO ANDROID OS (JANEIRO 2026)
* **SDK Target 36 (Android 16):** App compilado com as ferramentas mais recentes para garantir permissões granulares.
* **Core Library Desugaring:** Implementação de APIs de tempo do Java 8+ via `desugar_jdk_libs:2.0.4`, garantindo estabilidade em dispositivos legados (API 21+).
* **Native Notifications:** Sistema de alertas instantâneos via `flutter_local_notifications` v17, disparando banners de status para todos os perfis.
* **GPS Telemetry:** Integração com `geolocator` para injeção automática de coordenadas `Latitude/Longitude` no metadado do endereço do cliente.

### 💾 PERSISTÊNCIA E SEGURANÇA
* **Local JSON Engine:** Todos os estados, notificações e usuários são persistidos em `tabacaria_v2_data.json` via `path_provider`.
* **Type-Safe Casting:** Conversão forçada de tipos no parser para evitar corrupção de dados durante a serialização do histórico de pedidos.

## 👥 PERFIS E FUNCIONALIDADES

### 👑 ADMINISTRADOR
- **Gatekeeping VIP:** Geração de convites únicos baseados em Milliseconds Epoch para novos usuários.
- **Database Inspector:** Monitoramento bruto do banco JSON para auditoria.
- **Logistics Control:** Autorização física de saída de carga (Status 3 -> 4).

### 🏍️ ENTREGADOR (VENDEDOR)
- **Logistics Hub:** Dashboard com radar de pedidos e gestão de entregas ativas.
- **Performance Reports:** Aba de relatórios com resumo financeiro (Ganhos Totais) e visualização de recibos concluídos.
- **Security Validation:** Validação obrigatória de Token de segurança com limite de 3 tentativas antes do bloqueio/rejeição.

### 👤 CLIENTE
- **Cadastro Restrito:** Registro permitido apenas via código VIP.
- **Timeline:** Acompanhamento em tempo real da mudança de status (0-8).

## 🚀 AMBIENTE DE TESTE

1. **Rollback Automático:** O sistema executa um `resetarBancoCompleto()` a cada inicialização para garantir um estado de teste limpo.
2. **Credenciais de Acesso (Login / Senha):**
    - Admin: `teste1` / `123`
    - Entregador: `teste2` / `123`
    - Cliente: `teste3` / `123`

---
*Documentação técnica atualizada em: 22/01/2026*
"""

if __name__ == "__main__":
    print(README_CONTENT)