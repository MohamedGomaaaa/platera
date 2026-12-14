# تقرير التدقيق المعماري والأمني لإعادة التسمية والنسخ (White-Label Audit Report)

---

## 1. ملخص تنفيذي والحكم النهائي (Executive Verdict)

- **الحكم النهائي:** **نعم، يمكنك استخراج عدة نسخ مستقلة (White-Label) من هذا التطبيق وتغيير اللوجو والاسم والـ Bundle ID / Package Name والـ Keystore والـ API/Firebase بدون أي قيود ترخيص أو مفاتيح شراء داخل التطبيق، وذلك بعد تنفيذ خطوات التنظيف وإعادة التهيئة الموضحة في هذا التقرير.**
- **مستوى الخطورة (Risk Level):** `Requires Cleanup` (آمن من ناحية القيود البرمجية للناشر، لكنه يحتاج لتنظيف إعدادات الـ Demo والروابط والـ Firebase وإعدادات الإطلاق على Android و iOS).

### لماذا `Requires Cleanup` وليس `Safe` مباشرة؟
1. التطبيق خالٍ تماماً من أي `purchase_code` أو `license` check أو anti-tampering أو kill-switch برمجي.
2. لكنه ما زال مربوطاً بإعدادات الـ Demo الخاصة بالمطور الأصلي (ViserLab):
   - رابط الـ API يشير إلى `https://script.viserlab.com/visergold` في `lib/core/utils/url_container.dart:2`.
   - إعدادات Firebase مربوطة بمشروع `vise-8d6d7` و `dev.vlab.gold` في `android/app/google-services.json` و `lib/firebase_options.dart`.
   - إعدادات الـ Release Signing على Android ما زالت تستخدم `signingConfigs.debug`، وملف `ios/Runner/GoogleService-Info.plist` غير موجود، وبعض أذونات iOS في `Info.plist` غير مضافة.
   - يوجد تعطيل عام للتحقق من شهادات SSL في `lib/main.dart:38,42-47` و `lib/view/screens/web_view_screen.dart:64-66` يجب إزالته قبل النشر الإنتاجي.

---

## 2. فهم بنية التطبيق (App Overview & Architecture)

| البند | التفاصيل الموثقة من الكود |
|---|---|
| **اسم المشروع في `pubspec.yaml`** | `viser_gold` (`pubspec.yaml:1`) - Online Gold Trading Platform mobile Application (`1.0.0+1`) |
| **إصدار Flutter / Dart** | تم التحقق عبر `flutter --version`: `Flutter 3.50.2` (stable) / `Dart 3.14.2`، وفي `pubspec.yaml:7`: `sdk: ">=3.5.0 <4.0.0"` |
| **إدارة الحالة والتوجيه (State Management & Routing)** | `GetX` (`get: ^4.6.6` في `pubspec.yaml:28`) عبر `GetMaterialApp` في `lib/main.dart:61` و `RouteHelper` في `lib/core/route/route.dart` |
| **حقن الاعتماديات (DI)** | `lib/core/di_service/di_services.dart:9-25` باستخدام `Get.lazyPut` و `SharedPreferences` |
| **الـ Flavors** | **لا يوجد Flavors** حالياً لا في Android (`android/app/build.gradle` يحتوي فقط على `main`/`debug`/`profile`) ولا في iOS (`ios/Runner.xcodeproj/project.pbxproj` يحتوي فقط على `Debug`/`Release`/`Profile`) |
| **المكتبات المحلية** | لا توجد `path` أو `git` dependencies في `pubspec.yaml`، لكن يوجد package مدمج يدوياً داخل `lib/view/packages/signin_with_linkdin/` |

### هيكل المجلدات الرئيسي (`lib/`)
- `lib/core/`: الإعدادات الأساسية (`di_service/`, `helper/`, `route/`, `utils/` مثل `url_container.dart`, `my_color.dart`, `my_images.dart`, `my_strings.dart`).
- `lib/data/`: طبقة البيانات (`controller/`, `model/`, `repo/`, `services/` مثل `api_service.dart`, `push_notification_service.dart`, `download_service.dart`).
- `lib/view/`: واجهات المستخدم (`components/`, `packages/`, `screens/` وتشمل: `auth`, `buy_screens`, `sell_screens`, `deposit`, `withdraw`, `gift_screen`, `redeem`, `my_qr`, `support`, `dashboard`).
- `lib/environment.dart` و `lib/firebase_options.dart` و `lib/main.dart`.

---

## 3. نتائج فحص الـ Purchase Key والـ License والقيود الخفية

تم فحص كامل المجلدات (`lib/` و `android/` و `ios/`) بحثاً عن الكلمات المفتاحية:
`purchase_code`, `purchase_key`, `license`, `envato`, `codecanyon`, `activation`, `serial`, `client_key`, `viser`, `vlab`, `kill`, `verify_purchase`, `tamper`, `get_signatures`, `sha1`, `sha256`, `pinning`, `base64`, `utf8.decode`.

### النتائج الموثقة:
1. **فحص الترخيص ومفتاح الشراء (Purchase Key / License):**
   - **لا يوجد أي أثر** لأي تحقق من `purchase_code` أو `envato` أو `codecanyon` أو `license` أو تفعيل عن بعد في أي ملف Dart أو Kotlin أو Swift.
   - شاشة البداية (`lib/view/screens/splash_screen.dart:24-26` و `lib/data/controller/splash/splash_controller.dart:21-71`) تتصل فقط بـ Backend التطبيق نفسه (`onboarding`, `language/`, `general-setting`) ولا تتصل بأي سيرفر ترخيص خارجي.
2. **التشفير أو الاتصال الخفي (Obfuscated URLs / Base64):**
   - لا توجد أي روابط مشفرة بـ Base64 أو Hex أو XOR في `lib/`.
3. **حماية التعديل وفحص التوقيع (Anti-Tamper / Signature / Package Name Lock):**
   - `android/app/src/main/kotlin/dev/vlab/gold/MainActivity.kt:1-5` فارغ تماماً (`class MainActivity: FlutterActivity()`).
   - `ios/Runner/AppDelegate.swift:1-13` قياسي تماماً ولا يحتوي على أي فحوصات.
   - لا يوجد أي استخدام لـ `PackageManager.GET_SIGNATURES` أو `PackageInfo` للتحقق من الـ Bundle ID أو شهادة التوقيع في `lib/`.
4. **ملاحظة أمنية مهمة (SSL Bypass):**
   - التطبيق لا يستخدم SSL Pinning، بل على العكس يقوم بتعطيل التحقق من شهادات SSL عالمياً:
     ```dart
     // lib/main.dart:38, 42-47
     HttpOverrides.global = MyHttpOverrides();
     ...
     badCertificateCallback = (X509Certificate cert, String host, int port) => true;
     ```
     وكذلك داخل الـ WebView في `lib/view/screens/web_view_screen.dart:64-66`:
     ```dart
     onReceivedServerTrustAuthRequest: (controller, challenge) async {
       return ServerTrustAuthResponse(action: ServerTrustAuthResponseAction.PROCEED);
     },
     ```
     *توصية:* يُنصح بحذف `MyHttpOverrides` وتعديل `onReceivedServerTrustAuthRequest` قبل الرفع على المتاجر (Google Play / App Store) لتجنب رفض المراجعة الأمنية.

---

## 4. تحليل إمكانية التعديل (Logo - Name - Bundle ID - Keystore)

### أ. اللوجو والأصول البصرية (Logo & Assets)
- **الحالة:** جميع الصور والأيقونات محلية داخل `assets/` وليست مقفلة على سيرفر المطور.
- **أماكن التعديل المطلوبة:**
  - `assets/images/logo/appLogo.png` (المُعرّف في `lib/core/utils/my_images.dart:2` والمستخدم في `lib/view/screens/splash_screen.dart:46`).
  - أيقونات Android في `android/app/src/main/res/mipmap-*/ic_launcher.png` (أو توليدها عبر `flutter_launcher_icons`).
  - أيقونات وشاشة الإطلاق لـ iOS في `ios/Runner/Assets.xcassets/AppIcon.appiconset/` و `LaunchImage.imageset/` و `LaunchScreen.storyboard`.
  - ألوان الهوية البصرية في `lib/core/utils/my_color.dart:5-19` (`primaryColor = Color(0xffEAAE06)`).
  - *ملاحظة:* صور الـ Onboarding تُجلب ديناميكياً من الـ Backend الخاص بك عبر `UrlContainer.onboardImageUrl` (`lib/core/utils/url_container.dart:95`).

### ب. اسم التطبيق (App Name)
- **الحالة:** يمكن تغييره بحرية كاملة دون كسر أي وظيفة.
- **أماكن التعديل المطلوبة:**
  1. `lib/environment.dart:3`: `static const String appName = 'Viser Gold';` (يُستخدم في `MaterialApp.title` و `MyStrings.appName` وأسماء الملفات المحمّلة في `lib/data/services/download_service.dart:59`).
  2. `android/app/src/main/AndroidManifest.xml:11`: `android:label="Viser Gold"`.
  3. `ios/Runner/Info.plist:8` (`CFBundleDisplayName`) و `ios/Runner/Info.plist:16` (`CFBundleName`).

### ج. الـ Bundle ID / Package Name
- **الحالة:** غير مقفل برمجياً؛ القيمة الحالية `dev.vlab.gold` موجودة فقط في ملفات التعريف والإعدادات القياسية.
- **كل الملفات التي يجب تعديلها عند تغييره:**
  1. **Android Gradle:** `android/app/build.gradle:27` (`namespace "dev.vlab.gold"`) و `android/app/build.gradle:46` (`applicationId "dev.vlab.gold"`).
  2. **Android Kotlin MainActivity:** نقل الملف وتغيير الـ `package` في `android/app/src/main/kotlin/dev/vlab/gold/MainActivity.kt:1` ليطابق المسار الجديد.
  3. **Android Firebase:** استبدال `android/app/google-services.json` (`package_name` في السطر `12`).
  4. **iOS Xcode Project:** تحديث `PRODUCT_BUNDLE_IDENTIFIER` في `ios/Runner.xcodeproj/project.pbxproj` في الأسطر `371`, `550`, `572` (لـ `Runner`) و `387`, `404`, `419` (لـ `RunnerTests`).
  5. **Dart Firebase Options:** تحديث `lib/firebase_options.dart:23-38` و `firebase.json` عبر `flutterfire configure`.
  6. **اسم الباكدج الداخلي في Dart (اختياري):** `pubspec.yaml:1` (`name: viser_gold`) يظهر في الـ imports فقط؛ تغييره ليس إلزامياً تقنياً ولكنه يفضّل لتنظيف الكود.
  7. **Deep Links / URL Schemes:** لا توجد حالياً أي Deep Links في `AndroidManifest.xml` أو `Info.plist`.

### د. الـ Keystore والتوقيع (Keystore & Signing)
- **الحالة:** المشروع لا يعتمد على Keystore خاص بالمطور الأصلي.
  - في `android/app/build.gradle:53-59`، الـ `release` buildType يستخدم مؤقتاً `signingConfig signingConfigs.debug` ولا يوجد `android/key.properties`.
  - في `ios/Runner.xcodeproj/project.pbxproj`، لا يوجد `DEVELOPMENT_TEAM` أو `PROVISIONING_PROFILE` محدد للـ `Runner` target.
- **الخدمات التي تحتاج بصمة الـ Keystore الجديدة (SHA-1 / SHA-256):**
  - **Firebase** (مطلوب خصوصاً لـ Google Sign-In و Dynamic Links / App Check إن فُعّلت مستقبلاً) — يجب إضافة SHA-1 و SHA-256 في Firebase Console.
  - **Google Cloud Console (OAuth 2.0 Client ID):** لكي يعمل `google_sign_in` على Android في كل نسخة جديدة، يجب إنشاء OAuth Android Client لكل Package Name + SHA-1 جديد.

---

## 5. الخدمات الخارجية والـ APIs (Third-Party & Backend Dependencies)

| الخدمة / الـ SDK | مكان الإعدادات والمفاتيح في الكود | التصنيف | ملاحظات مهمة للاستبدال |
|---|---|---|---|
| **Backend API (ViserGold Laravel)** | `lib/core/utils/url_container.dart:2-3` (`domainUrl = 'https://script.viserlab.com/visergold'`)، و `lib/view/screens/web_view_screen.dart:51,54` | **Replaceable** | يشير حالياً لديمو ViserLab؛ يجب تغييره لدومين الـ Backend الخاص بك لكل نسخة. |
| **Firebase (Core, Messaging, Analytics)** | `lib/firebase_options.dart:23-38`, `firebase.json`, `android/app/google-services.json` (`project_id: vise-8d6d7`) | **Replaceable** | ملف `ios/Runner/GoogleService-Info.plist` مفقود حالياً؛ أعد التوليد لكل نسخة عبر `flutterfire configure`. |
| **Google Sign-In** | `lib/data/controller/auth/social_auth_controller.dart:22-45` + إعدادات Firebase / Google Cloud | **Replaceable** | يحتاج SHA-1 + `google-services.json` لـ Android، و `CFBundleURLTypes` (`REVERSED_CLIENT_ID`) في `ios/Runner/Info.plist` لـ iOS. |
| **Sign in with Apple** | `lib/data/controller/auth/social_auth_controller.dart:48-69` | **Replaceable** | يحتاج تفعيل Capability "Sign in with Apple" وإنشاء `Runner.entitlements` في Xcode لحسابك. |
| **Sign in with LinkedIn** | `lib/data/controller/auth/social_auth_controller.dart:72-105` + `lib/view/packages/signin_with_linkdin/` | **Replaceable** | يقرأ `clientId` و `clientSecret` و `redirectUrl` ديناميكياً من الـ Backend (`/api/general-setting` في `api_service.dart:229-257`). |
| **بوابات الدفع (WebView)** | `lib/view/screens/web_view_screen.dart:40-72` | **Replaceable** | الدفع يتم عبر WebView لروابط يولدها الـ Backend الخاص بك، ومرتبط بـ `UrlContainer.domainUrl`. |
| **Google reCAPTCHA** | `android/app/build.gradle:67` (`com.google.android.recaptcha:recaptcha:18.4.0`) | **Replaceable** | اعتمادية مكتبة قياسية في Gradle، تُدار عبر Firebase/Backend إن استُخدمت. |
| **Country Flags CDN** | `lib/core/utils/url_container.dart:86` (`https://flagpedia.net/data/flags/h24/{countryCode}.webp`) | **Replaceable** | خدمة عامة مجانية لعرض أعلام الدول؛ لا تحتاج مفاتيح. |
| **روابط تجريبية في شاشة المعاينة** | `lib/view/screens/components_preview/components_preview_screen.dart:95,128,331` | **Cleanup** | روابط Figma/Freepik في شاشة معاينة مكونات غير مستخدمة؛ يفضل إزالتها أو عدم تضمينها. |

### فحص الـ Remote Control / Kill Switches
- لا يوجد أي Kill Switch أو Forced Update موجه لسيرفر المطور الأصلي (`viserlab.com`).
- نموذج `GeneralSetting` في `lib/data/model/general_setting/general_setting_response_model.dart:82,90-91` يحتوي فقط على حقول (`maintenanceMode`, `availableVersion`, `systemCustomized`) القادمة من الـ Backend الخاص بك، ولم يُربط بها أي منطق إغلاق إجباري في كود Flutter حالياً.

---

## 6. خطة عمل خطوة بخطوة لإخراج نسخة جديدة (White-Label Checklist)

اتبع هذه الخطوات بالترتيب لإخراج أي نسخة جديدة مستقلة على Android و iOS:

### المرحلة 1: تعديل الهوية والـ Backend في Dart
1. **[ ] تحديث رابط السيرفر:** غيّر `domainUrl` في `lib/core/utils/url_container.dart:2` إلى دومين الـ Backend الخاص بالنسخة الجديدة.
2. **[ ] تحديث اسم التطبيق والإعدادات الافتراضية:** عدّل `appName` (والعملة/اللغة الافتراضية إن لزم) في `lib/environment.dart:3-14`.
3. **[ ] تحديث الألوان واللوجو:**
   - استبدل `assets/images/logo/appLogo.png`.
   - عدّل الألوان الأساسية في `lib/core/utils/my_color.dart:5-19`.
4. **[ ] (توصية أمنية):** احذف `HttpOverrides.global = MyHttpOverrides();` من `lib/main.dart:38,42-47` وأصلح `onReceivedServerTrustAuthRequest` في `lib/view/screens/web_view_screen.dart:64-66` قبل البناء للإنتاج.

### المرحلة 2: إعداد Android (Package Name + Icons + Signing)
5. **[ ] تغيير الـ Package Name / Application ID:**
   - عدّل `namespace` و `applicationId` في `android/app/build.gradle:27,46`.
   - انقل `MainActivity.kt` إلى المسار الجديد وعدّل `package` في السطر `1`.
6. **[ ] تغيير اسم التطبيق وأيقونة اللانشر:**
   - عدّل `android:label` في `android/app/src/main/AndroidManifest.xml:11`.
   - استبدل أيقونات `android/app/src/main/res/mipmap-*/ic_launcher.png`.
7. **[ ] إعداد Keystore للإنتاج:**
   - أنشئ ملف `.jks` خاص بالنسخة الجديدة، وأضف `android/key.properties`، وحدّث `signingConfigs` في `android/app/build.gradle:53-59` بدلاً من `signingConfigs.debug`.
   - أضف `android/app/proguard-rules.pro` إذا فعّلت `minifyEnabled true`.

### المرحلة 3: إعداد iOS (Bundle ID + Permissions + Signing)
8. **[ ] تغيير الـ Bundle Identifier واسم التطبيق:**
   - عدّل `PRODUCT_BUNDLE_IDENTIFIER` في `ios/Runner.xcodeproj/project.pbxproj` (أو عبر Xcode تحت `Runner` و `RunnerTests`).
   - عدّل `CFBundleDisplayName` و `CFBundleName` في `ios/Runner/Info.plist:8,16`.
9. **[ ] تحديث الأيقونات وشاشة البداية:**
   - استبدل `ios/Runner/Assets.xcassets/AppIcon.appiconset/` و `LaunchImage.imageset/`.
10. **[ ] استكمال أذونات iOS الناقصة:**
    - أضف أذونات الكاميرا ومكتبة الصور في `ios/Runner/Info.plist` (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`) لأن التطبيق يستخدم `qr_code_scanner_plus`, `image_picker`, و `image_gallery_saver_plus`.
    - فعّل `Sign in with Apple` و `Push Notifications` في Xcode (Signing & Capabilities) وحدد `DEVELOPMENT_TEAM`.

### المرحلة 4: ربط Firebase وتسجيل الدخول الاجتماعي
11. **[ ] إعادة ربط Firebase:**
    - أنشئ مشروع Firebase جديد (أو تطبيقات Android/iOS جديدة داخله) بالـ Bundle ID الجديد.
    - أضف بصمات SHA-1 و SHA-256 الخاصة بالـ Keystore الجديد في إعدادات تطبيق Android على Firebase.
    - شغّل `flutterfire configure` لتحديث `lib/firebase_options.dart`, `firebase.json`, `android/app/google-services.json`, وتوليد `ios/Runner/GoogleService-Info.plist` المفقود.
12. **[ ] تفعيل Google Sign-In على iOS:**
    - أضف `CFBundleURLTypes` (مع `REVERSED_CLIENT_ID` من `GoogleService-Info.plist`) داخل `ios/Runner/Info.plist`.
13. **[ ] التحقق النهائي من البناء:**
    - نفّذ `flutter clean && flutter pub get` ثم `flutter build appbundle --release` (لـ Android) و `flutter build ipa --release` (لـ iOS).
