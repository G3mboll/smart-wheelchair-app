import 'package:flutter_test/flutter_test.dart';
import 'package:sanad_wheelchair_app/main.dart';
import 'package:sanad_wheelchair_app/models/wheelchair_state.dart';
import 'package:sanad_wheelchair_app/services/mock_wheelchair_controller.dart';
import 'package:sanad_wheelchair_app/services/voice_command_service.dart';

void main() {
  testWidgets('Renders all 4 tabs and toggles Arabic / English', (tester) async {
    await tester.pumpWidget(
      const SanadApp(
        startHeartbeat: false,
        enableRealSpeech: false,
        enableRealLocation: false,
      ),
    );

    // Starts in Arabic
    expect(find.text('سَنَد'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('التحكم'), findsOneWidget);
    expect(find.text('الحساسات'), findsOneWidget);
    expect(find.text('النظام'), findsOneWidget);

    // Switch to English
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('SANAD'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Control'), findsOneWidget);
    expect(find.text('Sensors'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);

    // Navigate to Control screen
    await tester.tap(find.text('Control'));
    await tester.pumpAndSettle();
    expect(find.text('EMERGENCY STOP'), findsOneWidget);

    // Navigate to Sensors screen
    await tester.tap(find.text('Sensors'));
    await tester.pumpAndSettle();
    expect(find.text('Top-Down Sensor Map'), findsOneWidget);

    // Navigate to System screen
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(find.text('Battery Status'), findsOneWidget);
  });

  test('MockWheelchairController enforces dead-man stop and USB disconnect safety', () {
    final controller = MockWheelchairController(
      startHeartbeat: false,
      enableRealSpeech: false,
    );
    addTearDown(controller.dispose);

    // Hold forward -> ACTIVE / FORWARD
    controller.startMove(MovementDirection.forward);
    expect(controller.state.status, SystemStatus.active);
    expect(controller.state.direction, MovementDirection.forward);
    expect(controller.state.lastCommand, 'FORWARD');

    // Release -> READY / STOP
    controller.releaseMove();
    expect(controller.state.status, SystemStatus.ready);
    expect(controller.state.direction, MovementDirection.stop);
    expect(controller.state.lastCommand, 'STOP');

    // Emergency STOP locks movement until resumed
    controller.triggerEmergencyStop();
    expect(controller.state.status, SystemStatus.stopped);
    controller.startMove(MovementDirection.forward);
    expect(controller.state.direction, MovementDirection.stop);

    // Resume allows movement again
    controller.resumeFromStop();
    expect(controller.state.status, SystemStatus.ready);
    controller.startMove(MovementDirection.left);
    expect(controller.state.direction, MovementDirection.left);

    // USB disconnect forces immediate STOP and ERROR status
    controller.setUsbConnected(false);
    expect(controller.state.usbConnected, isFalse);
    expect(controller.state.status, SystemStatus.error);
    expect(controller.state.direction, MovementDirection.stop);
    expect(controller.state.lastCommand, 'STOP');
  });

  test('Voice listening state toggles and simulated command works', () async {
    final controller = MockWheelchairController(
      startHeartbeat: false,
      enableRealSpeech: false,
    );
    addTearDown(controller.dispose);

    expect(controller.state.isVoiceListening, isFalse);
    await controller.toggleVoiceListening();
    expect(controller.state.isVoiceListening, isTrue);

    controller.simulateVoiceCommand(MovementDirection.right, 'يمين');
    expect(controller.state.isVoiceListening, isFalse);
    expect(controller.state.direction, MovementDirection.right);
    expect(controller.state.lastCommand, 'RIGHT');
  });

  test('parseVoiceCommand recognizes Arabic and English commands with STOP priority', () {
    expect(parseVoiceCommand('أمام'), MovementDirection.forward);
    expect(parseVoiceCommand('امام قدام'), MovementDirection.forward);
    expect(parseVoiceCommand('خلف'), MovementDirection.backward);
    expect(parseVoiceCommand('ارجع ورا'), MovementDirection.backward);
    expect(parseVoiceCommand('يمين'), MovementDirection.right);
    expect(parseVoiceCommand('شمال'), MovementDirection.left);
    expect(parseVoiceCommand('يسار'), MovementDirection.left);
    expect(parseVoiceCommand('قف'), MovementDirection.stop);
    expect(parseVoiceCommand('أمام قف'), MovementDirection.stop);
    expect(parseVoiceCommand('go forward'), MovementDirection.forward);
    expect(parseVoiceCommand('stop now'), MovementDirection.stop);
    expect(parseVoiceCommand('مرحبا'), isNull);
  });

  test('GPS location refresh updates coordinates and Maps URL', () async {
    final controller = MockWheelchairController(
      startHeartbeat: false,
      enableRealSpeech: false,
      enableRealLocation: false,
    );
    addTearDown(controller.dispose);

    expect(controller.state.location, isNull);
    await controller.refreshLocation();
    expect(controller.state.location, isNotNull);
    expect(controller.state.location!.googleMapsUrl, contains('maps.google.com'));
  });
}
