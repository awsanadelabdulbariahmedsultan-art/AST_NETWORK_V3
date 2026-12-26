# حزمة إطلاق AST Network (Besu QBFT 9041993 + Blockscout + Bridge)

تجمع هذه الحزمة جميع الملفات الجاهزة للانتقال إلى الشبكة الرئيسية الخاصة **`Chain ID 9041993` (`0x89f849`)** بانتظار إرسال **اسم النطاق المخصّص الجديد** (مع عدم لمس `aidb.lol`).

## محتويات الحزمة
- `besu/config/qbftConfigFile.json`: إعدادات توليد شبكة Besu QBFT (`cancunTime: 0`, `shanghaiTime: 0`, `zeroBaseFee: true`, 4 عقد Validators).
- `besu/docker-compose.yml`: تشغيل 4 عقد `hyperledger/besu:26.8.1` (لإغلاق ثغرة `GHSA-p4h2-gvh4-pv6j`).
- `besu/setup-besu.sh`: سكربت تلقائي لتوليد المفاتيح و `genesis.json` وتشغيل الشبكة والتحقق من `eth_chainId` و `net_peerCount`.
- `blockscout/.env.example`: متغيّرات ربط مستكشف الكتل Blockscout بـ `AST Network (9041993)`.
- `nginx/ast-network.conf`: إعدادات Nginx مع تقييد المعدل (`limit_req`) لـ `rpc.astnetwork.online` و `explorer.astnetwork.online`.
- `contracts/ASTBridgeFeeRouter.sol`: مسودة عقد تحصيل رسوم الجسر `0.20%` (سقف أقصى `1%`) وتوجيهها إلى `ASTMultiSig` مع بقاء `ASTToken` بضريبة `0%`.

## تنبيه أمني
- **لا ترفع** مجلد `nodes/` أو ملفات `key` أو `.env` الفعلية إلى GitHub أبدًا.
- عند حجز النطاق الجديد، أرسل اسم النطاق فقط ليتم استبدال `astnetwork.online` وتجهيز النسخة النهائية.
