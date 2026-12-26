# AST Network V3 — Unified & Production-Ready Release

---

# AST NETWORK V3
**Sovereign EVM ecosystem foundation — engineering baseline**

**Founder / Chief Architect:** Eng. Awsan Adel Abdulbari Ahmed Sultan  

> This is an engineering foundation and development baseline, not a declaration that a public mainnet, gold backing, banking license, audited contracts, or production validator network is already operational. Economic backing and reserve claims require independent evidence, legal review, custody controls, and public attestations.

---

# 🌐 AST NETWORK

<p align="center">
  <img src="./astnetworklogo.jpg" alt="AST NETWORK LOGO" width="500"/>
</p>

---

## 🌐 AST NETWORK (The Sovereign Cross-Bank & Global Wallet Financial System)

### 🏛️ Global Monetary & Banking Standard - 2026
**Intellectual Property & Software Rights Officially Registered — Legal Protection Registration No.: 01010305468**

**AST NETWORK** is the first sovereign, independent blockchain network dedicated to international clearing, settlements, and letters of credit (LCs) for factories, corporations, and banks. It is fully backed by gold assets and investment deposits (with zero token burn), integrating a unified connectivity protocol for all global digital and banking wallets.

---

### 🏛️ Strategic Vision of the Network
**AST NETWORK** is the world's first sovereign, independent blockchain network fully backed by Real-World Assets (Layer 2 / Layer 3 AppChain). It is specifically engineered and designed to handle international clearing and settlement operations for oil, gas, and strategic commodity deals, as well as financing mega-cities and integrated infrastructure projects. The network relies on the **AST** coin as its primary and exclusive Native Gas Token to power all transactions, smart contracts, and ecosystem operations, maintaining complete supply stability with no burn mechanism.

### 🪙 Funds & Asset Backing (Real-World Asset Pegging Architecture)
The network operates with absolute stability at a fixed total supply of (**9,041,993,000 AST**), fully backed by:
1. **Global Digital Gold (PAXG):** Directly pegging the core valuation of the network and coin to live global exchange gold prices via Chainlink Price Oracles.
2. **Real-World Assets Investment Fund (RWA):** Liquidity raised from initial sales rounds is systematically channeled into revenue-generating real estate developments, yield-bearing investment deposits, and live commercial ventures to continuously fund the DAO Treasury.

### 🎨 Digital Art Deeds & Intellectual Property (ASA Art)
The network hosts **45,000 unique Sovereign Art Deeds (ASA)** programmed and protected under the Royalty Standard (**EIP-2981**). This guarantees a permanent, instant **10%** intellectual property royalty stream routed directly to the Sovereign Developer wallet of **Eng. Awsan** upon every cross-chain transaction.

---

A clean, hardened engineering repository that unifies the best of `AST_NETWORK` and `AST_NETWORK_V2`, adding a secure integration layer with market data platforms (**Binance**, **CoinMarketCap**, **CoinGecko**, **CoinCap**), standardized listing-readiness endpoints, and a bilingual (Arabic/English) Progressive Web App (**PWA**) interface.

> **Security & Engineering Notice:** This repository is completely free of any private keys or `.env` files. Prior to mainnet deployment, an independent security audit of the smart contracts must be completed, and any previous keys used in the legacy `AST_NETWORK` repository must be rotated.

## Key Components

- **`contracts/`** — 6 smart contracts built with Solidity `0.8.28`, OpenZeppelin `^5.2.0`, and Chainlink `^1.3.0`:
  - `ASTToken.sol` (ERC-20 with maximum supply cap, burn, emergency pause, and Permit).
  - `ASTMultiSig.sol` (Multi-signature governance wallet).
  - `GoldPriceOracle.sol` (Chainlink XAU/USD feed connector with stale-price protection).
  - `ASTGoldTreasury.sol` (Gold Proof of Reserve — PoR registry).
  - `ASTVaultsManager.sol` (Time-locked vaults).
  - `ASACollection.sol` (ERC-721 NFT for certificates and digital assets).
- **`backend/`** — Node.js/Express server secured with `helmet`, `CORS`, and rate limiting, featuring:
  - Connectors for **Binance**, **CoinMarketCap**, **CoinGecko**, and **CoinCap**.
  - **Median Consensus price aggregation** and anomaly detection algorithm (`backend/adapters/aggregator.js`).
  - Standardized listing-ready endpoints (`/api/v1/supply/total`, `/api/v1/supply/circulating`, `/api/v1/metadata`).
- **`frontend/`** — Bilingual (RTL/LTR) **PWA** interface with `manifest.json`, `sw.js`, and Web3 wallet connection support (`window.ethereum`).
- **`.github/`, `docker/`, and `infra/besu/`** — Automated CI pipeline, Dependabot, Docker containers, and a Besu QBFT network template.

## Quick Start

```bash
# 1. Install dependencies
npm install

# 2. Create local environment file (never commit to GitHub)
cp .env.example .env

# 3. Compile and test smart contracts
npm run compile
npm test

# 4. Start the backend server and PWA
npm run backend:start
```

Open your browser at `http://localhost:4000`.

## Running with Docker

```bash
docker compose up --build
```

## Additional Documentation

- [Architecture and Data Flow](docs/ARCHITECTURE.md)
- [Listing Checklist for Binance, CoinMarketCap, and CoinGecko](docs/EXCHANGE_LISTING_CHECKLIST.md)
- [Mobile Release Guide for Android and iOS](docs/MOBILE_RELEASE_GUIDE.md)
- [Tokenomics and Proof of Reserve](docs/TOKENOMICS.md)
- [Security Policy and Pre-Launch Checklist](SECURITY.md)

---

# شبكة AST NETWORK الإصدار الثالث (V3)
**الأساس الهندسي لمنظومة EVM السيادية — خط الأساس التطويري**

**المؤسس / كبير المهندسين المعماريين:** المهندس أوسان عادل عبد الباري أحمد سلطان  

> يُعد هذا المستند أساساً هندسياً وخط أساس للتطوير، ولا يُمثل إعلاناً بأن الشبكة الرئيسية العامة (Mainnet)، أو التغطية بالذهب، أو الترخيص المصرفي، أو العقود الذكية المدققة، أو شبكة المدققين الإنتاجية قيد التشغيل الفعلي حالياً. تخضع ادعاءات الدعم الاقتصادي والاحتياطيات لمتطلبات الأدلة المستقلة، والمراجعة القانونية، وضوابط الحفظ الأمين، والإفصاحات العامة الموثقة.

---

# 🌐 شبكة AST NETWORK

<p align="center">
  <img src="./astnetworklogo.jpg" alt="شعار شبكة AST NETWORK" width="500"/>
</p>

---

## 🌐 شبكة AST NETWORK (النظام المالي السيادي العابر للبنوك والمحافظ الرقمية العالمية)

### 🏛️ المعيار النقدي والمصرفي العالمي - 2026
**حقوق الملكية الفكرية والبرمجيات مسجلة رسمياً — رقم تسجيل الحماية القانونية: 01010305468**

تُعد شبكة **AST NETWORK** أول شبكة بلوكتشين سيادية ومستقلة مخصصة لعمليات المقاصة الدولية، والتسويات المالية، والاعتمادات المستندية (LCs) للمصانع والشركات والبنوك. الشبكة مدعومة بالكامل بأصول ذهبية وودائع استثمارية (مع انعدام تام لآلية حرق العملات - Zero Token Burn)، وتدمج بروتوكول ربط موحد لجميع المحافظ الرقمية والمصرفية حول العالم.

---

### 🏛️ الرؤية الاستراتيجية للشبكة
تُمثل **AST NETWORK** أول شبكة بلوكتشين سيادية مستقلة في العالم مدعومة بالكامل بأصول العالم الحقيقي (بنية Layer 2 / Layer 3 AppChain). وقد صُممت وهُندست خصيصاً لإدارة عمليات المقاصة والتسوية الدولية لصفقات النفط والغاز والسلع الاستراتيجية، فضلاً عن تمويل المدن العملاقة ومشاريع البنية التحتية المتكاملة. تعتمد الشبكة على عملة **AST** بوصفها عملة الغاز الأساسية والحصرية (Native Gas Token) لتشغيل كافة المعاملات، والعقود الذكية، وعمليات المنظومة، مع الحفاظ على استقرار كامل للمعروض دون أي آلية حرق.

### 🪙 الصناديق وتغطية الأصول (معمارية الربط بأصول العالم الحقيقي)
تعمل الشبكة باستقرار مطلق بإجمالي معروض ثابت يبلغ (**9,041,993,000 AST**)، ومدعوم بالكامل عبر:
1. **الذهب الرقمي العالمي (PAXG):** ربط التقييم الأساسي للشبكة والعملة بشكل مباشر بأسعار الذهب الفورية في البورصات العالمية عبر أوراكل الأسعار (Chainlink Price Oracles).
2. **صندوق الاستثمار في أصول العالم الحقيقي (RWA):** تُوجَّه السيولة المُجمّعة من جولات الطرح الأولي بشكل منهجي نحو مشاريع التطوير العقاري المدرّة للدخل، والودائع الاستثمارية ذات العائد، والمشاريع التجارية القائمة لتمويل خزينة المنظمة المستقلة اللامركزية (DAO Treasury) باستمرار.

### 🎨 صكوك الفن الرقمي والملكية الفكرية (ASA Art)
تستضيف الشبكة **45,000 صك فني سيادي فريد (ASA)** مبرمج ومحمي بموجب معيار حقوق الملكية (**EIP-2981**). يضمن هذا المعيار تدفقاً دائماً وفورياً لعوائد الملكية الفكرية بنسبة **10%** تُحوَّل مباشرة إلى محفظة المطور السيادي **المهندس أوسان** عند كل معاملة عابرة للسلاسل (Cross-chain).


---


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
