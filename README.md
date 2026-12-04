# NEXVARY NetScan

أداة Windows لاكتشاف الأجهزة على الشبكة المحلية وعرض بياناتها في واجهة عربية، مع سجل للأجهزة وميزة لمراجعة تقارير الأمان محليًا.

## التحميل لنظام Windows x64

[تنزيل مثبت NEXVARY NetScan 0.2.9 ‏(NSIS)](https://github.com/nexvary/NEXVARY-NetScan/releases/download/v0.2.9/NEXVARY-NetScan-Setup-v0.2.9.exe) · [ملاحظات الإصدار وبصمات الملفات](https://github.com/nexvary/NEXVARY-NetScan/releases/tag/v0.2.9)

## اكتشاف الأجهزة

يعرض تبويب **الأجهزة الآن** عنوان IP وعنوان MAC واسم الجهاز والشركة المصنّعة عند توفرها، إلى جانب حالة الاتصال. يمكن البحث بالاسم أو IP أو MAC، ونسخ النتائج أو تصديرها بصيغة CSV.

![واجهة الأجهزة الآن على Windows ببيانات اختبار](docs/screenshots/devices.png)

## سجل الأجهزة

يعرض تبويب **سجل الأجهزة** الأجهزة التي ظهرت في عمليات اكتشاف سابقة. يُحفظ السجل محليًا على الكمبيوتر.

![واجهة سجل الأجهزة على Windows ببيانات اختبار](docs/screenshots/history.png)

## مراجعة تقارير الأمان

يتيح إصدار 0.2.8 استيراد تقارير Nuclei الموجودة بصيغة JSONL والبحث فيها وتسجيل قرارات المراجعة. يعمل الاستيراد محليًا دون تنفيذ الفحوص أو القوالب. ويمكن اختيار ربط النتائج بلقطة من اكتشاف الشبكة، ويُعرض تطابق عنوان IP على أنه ارتباط محتمل.

![واجهة نتائج الأمان على Windows بتقرير تجريبي](docs/screenshots/security.png)

## الإصدار والتحقق

التُقطت الصور عند تشغيل التطبيق المثبّت على Windows ضمن [تشغيل GitHub Actions رقم 38672761854](https://github.com/nexvary/NEXVARY-NetScan/actions/runs/38672761854) للنسخة التطويرية 0.2.8 عند الالتزام `b185de4`. تعرض الصور بيانات اختبار للواجهة. يضم تشغيل التحقق أيضًا المُثبّت والنسخة المحمولة لـ Windows x64.

- [فرع التطوير](https://github.com/nexvary/NEXVARY-NetScan/tree/dev/foundation)
- [تفاصيل الإصدار التطويري 0.2.8](https://github.com/nexvary/NEXVARY-NetScan/blob/dev/foundation/docs/RELEASE-0.2.8.md)
