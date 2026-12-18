import 'package:flutter/material.dart';

enum AppLanguage { ar, en }

/// Lightweight bilingual strings (Arabic + English) with zero external packages.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isArabic => language == AppLanguage.ar;
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String t(String ar, String en) => isArabic ? ar : en;

  // App header & navigation
  String get appName => t('سَنَد', 'SANAD');
  String get appSubtitle =>
      t('الكرسي المتحرك الذكي', 'Smart Assistive Wheelchair');
  String get langToggleLabel => isArabic ? 'EN' : 'عربي';

  String get navDashboard => t('الرئيسية', 'Dashboard');
  String get navControl => t('التحكم', 'Control');
  String get navSensors => t('الحساسات', 'Sensors');
  String get navSystem => t('النظام', 'System');

  // Banners & status
  String get mockModeBadge =>
      t('وضع تجريبي (Mock) — فعّل Wi-Fi من شاشة النظام للربط بالكرسي',
          'MOCK MODE — Switch to Wi-Fi in System screen to connect ESP32');
  String get wifiConnectedBadge =>
      t('متصل بالكرسي عبر Wi-Fi (ESP32)', 'Connected to SANAD via Wi-Fi (ESP32)');
  String get bannerUsbDisconnected => t(
        'غير متصل بالكرسي (Wi-Fi) — الحركة متوقفة تلقائيًا للأمان',
        'Wheelchair Disconnected — Movement locked for safety',
      );
  String get bannerEmergencyStopped => t(
        'إيقاف طوارئ نشط — اضغط «استئناف» للمتابعة',
        'Emergency STOP active — Tap Resume when safe',
      );
  String get bannerObstacleDetected => t(
        'تم رصد عائق قريب — الأمان داخل المتحكم يوقف الحركة',
        'Obstacle Detected — Controller safety stops movement',
      );
  String get bannerLowBattery => t(
        'تحذير: البطارية منخفضة، يُنصح بالشحن قريبًا',
        'Warning: Low battery, please recharge soon',
      );

  // System states
  String get statusReady => t('جاهز', 'READY');
  String get statusActive => t('قيد الحركة', 'ACTIVE');
  String get statusStopped => t('متوقف', 'STOPPED');
  String get statusError => t('خطأ', 'ERROR');

  // Directions
  String get dirStop => t('توقف', 'STOP');
  String get dirForward => t('أمام', 'FORWARD');
  String get dirBackward => t('خلف', 'BACKWARD');
  String get dirLeft => t('يسار', 'LEFT');
  String get dirRight => t('يمين', 'RIGHT');

  // Dashboard
  String get usbConnection => t('اتصال الكرسي (Wi-Fi)', 'ESP32 Wi-Fi Link');
  String get batteryNotAvailable => t('غير متاح (بدون حساس جهد)', 'N/A (No voltage sensor)');
  String get connected => t('متصل', 'Connected');
  String get disconnected => t('غير متصل', 'Disconnected');
  String get systemStatus => t('حالة النظام', 'System Status');
  String get battery => t('البطارية', 'Battery');
  String get currentMovement => t('الحركة الحالية', 'Current Movement');
  String get fixedSpeedTitle => t('السرعة', 'Speed Mode');
  String get fixedSpeedValue => t('ثابتة آمنة (بدون مستويات)', 'Fixed Safe Speed');
  String get sensorsOverview => t('ملخص حساسات العوائق', 'Obstacle Sensors');
  String get closestObstacle => t('أقرب مسافة', 'Closest Reading');
  String get safeClear => t('المسار آمن', 'Path Clear');
  String get cautionNear => t('عائق قريب', 'Object Near');
  String get dangerObstacle => t('عائق — توقف', 'Obstacle Detected');
  String get quickEmergencyStop => t('إيقاف طوارئ STOP', 'EMERGENCY STOP');

  // Location (GPS)
  String get locationTitle => t('موقع الكرسي (GPS)', 'Wheelchair Location (GPS)');
  String get locationNotFetched => t(
        'اضغط «تحديث الموقع» لتحديد مكان الكرسي عبر GPS الموبايل',
        'Tap Refresh GPS to locate the wheelchair via phone GPS',
      );
  String get locationLoading => t('جاري تحديد الموقع...', 'Locating via GPS...');
  String get locationRefresh => t('تحديث الموقع', 'Refresh GPS');
  String get locationCopyLink => t('نسخ رابط الخريطة', 'Copy Maps Link');
  String get locationCopiedSnack => t(
        'تم نسخ رابط الموقع على خرائط جوجل',
        'Google Maps location link copied',
      );
  String get locationAccuracy => t('الدقة', 'Accuracy');

  // Control screen
  String get holdToMoveHint => t(
        'اضغط باستمرار للتحرك — رفع الإصبع يوقف الكرسي فورًا',
        'Hold to move — Releasing stops the wheelchair immediately',
      );
  String get stopButtonLabel => t('إيقاف فوري  STOP', 'EMERGENCY STOP');
  String get resumeLabel => t('استئناف التشغيل', 'Resume Ready');
  String get voiceControlTitle => t('التحكم الصوتي (الميكروفون)', 'Voice Control (Microphone)');
  String get voiceTapToListen => t('اضغط للاستماع لأمر صوتي', 'Tap to listen for a voice command');
  String get voiceListening => t('جاري الاستماع... قل: أمام / خلف / يمين / يسار / قف',
      'Listening... Say: Forward / Backward / Left / Right / Stop');
  String get voiceStopListening => t('إيقاف الاستماع', 'Stop Listening');
  String get voiceSimulateHint => t('محاكاة أمر صوتي (Mock):', 'Simulate voice command (Mock):');
  String get lastCommandLabel => t('آخر أمر بروتوكول (مسودة)', 'Last Protocol TX (Draft)');

  // Sensors screen
  String get sensorsTitle => t('خريطة الحساسات العلوية', 'Top-Down Sensor Map');
  String get sensorsSubtitle => t(
        '3 حساسات Ultrasonic (أمام / يمين / يسار) — المسافات بالسنتيمتر (بيانات تجريبية)',
        '3 Ultrasonic Sensors (Front / Right / Left) — Distances in cm (Mock)',
      );
  String get front => t('أمام', 'Front');
  String get rear => t('خلف', 'Rear');
  String get left => t('يسار', 'Left');
  String get right => t('يمين', 'Right');
  String get legendSafe => t('آمن (≥80 سم)', 'Safe (≥80 cm)');
  String get legendNear => t('قريب (40–79 سم)', 'Near (40–79 cm)');
  String get legendDanger => t('عائق (<40 سم)', 'Obstacle (<40 cm)');
  String get mockScenarios => t('سيناريوهات محاكاة (Mock)', 'Mock Scenarios');
  String get scenarioSafe => t('مسار آمن', 'All Clear');
  String get scenarioFrontObstacle => t('عائق أمامي', 'Front Obstacle');
  String get scenarioNarrow => t('ممر ضيق', 'Narrow Path');

  // System screen
  String get batteryStatusTitle => t('حالة البطارية', 'Battery Status');
  String get batteryHealthy => t('ممتازة', 'Healthy');
  String get batteryMedium => t('متوسطة', 'Moderate');
  String get batteryLow => t('منخفضة', 'Low');
  String get hardwareStatusTitle => t('إعداد اتصال Wi-Fi (ESP32)', 'ESP32 Wi-Fi Connection');
  String get connectionModeLabel => t('وضع التشغيل', 'Connection Mode');
  String get modeMockLabel => t('تجريبي (Mock)', 'Mock Mode');
  String get modeWifiLabel => t('واي فاي (ESP32)', 'Wi-Fi (ESP32)');
  String get esp32IpLabel => t('عنوان IP للـ ESP32', 'ESP32 IP Address');
  String get testWifiButton => t('اتصال / فحص Wi-Fi', 'Connect / Test Wi-Fi');
  String get wifiConnectingTitle =>
      t('جاري الاتصال بالكرسي عبر Wi-Fi...', 'Connecting to SANAD over Wi-Fi...');
  String get wifiConnectingHint => t(
        'انتظر لحظات — تأكد إن موبايلك متصل بشبكة SANAD-Wheelchair وبيانات الهاتف (4G) مقفولة',
        'Please wait — ensure phone is on SANAD-Wheelchair Wi-Fi with Mobile Data off',
      );
  String get simulateUsbToggle => t('محاكاة حالة الاتصال (Mock)', 'Simulate Connection (Mock)');
  String get controllerLabel => t('المتحكم', 'Controller');
  String get controllerValue => t('ESP32 (MicroPython / Wi-Fi)', 'ESP32 (MicroPython / Wi-Fi)');
  String get heartbeatLabel => t('نبضة الأمان (Heartbeat)', 'Safety Heartbeat');
  String get heartbeatActive => t('PING كل 500ms (نشط)', 'PING every 500ms (Active)');
  String get heartbeatInactive => t('متوقف (غير متصل)', 'Paused (Disconnected)');
  String get joystickLabel => t('الجويستيك الفيزيائي', 'Physical Joystick');
  String get joystickValue => t('موجود على الكرسي', 'Present on wheelchair');
  String get physicalEstopLabel => t('زر الطوارئ الفيزيائي', 'Physical E-Stop');
  String get physicalEstopValue => t('قيد الإضافة على الكرسي', 'Planned on chassis');
  String get recentAlertsTitle => t('سجل التنبيهات والأوامر', 'Recent Alerts & Log');
  String get clearLog => t('مسح السجل', 'Clear');
  String get emptyLog => t('لا توجد تنبيهات مسجلة بعد', 'No alerts logged yet');
}
