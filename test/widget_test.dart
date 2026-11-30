import 'package:flutter_test/flutter_test.dart';
import 'package:radar_assinaturas/main.dart';
import 'package:radar_assinaturas/services/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Dashboard carrega saudação Radar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController();
    await controller.init();

    await tester.pumpWidget(RadarAssinaturasApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.textContaining('Olá,'), findsOneWidget);
    expect(find.text('TOTAL MENSAL'), findsOneWidget);
  });
}
