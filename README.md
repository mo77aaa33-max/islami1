# Islami 🕌

تطبيق موبايل (Flutter) فيه ٥ تابات:

| Tab | المحتوى |
|---|---|
| **Quran** | الـ ١١٤ سورة + بحث + "Most Recently" (بيتحفظ بـ shared_preferences) + شاشة السورة بالآيات وتكبير/تصغير الخط |
| **Hadith** | الأربعون النووية (٤٢ حديث) في كروت + شاشة تفاصيل بالترجمة الإنجليزي |
| **Sebha** | سبحة بتلف مع كل ضغطة: سبحان الله / الحمد لله / الله أكبر (٣٣ لكل ذكر) + Reset |
| **Radio** | إذاعات القرآن من mp3quran.net (تشغيل/إيقاف + بحث) |
| **Time** | مواقيت الصلاة من aladhan.com + عداد للصلاة الجاية + اختيار المدينة |

نص القرآن: Tanzil (Uthmani) عن طريق باكدج quran-json — الأحاديث: باكدج nawawi-40-hadith-data.

## التشغيل
```bash
flutter create islami
cd islami
# امسح lib و pubspec.yaml وحط مكانهم اللي في الملف المضغوط + فولدر assets
rm test/widget_test.dart
flutter pub get
flutter run
```

### مهم: صلاحية الإنترنت (للراديو والمواقيت)
افتح `android/app/src/main/AndroidManifest.xml` وزوّد السطر ده فوق `<application`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## رفعه على GitHub (Public)
```bash
git init
git add .
git commit -m "Islami app"
git branch -M main
git remote add origin https://github.com/<username>/islami.git
git push -u origin main
```
اعمل الـ repo من github.com/new واختار **Public** قبل الـ push، وبعدها افتح اللينك من Incognito تتأكد إنه ظاهر.
