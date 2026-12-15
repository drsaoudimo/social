# VLESS over WebSocket for Render

مشروع صغير لتشغيل **VLESS + WebSocket** خلف HTTPS الذي يوفره Render. لا يحتاج شهادة TLS داخل الحاوية؛ Render ينهي TLS على النطاق العام ويمرر اتصال WebSocket إلى Nginx ثم إلى Xray.

> استخدمه فقط على خدمة تملكها وبما يتوافق مع شروط Render والقوانين المحلية. هذا إعداد تجريبي بسيط، وليس خدمة VPN مُدارة أو مضمونة التوفر. خدمات Render المجانية قد تدخل وضع السكون، كما أن استخدام WebSocket طويل المدة يعتمد على حدود الخطة وسياسات Render.

## النشر على Render

1. ارفع هذا المستودع إلى GitHub، ثم أنشئ **Blueprint** جديدًا في Render واختر المستودع، أو أنشئ Web Service من المستودع واختر Docker.
2. عند النشر من `render.yaml`، سيطلب Render قيمة `UUID`. أنشئ UUID محليًا بأحد الأوامر التالية، ثم أدخل الناتج في Render كمتغير سري؛ لا تضعه في GitHub:

   ```sh
   python3 -c 'import uuid; print(uuid.uuid4())'
   ```

   أو `uuidgen` إذا كان متوفرًا.
3. اترك `WS_PATH` على القيمة الافتراضية `/@pycorav1`، أو غيّرها في متغيرات Render. يجب أن تبدأ بشرطة مائلة `/`.
4. انشر الخدمة وانتظر نجاح فحص الصحة. رابطها العام سيكون مثل `https://اسم-الخدمة.onrender.com`، وفحص الصحة موجود على `/health`.

لا تضف `PORT` يدويًا؛ Render يمرره للحاوية. ولا تضف UUID أو أسرارًا إلى ملفات المستودع.

## إعداد تطبيق V2Ray / DarkTunnel

بعد النشر، استخدم هذه القيم في ملف VLESS أو التطبيق:

- **Protocol:** VLESS
- **Address / Server:** نطاق الخدمة الذي أعطاك Render، من دون `https://`، مثل `اسم-الخدمة.onrender.com`
- **Port:** `443`
- **UUID:** نفس القيمة السرية التي أضفتها في Render
- **Transport / Network:** WebSocket (`ws`)
- **TLS / Security:** TLS مفعّل
- **WebSocket path:** `/@pycorav1` (أو القيمة التي ضبطتها في `WS_PATH`)
- **SNI / Server Name:** نطاق Render نفسه
- **Host header:** نطاق Render نفسه
- **Encryption:** `none`

مثال رابط عميل (استبدل القيم بين الأقواس، ولا تحفظ UUID الحقيقي في مستودع عام):

```text
vless://<UUID>@<render-hostname>:443?encryption=none&security=tls&sni=<render-hostname>&type=ws&host=<render-hostname>&path=%2F%40pycorav1#Render-VLESS
```

إذا غيّرت `WS_PATH`، حدّث قيمة `path` في الرابط. إعداد الصورة المثالّي `youtube.com` لا يلزم هنا؛ استخدم نطاق Render في **Address** و**SNI** و**Host**.

## ملفات المشروع

- `Dockerfile` — صورة الحاوية وتثبيت Xray وNginx.
- `entrypoint.sh` — التحقق من المتغيرات وإنشاء الإعدادات عند بدء الخدمة.
- `xray-config.json.template` — إعداد VLESS/WebSocket.
- `nginx.conf.template` — نقطة دخول HTTP ووكيل WebSocket.
- `render.yaml` — إعداد Render Blueprint.

## استكشاف الأخطاء

- إذا فشل البدء، تحقق من أن `UUID` بالتنسيق القياسي `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx` وأن سجل Render لا يعرض خطأ إعداد.
- إذا نجح `/health` لكن العميل لا يتصل، راجع النطاق والمنفذ `443` وTLS وSNI وHost و`WS_PATH`، وتأكد من أن المسار مطابق تمامًا.
- لا تضع TLS داخل إعداد Xray؛ TLS ينتهي عند Render في هذا التصميم.
- لا ترفع بيانات الاعتماد إلى GitHub، ولا تشارك رابط VLESS بعد إضافة UUID.
