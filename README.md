# AST Network V3 — الإصدار الموحد والجاهز للتطبيق

مستودع هندسي نظيف ومُحصَّن يجمع أفضل ما في `AST_NETWORK` و`AST_NETWORK_V2`، مع إضافة طبقة ربط آمنة مع منصات السوق (**Binance**، **CoinMarketCap**، **CoinGecko**، **CoinCap**)، ونقاط نهاية قياسية لجاهزية الإدراج، وواجهة تطبيق ويب تقدمي (**PWA**) ثنائية اللغة (عربي/إنجليزي).

> **تنبيه أمني وهندسي:** هذا المستودع خالٍ تماماً من أي مفاتيح خاصة أو ملفات `.env`. قبل النشر على الشبكة الرئيسية (Mainnet) يجب إتمام تدقيق أمني مستقل للعقود الذكية، وتدوير أي مفاتيح سابقة استُخدمت في المستودع القديم `AST_NETWORK`.

## المكونات الرئيسية

- **`contracts/`** — 6 عقود ذكية بمعيار Solidity `0.8.28` وOpenZeppelin `^5.2.0` وChainlink `^1.3.0`:
  - `ASTToken.sol` (ERC-20 مع حد أقصى للمعروض، حرق، إيقاف طارئ، Permit).
  - `ASTMultiSig.sol` (محفظة حوكمة متعددة التوقيع).
  - `GoldPriceOracle.sol` (مُوصل Chainlink XAU/USD مع حماية من الأسعار القديمة).
  - `ASTGoldTreasury.sol` (سجل إثبات الاحتياطي الذهبي PoR).
  - `ASTVaultsManager.sol` (خزائن مقيدة زمنياً).
  - `ASACollection.sol` (ERC-721 NFT للشهادات والأصول الرقمية).
- **`backend/`** — خادم Node.js/Express مؤمّن بـ `helmet` و`CORS` وتحديد معدل الطلبات، يتضمن:
  - موصلات **Binance**، **CoinMarketCap**، **CoinGecko**، **CoinCap**.
  - خوارزمية **تجميع الأسعار (Median Consensus)** وكشف الشذوذ (`backend/adapters/aggregator.js`).
  - نقاط نهاية قياسية جاهزة للإدراج (`/api/v1/supply/total`، `/api/v1/supply/circulating`، `/api/v1/metadata`).
- **`frontend/`** — واجهة تطبيق **PWA** ثنائية اللغة (RTL/LTR) مع `manifest.json` و`sw.js` ودعم ربط المحافظ (`window.ethereum`).
- **`.github/` و`docker/` و`infra/besu/`** — مسار فحص آلي CI، وDependabot، وحاويات Docker، وقالب شبكة Besu QBFT.

## التشغيل السريع (Quick Start)

```bash
# 1. تثبيت التبعيات
npm install

# 2. إنشاء ملف البيئة المحلي (لا ترفعه إلى GitHub أبداً)
cp .env.example .env

# 3. تجميع واختبار العقود الذكية
npm run compile
npm test

# 4. تشغيل الخادم الخلفي وتطبيق PWA
npm run backend:start
```

افتح المتصفح على `http://localhost:4000`.

## التشغيل عبر Docker

```bash
docker compose up --build
```

## التوثيق الإضافي

- [المعمارية وتدفق البيانات](docs/ARCHITECTURE.md)
- [قائمة التحقق للإدراج في Binance وCoinMarketCap وCoinGecko](docs/EXCHANGE_LISTING_CHECKLIST.md)
- [دليل إصدار تطبيق Android وiOS من المشروع](docs/MOBILE_RELEASE_GUIDE.md)
- [اقتصاديات العملة وإثبات الاحتياطي](docs/TOKENOMICS.md)
- [سياسة الأمان وقائمة ما قبل الإطلاق](SECURITY.md)
