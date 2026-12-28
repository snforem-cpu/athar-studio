# أَثَر ستوديو | Athar Studio

**أغانٍ تلامس القلب وتترك أثراً.**

الموقع الرسمي للاستوديو، بهوية عربية RTL وتصميم متجاوب للأجهزة المحمولة والحواسيب.

## صفحات الموقع
- `index.html`: الصفحة الرئيسية والتعريف بالاستوديو.
- `about.html`: الرؤية والرسالة والقيم.
- `works.html`: الأعمال الصوتية مع مشغل مباشر.
- `contact.html`: البريد الرسمي وروابط التواصل.

## الهوية والروابط
- الشعار الرسمي: `assets/brand/logo.png`.
- البريد: `athar_studio@outlook.com`.
- TikTok: https://www.tiktok.com/@athar.studio.official
- Facebook: https://www.facebook.com/share/1AnZ7dyBQE/
- لا تظهر أسماء أشخاص أو اعتمادات فردية في هوية الاستوديو.

## نشر الموقع عبر GitHub Pages
1. افتح **Settings** في المستودع.
2. اختر **Pages** من القائمة الجانبية.
3. ضمن **Build and deployment** اختر **Deploy from a branch**.
4. اختر الفرع `main` والمجلد `/ (root))، ثم اضغط **Save**.
5. بعد اكتمال النشر سيظهر رابط الموقع في صفحة Pages.

## ملفات الإنتاج المرئي
- `assets/backgrounds/`: مشاهد SVG.
- `assets/audio/track.mp3`: العمل الصوتي المعتمد المستخدم في مشغل الموقع.
- `scripts/render-video.sh`: محرك إنتاج الفيديو.
- `.github/workflows/render-video.yml`: تشغيل إنتاج الفيديو عبر GitHub Actions.

## إنتاج الفيديو
1. ضع التسجيل النهائي في `assets/audio/track.mp3`.
2. إذا أردت إظهار كلمات متزامنة، أضف ملف SRT مضبوط التوقيت إلى `assets/lyrics/track.srt`.
3. افتح **Actions** ثم **Athar Studio — Cinematic Music Video** واختر **Run workflow**.
4. نزّل الملفات الناتجة من Artifacts بعد نجاح المهمة.

بدون ملف SRT سيظهر الفيديو بالمشاهد السينمائية والشارة وعنوان الأغنية والخاتمة، من دون أسماء أشخاص أو اختلاق توقيت للكلمات. لا يعيد النظام توليد الأغنية أو تغيير أدائها؛ يحافظ على التسجيل الصوتي المرفوع.
