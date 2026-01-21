import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app/views/login_view.dart';

void main() {
  testWidgets('Protótipo: Teste de carregamento inicial', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginView()));
    expect(find.text('BioHearth'), findsOneWidget);
    expect(find.text('ENTRAR NO SISTEMA'), findsOneWidget);
    expect(find.text('Novo por aqui? Solicitar Acesso'), findsOneWidget);
  });
}
