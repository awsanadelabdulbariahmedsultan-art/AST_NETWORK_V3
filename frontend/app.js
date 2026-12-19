const I18N = {
  ar: {
    dir: "rtl",
    toggle: "EN",
    subtitle: "البنية المؤمّنة • الأسعار التوافقية • متعدد الشبكات",
    connect: "ربط المحفظة",
    connected: "متصل",
    disclaimerTitle: "إخلاء مسؤولية هندسي:",
    disclaimerText:
      "هذه الواجهة جاهزة للويب وتطبيقات الهاتف والحاسوب (PWA). تعرض الأسعار التوافقية من CoinMarketCap وCoinGecko وKraken وCoinbase بشكل آمن من الخادم الخلفي.",
    maxSupply: "الحد الأقصى للمعروض",
    circSupply: "المعروض المتداول (المُهيأ)",
    fearGreed: "مؤشر الخوف والطمع (CMC)",
    walletBal: "رصيد المحفظة المتصلة",
    online: "متصل",
    offline: "وضع المعاينة",
    feedsTitle: "مُجمّع الأسعار التوافقي (CMC • CoinGecko • Kraken • Coinbase)",
    refresh: "تحديث",
    thAsset: "الأصل",
    thPrice: "السعر التوافقي (USD)",
    thDev: "الانحراف الأقصى",
    thSources: "المصادر الفعالة",
    thAnomaly: "فحص الشذوذ",
    dexTitle: "أعلى أزواج السيولة اللامركزية (DEX Pairs — CMC v4)",
    thPair: "الزوج",
    thDex: "المنصة",
    thNet: "الشبكة",
    thVol: "حجم 24 ساعة",
    thLiq: "السيولة",
    ok: "سليم",
    warn: "تنبيه",
    noDex: "أضف CMC_API_KEY في الخادم لعرض أزواج DEX الحية.",
    noFeeds: "تعذر الاتصال بالخادم الخلفي."
  },
  en: {
    dir: "ltr",
    toggle: "AR",
    subtitle: "Hardened Foundation • Consensus Pricing • Multi-Chain",
    connect: "Connect Wallet",
    connected: "Connected",
    disclaimerTitle: "Engineering Notice:",
    disclaimerText:
      "This PWA runs on web, mobile, and desktop. Consensus prices are fetched securely server-side from CoinMarketCap, CoinGecko, Kraken, and Coinbase.",
    maxSupply: "Max Supply",
    circSupply: "Circulating Supply (Configured)",
    fearGreed: "Fear & Greed Index (CMC)",
    walletBal: "Connected Wallet Balance",
    online: "Online",
    offline: "Preview Mode",
    feedsTitle: "Consensus Price Aggregator (CMC • CoinGecko • Kraken • Coinbase)",
    refresh: "Refresh",
    thAsset: "Asset",
    thPrice: "Consensus Price (USD)",
    thDev: "Max Deviation",
    thSources: "Active Sources",
    thAnomaly: "Anomaly Check",
    dexTitle: "Top DEX Spot Pairs (CMC v4)",
    thPair: "Pair",
    thDex: "DEX",
    thNet: "Network",
    thVol: "24h Volume",
    thLiq: "Liquidity",
    ok: "OK",
    warn: "Alert",
    noDex: "Configure CMC_API_KEY on the backend to load live DEX pairs.",
    noFeeds: "Backend server unreachable."
  }
};

let lang = "ar";
let networksMap = {};
let activeAccount = null;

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
  document.getElementById("lbl-fear-greed").textContent = t.fearGreed;
  document.getElementById("lbl-wallet-bal").textContent = t.walletBal;
  document.getElementById("feeds-title").textContent = t.feedsTitle;
  document.getElementById("refresh-btn").textContent = t.refresh;
  document.getElementById("th-asset").textContent = t.thAsset;
  document.getElementById("th-price").textContent = t.thPrice;
  document.getElementById("th-dev").textContent = t.thDev;
  document.getElementById("th-sources").textContent = t.thSources;
  document.getElementById("th-anomaly").textContent = t.thAnomaly;
  document.getElementById("dex-title").textContent = t.dexTitle;
  document.getElementById("th-pair").textContent = t.thPair;
  document.getElementById("th-dex").textContent = t.thDex;
  document.getElementById("th-net").textContent = t.thNet;
  document.getElementById("th-vol").textContent = t.thVol;
  document.getElementById("th-liq").textContent = t.thLiq;
  const walletBtn = document.getElementById("wallet-btn");
  if (!activeAccount) walletBtn.textContent = t.connect;
}

async function loadNetworks() {
  try {
    const res = await fetch("/api/v1/networks");
    if (!res.ok) return;
    const data = await res.json();
    (data.networks || []).forEach((n) => {
      networksMap[String(n.chainId)] = n;
    });
  } catch {
    // Keep default options
  }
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
      document.getElementById("val-gold-usd").textContent =
        "$" + Number(data.estimatedReserveValueUsd || 0).toLocaleString();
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

async function loadFearAndGreed() {
  const el = document.getElementById("val-fear-greed");
  try {
    const res = await fetch("/api/v1/market/fear-greed");
    const data = await res.json();
    if (data.available) {
      el.textContent = `${data.value}/100 (${data.classification})`;
    } else {
      el.textContent = "—";
    }
  } catch {
    el.textContent = "—";
  }
}

async function loadDexPairs() {
  const t = I18N[lang];
  const tbody = document.getElementById("dex-body");
  try {
    const res = await fetch("/api/v1/market/dex-pairs?limit=5");
    const data = await res.json();
    if (!data.available || !data.pairs || !data.pairs.length) {
      tbody.innerHTML = `<tr><td colspan="5" class="muted center">${t.noDex}</td></tr>`;
      return;
    }
    tbody.innerHTML = data.pairs
      .map(
        (p) =>
          `<tr><td><strong>${p.name}</strong></td><td>${p.dex}</td><td>${p.network}</td><td>$${Number(
            p.volume24hUsd
          ).toLocaleString()}</td><td>$${Number(p.liquidityUsd).toLocaleString()}</td></tr>`
      )
      .join("");
  } catch {
    tbody.innerHTML = `<tr><td colspan="5" class="muted center">${t.noDex}</td></tr>`;
  }
}

async function refreshBalance() {
  if (!window.ethereum || !activeAccount) return;
  try {
    const chainIdHex = await window.ethereum.request({ method: "eth_chainId" });
    const balHex = await window.ethereum.request({
      method: "eth_getBalance",
      params: [activeAccount, "latest"]
    });
    const bal = Number(BigInt(balHex)) / 1e18;
    const decId = String(parseInt(chainIdHex, 16));
    const sym = networksMap[decId]?.symbol || "ETH";
    document.getElementById("val-wallet-bal").textContent = `${bal.toFixed(4)} ${sym}`;
  } catch {
    document.getElementById("val-wallet-bal").textContent = "—";
  }
}

async function switchWalletNetwork(chainId) {
  const net = networksMap[String(chainId)];
  if (!window.ethereum || !net) return;
  try {
    await window.ethereum.request({
      method: "wallet_switchEthereumChain",
      params: [{ chainId: net.hexId }]
    });
    await refreshBalance();
  } catch (err) {
    if (err.code === 4902 && net.rpc) {
      try {
        await window.ethereum.request({
          method: "wallet_addEthereumChain",
          params: [
            {
              chainId: net.hexId,
              chainName: net.name,
              nativeCurrency: { name: net.symbol, symbol: net.symbol, decimals: 18 },
              rpcUrls: [net.rpc],
              blockExplorerUrls: net.explorer ? [net.explorer] : []
            }
          ]
        });
        await refreshBalance();
      } catch (addErr) {
        console.warn("Add chain failed:", addErr);
      }
    }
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
      activeAccount = accounts[0];
      const short = activeAccount.slice(0, 6) + "..." + activeAccount.slice(-4);
      btn.textContent = `${t.connected}: ${short}`;
      await refreshBalance();
    }
  } catch (err) {
    console.warn("Wallet connection canceled:", err);
  }
}

document.querySelectorAll(".tab").forEach((btn) => {
  btn.addEventListener("click", () => {
    document.querySelectorAll(".tab").forEach((b) => b.classList.remove("active"));
    document.querySelectorAll(".tab-panel").forEach((p) => p.classList.add("hidden"));
    btn.classList.add("active");
    document.getElementById(`panel-${btn.dataset.tab}`).classList.remove("hidden");
  });
});

document.getElementById("lang-toggle").addEventListener("click", () => {
  lang = lang === "ar" ? "en" : "ar";
  applyLanguage();
  loadSummary();
  loadDexPairs();
});

document.getElementById("network-select").addEventListener("change", (e) => {
  switchWalletNetwork(e.target.value);
});

document.getElementById("refresh-btn").addEventListener("click", () => {
  loadSummary();
  loadFearAndGreed();
  loadDexPairs();
  refreshBalance();
});

document.getElementById("wallet-btn").addEventListener("click", connectWallet);

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("sw.js").catch(() => {});
}

applyLanguage();
loadNetworks();
loadSummary();
loadFearAndGreed();
loadDexPairs();
