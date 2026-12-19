const I18N = {
  ar: {
    dir: "rtl",
    toggle: "EN",
    subtitle: "البنية الأساسية المؤمّنة والربط متعدد المنصات",
    connect: "ربط المحفظة",
    connected: "متصل",
    disclaimerTitle: "إخلاء مسؤولية هندسي:",
    disclaimerText:
      "هذه الواجهة جاهزة للتطوير والاختبار وإصدار تطبيق الويب التقدمي (PWA). لا يتم عرض أي أسعار حقيقية أو غطاء ذهبي مدقق ما لم يتم تشغيل الخادم الخلفي وربط عقود الشبكة الرئيسية بعد التدقيق الأمني.",
    maxSupply: "الحد الأقصى للمعروض",
    circSupply: "المعروض المتداول (المُهيأ)",
    goldReserve: "احتياطي الذهب المسجل",
    status: "حالة الخادم الخلفي",
    online: "متصل",
    offline: "وضع المعاينة",
    feedsTitle: "مُجمّع أسعار المنصات (Binance • CMC • CoinGecko • CoinCap)",
    refresh: "تحديث",
    thAsset: "الأصل",
    thPrice: "السعر التوافقي (USD)",
    thDev: "الانحراف الأقصى",
    thSources: "المصادر الفعالة",
    thAnomaly: "فحص الشذوذ",
    ok: "سليم",
    warn: "تنبيه",
    contractsTitle: "العقود الذكية الأساسية (Solidity 0.8.28)",
    endpointsTitle: "نقاط النهاية الجاهزة للإدراج (CMC / CoinGecko)",
    noFeeds: "تعذر الاتصال بالخادم الخلفي. شغّل `npm run backend:start` لجلب الأسعار الحية."
  },
  en: {
    dir: "ltr",
    toggle: "AR",
    subtitle: "Hardened Foundation & Multi-Exchange Integration",
    connect: "Connect Wallet",
    connected: "Connected",
    disclaimerTitle: "Engineering Notice:",
    disclaimerText:
      "This PWA dashboard is built for development, testing, and app packaging. Live market feeds and audited gold reserves require starting the backend API and deploying audited contracts.",
    maxSupply: "Max Supply",
    circSupply: "Circulating Supply (Configured)",
    goldReserve: "Recorded Gold Reserve",
    status: "Backend Status",
    online: "Online",
    offline: "Preview Mode",
    feedsTitle: "Multi-Exchange Price Aggregator (Binance • CMC • CoinGecko • CoinCap)",
    refresh: "Refresh",
    thAsset: "Asset",
    thPrice: "Consensus Price (USD)",
    thDev: "Max Deviation",
    thSources: "Active Sources",
    thAnomaly: "Anomaly Check",
    ok: "OK",
    warn: "Alert",
    contractsTitle: "Core Smart Contracts (Solidity 0.8.28)",
    endpointsTitle: "Listing-Ready API Endpoints (CMC / CoinGecko)",
    noFeeds: "Backend unreachable. Run `npm run backend:start` to fetch live market feeds."
  }
};

let lang = "ar";

function applyLanguage() {
  const t = I18N[lang];
  document.documentElement.lang = lang;
  document.documentElement.dir = t.dir;
  document.getElementById("lang-toggle").textContent = t.toggle;
  document.getElementById("app-subtitle").textContent = t.subtitle;
  document.getElementById("disclaimer-title").textContent = t.disclaimerTitle;
  document.getElementById("disclaimer-text").textContent = t.disclaimerText;
  document.getElementById("lbl-max-supply").textContent = t.maxSupply;
  document.getElementById("lbl-circ-supply").textContent = t.circSupply;
  document.getElementById("lbl-gold-reserve").textContent = t.goldReserve;
  document.getElementById("lbl-status").textContent = t.status;
  document.getElementById("feeds-title").textContent = t.feedsTitle;
  document.getElementById("refresh-btn").textContent = t.refresh;
  document.getElementById("th-asset").textContent = t.thAsset;
  document.getElementById("th-price").textContent = t.thPrice;
  document.getElementById("th-dev").textContent = t.thDev;
  document.getElementById("th-sources").textContent = t.thSources;
  document.getElementById("th-anomaly").textContent = t.thAnomaly;
  document.getElementById("contracts-title").textContent = t.contractsTitle;
  document.getElementById("endpoints-title").textContent = t.endpointsTitle;
  const walletBtn = document.getElementById("wallet-btn");
  if (!walletBtn.dataset.connected) walletBtn.textContent = t.connect;
}

async function loadSummary() {
  const t = I18N[lang];
  const statusEl = document.getElementById("val-status");
  const tbody = document.getElementById("feeds-body");
  try {
    const res = await fetch("/api/v1/market/summary");
    if (!res.ok) throw new Error("HTTP " + res.status);
    const data = await res.json();

    statusEl.textContent = t.online;
    statusEl.classList.add("ok");

    if (data.token) {
      document.getElementById("val-max-supply").textContent =
        Number(data.token.maxSupply).toLocaleString() + " " + data.token.symbol;
      document.getElementById("val-circ-supply").textContent =
        Number(data.token.circulatingSupply).toLocaleString() + " " + data.token.symbol;
      document.getElementById("val-gold-reserve").textContent =
        Number(data.token.goldReserveOunces || 0).toLocaleString() + " oz";
    }

    tbody.innerHTML = (data.feeds || [])
      .map((f) => {
        const price = f.consensusPriceUsd != null ? "$" + Number(f.consensusPriceUsd).toLocaleString() : "—";
        const dev = f.deviationPct != null ? f.deviationPct + "%" : "—";
        const srcs = f.sourcesUsed && f.sourcesUsed.length ? f.sourcesUsed.join(", ") : "—";
        const flag = f.anomalyDetected ? t.warn : t.ok;
        return `<tr><td><strong>${f.symbol}</strong></td><td>${price}</td><td>${dev}</td><td>${srcs}</td><td>${flag}</td></tr>`;
      })
      .join("");
  } catch {
    statusEl.textContent = t.offline;
    statusEl.classList.remove("ok");
    tbody.innerHTML = `<tr><td colspan="5" class="muted center">${t.noFeeds}</td></tr>`;
  }
}

async function connectWallet() {
  const t = I18N[lang];
  const btn = document.getElementById("wallet-btn");
  if (!window.ethereum) {
    alert(lang === "ar" ? "يرجى تثبيت MetaMask أو محفظة Web3 متوافقة." : "Please install MetaMask or a compatible Web3 wallet.");
    return;
  }
  try {
    const accounts = await window.ethereum.request({ method: "eth_requestAccounts" });
    if (accounts && accounts[0]) {
      const short = accounts[0].slice(0, 6) + "..." + accounts[0].slice(-4);
      btn.textContent = `${t.connected}: ${short}`;
      btn.dataset.connected = "1";
    }
  } catch (err) {
    console.warn("Wallet connection canceled:", err);
  }
}

document.getElementById("lang-toggle").addEventListener("click", () => {
  lang = lang === "ar" ? "en" : "ar";
  applyLanguage();
  loadSummary();
});
document.getElementById("refresh-btn").addEventListener("click", loadSummary);
document.getElementById("wallet-btn").addEventListener("click", connectWallet);

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("sw.js").catch(() => {});
}

applyLanguage();
loadSummary();
