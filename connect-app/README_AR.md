# AST Network Connect Portal (Thirdweb v5)

بوابة ربط المحافظ الرسمية لشبكة **AST Network**:
- **بوابة المحفظة:** `https://connect.astnetwork.online`
- **المنصة الرئيسية:** `https://app.astnetwork.online`
- **الشبكة النشطة حالياً:** Ethereum Sepolia (`11155111`)
- **عقد `ASTToken` (0% Tax):** `0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd`
- **الشبكة السيادية القادمة:** AST Network QBFT (`9041993`)

## هيكل المجلد
- `public/icon-256.png` — شعار AST Network الرسمي (`256x256`)
- `index.html` — الصفحة الأساسية مع الأيقونة المحلية `/icon-256.png`
- `src/App.jsx` — واجهة Thirdweb v5 (`inAppWallet` + 500+ محفظة خارجية)
- `src/main.jsx` — نقطة تشغيل React
- `package.json` و `vite.config.js` — إعدادات البناء عبر Vite
