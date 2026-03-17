# Geofence Test App

تطبيق بسيط لاختبار **flutter_background_geolocation** في حالة الـ **terminated** (التطبيق مقفول بالكامل) على iOS و Android.

## الهدف

- نفس إعدادات الـ plugin المستخدمة في AicTime.
- بدل أي API أو Firebase: أي حدث (دخول/خروج geofence، location، provider change) يظهر **إشعار فقط**.
- صفحة واحدة: إدخال **Latitude**, **Longitude**, **Radius** ثم تشغيل التتبع واختبار إذا الـ geofence شغال ولا لأ.

## الاستخدام

1. شغّل التطبيق: `flutter run` من مجلد `geofence_test_app`.
2. ادخل إحداثيات المركز ونصف القطر (بالمتر)، مثلاً:
   - Lat: `30.058539`
   - Lng: `31.345868`
   - Radius: `200`
3. اضغط **حفظ وتشغيل**.
4. اعطي التطبيق صلاحية الموقع **دائماً** (Always).
5. اختبر:
   - والتطبيق مفتوح: تحرك داخل/خارج الدائرة → يفترض يظهر إشعار.
   - **اقفل التطبيق من الـ app switcher (terminated)** ثم تحرك داخل/خارج الدائرة → إذا ظهر إشعار يبقى الـ headless شغال في الـ terminated state.

## ملاحظات

- **الترخيص (License):** الـ Android/iOS license الحالي مربوط بـ `com.aictec.aictime`. لو التطبيق بيتعمل بـ bundle id مختلف (مثلاً `com.aictec.geofence_test_app`) والترخيص مش شغال، غيّر الـ applicationId في Android و Bundle Identifier في Xcode إلى `com.aictec.aictime` عشان تستخدم نفس الترخيص، أو استخدم ترخيص تاني للـ test app.
- الـ **headless task** بيتنفذ لما التطبيق terminated ويستقبل حدث geofence/location/provider → بيعمل فقط `NotificationHelper.show(...)` بدون أي API أو تخزين معقد.

## البنية

- `lib/geofence_config.dart` — إعدادات الـ plugin (مطابقة تقريباً لـ AicTime).
- `lib/headless_task.dart` — الـ headless callback: إشعارات فقط.
- `lib/notification_helper.dart` — عرض الإشعارات (foreground + headless).
- `lib/screens/setup_screen.dart` — واجهة إدخال lat/lng/radius وتشغيل/إيقاف.
