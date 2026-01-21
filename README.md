# TABACARIA DELIVERY - LOGISTICS & CONTROL CENTER

Este projeto é uma plataforma de delivery com foco em segurança e rastreabilidade, 
desenvolvida em Flutter com um backend simulado (MockService) de alta persistência.

## 🔄 FLUXO COMPLETO DO SISTEMA

O ecossistema é dividido em três perfis principais que interagem em um fluxo linear:

### 1. GATEKEEPING (CADASTRO E REGISTRO)
* **Solicitação:** O usuário preenche dados básicos (Nome, CPF, Email).
* **Análise Admin:** O administrador recebe a solicitação na aba 'Acessos'.
* **Convite:** O Admin gera um código VIP único (Ex: CONV-123) que é o único meio de criar uma conta real.
* **Registro:** O cliente usa o código para definir sua senha e liberar o acesso à loja.

### 2. LOGÍSTICA DE PEDIDOS (6 ESTÁGIOS)
O fluxo foi desenhado para ser complexo e seguro, garantindo que o produto só saia com pagamento e entregador validados:

1. **PENDING PIX (0):** Pedido criado, aguardando o cliente confirmar o envio do dinheiro.
2. **WAITING ADMIN (1):** Pagamento confirmado pelo cliente. O pedido aparece na 'OperationTab' do Admin para análise detalhada.
3. **WAITING SELLER (2):** Admin aprovou o pagamento na 'OrderAnalysisPage'. O pedido entra no radar dos entregadores.
4. **WAITING ADMIN DOC (3):** Um entregador aceitou o pedido. O status muda para 'Autorização de Saída' no painel Admin.
5. **IN TRANSIT (4):** O Admin autoriza a saída física do produto. O entregador inicia a rota.
6. **DELIVERED (5):** Ambos confirmam a entrega via app para finalizar e salvar no histórico.



## 🛠️ ARQUITETURA TÉCNICA

### PERSISTÊNCIA E SEGURANÇA DE DADOS
* **JSON Local:** Os dados são salvos em 'tabacaria_v2_data.json' via 'path_provider'.
* **Conversão Segura:** O sistema faz o parse forçado de 'String' para 'int' e 'double' para evitar crashes por corrupção de tipos no disco.
* **Rollback Automático:** Em ambiente de desenvolvimento, o sistema limpa o banco de dados a cada início para garantir testes em estado limpo.

### PAINÉIS DE CONTROLE
* **ADMIN PANEL:** Possui abas de Operação, Dashboard (Métricas) e Relatórios detalhados. Inclui o 'Database Inspector' para depuração.
* **SELLER DASHBOARD:** Painel logístico com radar de pedidos disponíveis e gestão de entregas ativas com timers de urgência.

## 🚀 COMO EXECUTAR PARA TESTES

1. Execute `flutter run`.
2. O sistema fará o rollback automático (Banco limpo).
3. **Credenciais Padrão:**
   - Admin: teste1 / 123
   - Entregador: teste2 / 123
   - Cliente: teste3 / 123
4. Use o botão **RESET TOTAL** na AppBar do Admin caso precise forçar uma limpeza sem reiniciar o app.

---
Documentação atualizada em: 21/01/2026