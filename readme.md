# AST Network V3 — Unified & Production-Ready Release

**Sovereign EVM ecosystem foundation — engineering baseline**

**Founder / Chief Architect:** Eng. Awsan Adel Abdulbari Ahmed Sultan

> This is an engineering foundation and development baseline, not a declaration that a public mainnet, gold backing, banking license, audited contracts, or production validator network is already operational. Economic backing and reserve claims require independent evidence, legal review, custody controls, and public attestations.

&lt;p align=&quot;center&quot;&gt;
  &lt;img src=&quot;./astnetworklogo.jpg&quot; alt=&quot;AST NETWORK LOGO&quot; width=&quot;420&quot;/&gt;
&lt;/p&gt;

## Official Links & Live Environment

- **Unified Portal & App (Thirdweb v5 Connect):** `https://connect.astnetwork.online`
- **Main API / Legacy Web App:** `https://app.astnetwork.online` (Health: `/api/health`)
- **Live Sovereign Mainnet RPC:** `https://rpc.astnetwork.online` (`Chain ID 9041993` / `0x89f849`)
- **Live Blockscout Explorer:** `https://explorer.astnetwork.online`
- **X (Twitter):** `https://x.com/ASTNETWORKss`
- **Telegram:** `https://t.me/ASTNetworkOfficial`
- **GitHub:** `https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3`

## Verified Ethereum Sepolia Contracts (`chainId: 11155111`)

All 6 core smart contracts are deployed and **Exact Match** verified on Ethereum Sepolia (`solc v0.8.28+commit.7893614a`, optimizer `200`, `cancun`, `MIT`):

| Contract | Address | Status |
| --- | --- | --- |
| `ASTToken` (`0%` transfer tax) | [0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd) | Exact Match |
| `ASTMultiSig` | [0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd) | Exact Match |
| `GoldPriceOracle` | [0x8bDedD82A0c22436A7052244801d92dAf31d9412](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x8bDedD82A0c22436A7052244801d92dAf31d9412) | Exact Match |
| `ASTGoldTreasury` | [0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4) | Exact Match |
| `ASTVaultsManager` | [0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108) | Exact Match |
| `ASACollection` | [0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3) | Exact Match |

> **Security & Engineering Notice:** This repository contains zero private keys, `service_role` keys, or active `.env` files. Prior to mainnet deployment, an independent security audit of all smart contracts must be completed and any legacy keys rotated.

## AST NETWORK (The Sovereign Cross-Bank & Global Wallet Financial System)

### Global Monetary & Banking Standard — 2026
**Intellectual Property & Software Rights Officially Registered — Legal Protection Registration No.: `01010305468`**

**AST NETWORK** is designed as a sovereign, independent EVM blockchain network for international clearing, settlements, and letters of credit (LCs) for factories, corporations, and banks. It targets full backing by gold assets and investment deposits (with **0% transfer tax** and a zero-burn supply policy), integrating a unified connectivity layer for global digital and banking wallets.

### Strategic Vision
Engineered to support international clearing and settlement operations for oil, gas, and strategic commodity deals alongside large-scale infrastructure financing. The network relies on **AST** as its primary Native Gas Token (`9,041,993,000 AST` fixed supply cap).

### Funds & Asset Backing Architecture
1. **Global Digital Gold (PAXG):** Reference pricing anchored to live global gold markets via Chainlink Price Oracles (`GoldPriceOracle.sol`).
2. **Real-World Assets Investment Fund (RWA):** Planned allocation of initial capital into revenue-generating real estate developments, investment deposits, and commercial ventures governed through `ASTMultiSig` and treasury controls.

### Digital Art Deeds & Intellectual Property (ASA Art)
The ecosystem hosts **45,000 unique Sovereign Art Deeds (ASA)** structured under **EIP-2981** with a **10%** royalty configuration routed to the developer wallet upon qualifying marketplace/secondary transfers.

## Key Repository Components

- **`contracts/`** — 6 smart contracts built with Solidity `0.8.28`, OpenZeppelin `^5.2.0`, and Chainlink `^1.3.0`:
  - `ASTToken.sol` (ERC-20 with fixed `9,041,993,000 AST` supply cap, **0% transfer tax**, zero-burn policy, emergency pause, and `ERC20Permit`).
  - `ASTMultiSig.sol` (Multi-signature governance wallet).
  - `GoldPriceOracle.sol` (Chainlink XAU/USD feed connector with stale-price protection).
  - `ASTGoldTreasury.sol` (Gold Proof of Reserve — PoR registry).
  - `ASTVaultsManager.sol` (Time-locked vaults).
  - `ASACollection.sol` (ERC-721 NFT for certificates and digital art deeds).
- **`connect-app/`** — Unified bilingual (AR/EN) React/Vite/Thirdweb v5 application combining platform overview, live Sepolia balances (`ETH` & `AST`), embedded Google/Email wallet login + 500+ external wallets, CoinGecko live prices, `wallet_watchAsset`, all 6 verified contract links, and Hyperlane bridge fee preview (`0.20%`).
- **`backend/`** — Node.js/Express API secured with `helmet`, `CORS`, and rate limiting, featuring market connectors (**Binance**, **CoinMarketCap**, **CoinGecko**, **CoinCap**), Median Consensus aggregation (`backend/adapters/aggregator.js`), and listing-ready endpoints (`/api/v1/supply/total`, `/api/v1/supply/circulating`, `/api/v1/metadata`, `/api/health`).
- **`frontend/`** — Bilingual (RTL/LTR) PWA interface with `manifest.json`, `sw.js`, and Web3 wallet connectivity.
- **`besu/` & `infra/besu/`** — Hyperledger Besu `26.8.1` QBFT sovereign mainnet setup (`Chain ID 9041993`, `cancunTime: 0`, `zeroBaseFee: true`, 4 validators) with `setup-besu.sh`.
- **`blockscout/` & `nginx/`** — Blockscout `.env.example` template and Nginx reverse-proxy configuration with `limit_req` rate limiting for `rpc.astnetwork.online` and `explorer.astnetwork.online`.
- **`listings/`** — Token listing readiness pack (logos `256x256` & `512x512`, Chainlist JSON, Trust Wallet Assets template, TokenLists JSON, Etherscan/Blockscout & CoinGecko/CMC dossiers, and 100-platform directory).
- **`.github/` & `docker/`** — CI pipeline, Dependabot, and containerization configs.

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

### Running the Unified Connect App Locally

```bash
cd connect-app
npm install
npm run dev
```

### Running with Docker

```bash
docker compose up --build
```

## Additional Documentation

- [Architecture and Data Flow](https://www.google.com/search?q=docs%2FARCHITECTURE.md)
- [Listing Checklist for Binance, CoinMarketCap, and CoinGecko](https://www.google.com/search?q=docs%2FEXCHANGE_LISTING_CHECKLIST.md)
- [Mobile Release Guide for Android and iOS](https://www.google.com/search?q=docs%2FMOBILE_RELEASE_GUIDE.md)
- [Tokenomics and Proof of Reserve](https://www.google.com/search?q=docs%2FTOKENOMICS.md)
- [Security Policy and Pre-Launch Checklist](https://www.google.com/search?q=SECURITY.md)

---

# شبكة AST NETWORK الإصدار الثالث (V3)

**الأساس الهندسي لمنظومة EVM السيادية — خط الأساس التطويري**

**المؤسس / كبير المهندسين المعماريين:** المهندس أوسان عادل عبد الباري أحمد سلطان

> يُعد هذا المستند أساساً هندسياً وخط أساس للتطوير، ولا يُمثل إعلاناً بأن الشبكة الرئيسية العامة (Mainnet)، أو التغطية بالذهب، أو الترخيص المصرفي، أو العقود الذكية المدققة، أو شبكة المدققين الإنتاجية قيد التشغيل الفعلي حالياً. تخضع ادعاءات الدعم الاقتصادي والاحتياطيات لمتطلبات الأدلة المستقلة، والمراجعة القانونية، وضوابط الحفظ الأمين، والإفصاحات العامة الموثقة.

&lt;p align=&quot;center&quot;&gt;
  &lt;img src=&quot;./astnetworklogo.jpg&quot; alt=&quot;شعار شبكة AST NETWORK&quot; width=&quot;420&quot;/&gt;
&lt;/p&gt;

## الروابط الرسمية والبيئة الحية

- **الواجهة الموحدة وبوابة المحافظ (Thirdweb v5):** `https://connect.astnetwork.online`
- **الخادم الخلفي / التطبيق الرئيسي:** `https://app.astnetwork.online` (فحص الحالة: `/api/health`)
- **رابط RPC للشبكة السيادية القادمة:** `https://rpc.astnetwork.online` (`Chain ID 9041993` / `0x89f849`)
- **مستكشف Blockscout القادم:** `https://explorer.astnetwork.online`
- **منصة X (تويتر):** `https://x.com/ASTNETWORKss`
- **تيليجرام:** `https://t.me/ASTNetworkOfficial`
- **GitHub:** `https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3`

## العقود الذكية الموثقة على شبكة Ethereum Sepolia (`chainId: 11155111`)

تم نشر وتوثيق جميع العقود الستة الأساسية بتطابق تام (**Exact Match**) باستخدام `solc v0.8.28+commit.7893614a` و`optimizer: 200` و`cancun` ورخصة `MIT`:

| العقد | العنوان | الحالة |
| --- | --- | --- |
| `ASTToken` (ضريبة تحويل `0%`) | [0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd) | Exact Match |
| `ASTMultiSig` | [0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd) | Exact Match |
| `GoldPriceOracle` | [0x8bDedD82A0c22436A7052244801d92dAf31d9412](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x8bDedD82A0c22436A7052244801d92dAf31d9412) | Exact Match |
| `ASTGoldTreasury` | [0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4) | Exact Match |
| `ASTVaultsManager` | [0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108) | Exact Match |
| `ASACollection` | [0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3](https://www.google.com/search?q=https%3A%2F%2Fsepolia.etherscan.io%2Faddress%2F0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3) | Exact Match |

> **تنبيه أمني وهندسي:** هذا المستودع خالٍ تماماً من أي مفاتيح خاصة أو مفاتيح `service_role` أو ملفات `.env` فعلية. قبل الإطلاق على الشبكة الرئيسية (Mainnet)، يجب إتمام تدقيق أمني مستقل للعقود الذكية وتدوير أي مفاتيح سابقة.

## شبكة AST NETWORK (النظام المالي السيادي العابر للبنوك والمحافظ الرقمية العالمية)

### المعيار النقدي والمصرفي العالمي — 2026
**حقوق الملكية الفكرية والبرمجيات مسجلة رسمياً — رقم تسجيل الحماية القانونية: `01010305468`**

تهدف شبكة **AST NETWORK** إلى تقديم بنية بلوكتشين سيادية مستقلة مخصصة لعمليات المقاصة الدولية، والتسويات المالية، والاعتمادات المستندية (LCs) للمصانع والشركات والبنوك، مع استهداف تغطية كاملة بأصول ذهبية وودائع استثمارية (بضريبة تحويل **`0%`** وسياسة انعدام حرق العملات **Zero Token Burn**)، وطبقة ربط موحدة للمحافظ الرقمية والمصرفية.

### الرؤية الاستراتيجية للشبكة
صُممت الشبكة لدعم عمليات المقاصة والتسوية الدولية لصفقات النفط والغاز والسلع الاستراتيجية وتمويل مشاريع البنية التحتية، وتعتمد على عملة **AST** كعملة غاز أساسية وحصرية (Native Gas Token) بمعروض ثابت قدره **`9,041,993,000 AST`**.

### الصناديق وتغطية الأصول
1. **الذهب الرقمي العالمي (PAXG):** ربط القيمة المرجعية بأسعار الذهب العالمية عبر أوراكل Chainlink (`GoldPriceOracle.sol`).
2. **صندوق الاستثمار في أصول العالم الحقيقي (RWA):** توجيه السيولة المستهدفة من الجولات الأولية نحو مشاريع عقارية واستثمارية وتجارية مدرّة للدخل ضمن ضوابط الحوكمة (`ASTMultiSig`).

### صكوك الفن الرقمي والملكية الفكرية (ASA Art)
تستضيف الشبكة **45,000 صك فني سيادي فريد (ASA)** مبني على معيار **EIP-2981** مع إعداد عوائد ملكية فكرية بنسبة **10%** تُحوَّل إلى محفظة المطور عند عمليات البيع الثانوي المؤهلة.

## المكونات الرئيسية للمستودع

- **`contracts/`** — 6 عقود ذكية بمعيار Solidity `0.8.28` وOpenZeppelin `^5.2.0` وChainlink `^1.3.0`:
  - `ASTToken.sol` (ERC-20 بمعروض ثابت `9,041,993,000 AST`، **ضريبة تحويل 0%**، بدون حرق، إيقاف طارئ، `ERC20Permit`).
  - `ASTMultiSig.sol` (محفظة حوكمة متعددة التوقيع).
  - `GoldPriceOracle.sol` (موصل Chainlink XAU/USD مع حماية من الأسعار القديمة).
  - `ASTGoldTreasury.sol` (سجل إثبات الاحتياطي الذهبي PoR).
  - `ASTVaultsManager.sol` (خزائن مقيدة زمنياً).
  - `ASACollection.sol` (ERC-721 NFT للشهادات والأصول الرقمية).
- **`connect-app/`** — التطبيق الموحد ثنائي اللغة (AR/EN) المبني بـ React/Vite وThirdweb v5، ويجمع بين المنصة والمحفظة والدخول عبر البريد/Google وأكثر من 500 محفظة خارجية، مع أرصدة Sepolia الحية (`ETH` و`AST`)، وأسعار CoinGecko، وزر `wallet_watchAsset`، وجميع العقود الموثقة الستة، ومعاينة حاسبة جسر Hyperlane (`0.20%`).
- **`backend/`** — خادم Node.js/Express مؤمّن بـ `helmet` و`CORS` وتحديد معدل الطلبات، مع موصلات **Binance** و**CoinMarketCap** و**CoinGecko** و**CoinCap**، وخوارزمية تجميع الأسعار (`backend/adapters/aggregator.js`)، ونقاط جاهزية الإدراج (`/api/v1/supply/total`، `/api/v1/supply/circulating`، `/api/v1/metadata`، `/api/health`).
- **`frontend/`** — واجهة PWA ثنائية اللغة (RTL/LTR) مع `manifest.json` و`sw.js` ودعم المحافظ.
- **`besu/` و`infra/besu/`** — إعدادات شبكة Hyperledger Besu `26.8.1` QBFT السيادية (`Chain ID 9041993`، `cancunTime: 0`، `zeroBaseFee: true`، 4 عقد Validators) مع سكربت `setup-besu.sh`.
- **`blockscout/` و`nginx/`** — ملف `.env.example` لمستكشف Blockscout وإعدادات Nginx مع تقييد المعدل (`limit_req`) لـ `rpc.astnetwork.online` و`explorer.astnetwork.online`.
- **`listings/`** — حزمة متطلبات الإدراج لـ 100 منصة (الشعارات `256x256` و`512x512`، Chainlist JSON، قالب Trust Wallet Assets، TokenLists، ملفات Etherscan/Blockscout وCoinGecko/CMC).
- **`.github/` و`docker/`** — مسار الفحص الآلي CI وDependabot وإعدادات الحاويات.

## التشغيل السريع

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

### تشغيل الواجهة الموحدة (`connect-app`) محلياً

```bash
cd connect-app
npm install
npm run dev
```

### التشغيل عبر Docker

```bash
docker compose up --build
```

## التوثيق الإضافي

- [المعمارية وتدفق البيانات](https://www.google.com/search?q=docs%2FARCHITECTURE.md)
- [قائمة التحقق للإدراج في Binance وCoinMarketCap وCoinGecko](https://www.google.com/search?q=docs%2FEXCHANGE_LISTING_CHECKLIST.md)
- [دليل إصدار تطبيق Android وiOS من المشروع](https://www.google.com/search?q=docs%2FMOBILE_RELEASE_GUIDE.md)
- [اقتصاديات العملة وإثبات الاحتياطي](https://www.google.com/search?q=docs%2FTOKENOMICS.md)
- [سياسة الأمان وقائمة ما قبل الإطلاق](https://www.google.com/search?q=SECURITY.md)

## Verified Launchpad Factories (AST Mainnet 9041993)
- `ASTTokenFactory`: `0x4A169d10b3575741814ae4859D601ec16Bb57F3d`
- `ASTNFTFactory`: `0x85b063aB101BbC9a66A34c267904a0633b3b465A`
- `ASTNFTRoyaltyFactory`: `0x65E78b2f4FA902B8Ba7b6069837cA1009f196EDf`
- `ASTMultiTokenFactory`: `0xbB16032BBB9B9Cb0a77Defc4C43338246DBa430b`
- Legacy/Deprecated (do not use): `0x614139B972d8Ef61715cf5ac780dB8B23B6F55Fa`

## Verified Super-App, Bridge Router & Pilot Launches (AST Mainnet 9041993)

| Contract | Address | Details | Status |
| --- | --- | --- | --- |
| ASTSwap | `0xbfb17dbe412D3197c5e8421356213f6CFAEF5064` | DEX (`0.30%` / `30 bps`) | Verified |
| ASTLaunchpadSale | `0x5c474Bd03f44f825a531698517739eC5a06a6B62` | Direct Sale (`1%` / `100 bps`) | Verified |
| ASTBridgeFeeRouter | `0x2126cB6D7fF00A8771287CF44301341c61ADf2A6` | `0.05%` (`30%` founder / `70%` ASTMultiSig); `bridgeTarget=address(0)` pending Hyperlane | Verified |
| ADEW (`ASTLaunchedERC20`) | `0x773957447aB638503b90862A31d913787D28adcf` | `100,000,000 ADEW` | Exact Match |
| ASTNFT (`ASTLaunchedERC721Royalty`) | `0x8Bfb6F11305777Bb6fee3A1630e4d35d9dDD90CC` | `10,000` max, `10 AST`, `5%` royalty | Exact Match |
| ADEWNFT (`ASTLaunchedERC721Royalty`) | `0x6D8d69a91C6E03417817C8ADf66624E68BC7403E` | `10,000` max, `10 AST`, `5%` royalty | Exact Match |
