# بوابة AST Network Connect (Thirdweb v5: بريد • Google • محفظة مدمجة • 500+ محفظة)

هذا المشروع جاهز للتشغيل الفوري ومضبوط بـ **`Client ID`** العام الخاص بك:
`7d48e269d5dac35f55ba4d6bbf69b3f5`

*(ملاحظة أمنية: `Client ID` معرّف عام للواجهة الأمامية فقط، ولا يحتوي هذا المشروع على أي `Secret Key`.)*

## الميزات الجاهزة
- **بريد إلكتروني + Google + Passkey + X + Apple + Discord** مع إنشاء **محفظة مدمجة (`In-App Wallet`)** تلقائيًا للمستخدمين الجدد.
- ربط المحافظ الخارجية: **MetaMask، Trust Wallet، Binance Web3، Rabby، Coinbase Wallet، OKX Web3** وأكثر من 500 محفظة.
- مهيّأ على **Ethereum Sepolia (`11155111`)** مع رمز **`ASTToken`** (`0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd`) والشعار الذهبي الرسمي.

## طريقة النشر السريع على Render (Static Site مجانًا)
1. ارفع هذا المجلد داخل مستودعك (مثلًا في مجلد `connect-app/`).
2. في **Render** أنشئ خدمة **`Static Site`** جديدة من نفس المستودع:
   - **Root Directory:** `connect-app`
   - **Build Command:** `npm install && npm run build`
   - **Publish Directory:** `dist`
3. أضف رابط الموقع الناتج في خانة **`Allowed Domains`** داخل لوحة **thirdweb.com**.
