const I18N = {
  ar: {
    dir: "rtl",
    toggle: "EN",
    modeEx: "المنصة",
    modeWa: "المحفظة",
    loginBtn: "دخول",
    connectBtn: "ربط المحفظة",
    connected: "متصل",
    notConnected: "غير متصل بالمحفظة",
    estBal: "الرصيد المتصل (الشبكة الحالية)",
    qSwap: "مبادلة",
    qMarkets: "الأسواق",
    qVaults: "الخزائن",
    qGold: "احتياطي الذهب",
    qNft: "NFT",
    qAssets: "الأصول",
    fg: "مؤشر الخوف والطمع",
    apiState: "حالة الخادم الحي",
    online: "متصل",
    offline: "غير متصل",
    liveMarkets: "الأسعار التوافقية المباشرة",
    mktAll: "الكل",
    mktFav: "المفضلة ★",
    noFav: "لا توجد عملات مفضلة بعد. اضغط ★ لإضافة أي عملة.",
    noDex: "لا توجد بيانات DEX متاحة حالياً.",
    swapTitle: "حاسبة المبادلة الحية",
    swapBadge: "معاينة فورية",
    swapFrom: "من",
    swapTo: "إلى (القيمة التقديرية)",
    swapBtn: "معاينة التحويل بالأسعار الحية",
    navHome: "الرئيسية",
    navMarkets: "الأسواق",
    navSwap: "مبادلة",
    navDiscover: "اكتشف",
    navAssets: "الأصول",
    notice: "بيانات الأسعار حقيقية من CoinMarketCap وCoinGecko وKraken وCoinbase عبر الخادم الخلفي الآمن."
  },
  en: {
    dir: "ltr",
    toggle: "AR",
    modeEx: "Exchange",
    modeWa: "Wallet",
    loginBtn: "Sign In",
    connectBtn: "Connect Wallet",
    connected: "Connected",
    notConnected: "Wallet not connected",
    estBal: "Connected Balance (Current Network)",
    qSwap: "Swap",
    qMarkets: "Markets",
    qVaults: "Vaults",
    qGold: "Gold Reserve",
    qNft: "NFT",
    qAssets: "Assets",
    fg: "Fear & Greed Index",
    apiState: "Live Server Status",
    online: "Online",
    offline: "Offline",
    liveMarkets: "Live Consensus Prices",
    mktAll: "All",
    mktFav: "Favorites ★",
    noFav: "No favorites yet. Tap ★ next to any asset.",
    noDex: "No DEX pairs available right now.",
    swapTitle: "Live Swap Calculator",
    swapBadge: "Live Preview",
    swapFrom: "From",
    swapTo: "To (Estimated Value)",
    swapBtn: "Refresh Live Conversion Quote",
    navHome: "Home",
    navMarkets: "Markets",
    navSwap: "Swap",
    navDiscover: "Discover",
    navAssets: "Assets",
    notice: "Live market quotes fetched securely server-side from CoinMarketCap, CoinGecko, Kraken, and Coinbase."
  }
};

let lang = "ar";
let hideBalance = false;
let activeAccount = null;
let lastBalanceText = "0.0000 ETH";
let marketTab = "all";
let feeds = [];
let dexPairs = [];
let networksMap = {};
let pricesUsd = { USD: 1 };
let favorites = new Set(JSON.parse(localStorage.getItem("ast_favorites") || '["BTC","ETH","PAXG"]'));

function saveFavorites() {
  localStorage.setItem("ast_favorites", JSON.stringify([...favorites]));
}

function applyLang() {
  const t = I18N[lang];
  document.documentElement.lang = lang;
  document.documentElement.dir = t.dir;
  document.getElementById("lang-toggle").textContent = t.toggle;
  document.getElementById("mode-exchange").textContent = t.modeEx;
  document.getElementById("mode-wallet").textContent = t.modeWa;
  document.getElementById("open-login-btn").textContent = activeAccount ? t.connected : t.loginBtn;
  document.getElementById("home-connect-btn").textContent = activeAccount ? t.connected : t.connectBtn;
  document.getElementById("lbl-est-bal").textContent = t.estBal;
  document.getElementById("q-swap").textContent = t.qSwap;
  document.getElementById("q-markets").textContent = t.qMarkets;
  document.getElementById("q-vaults").textContent = t.qVaults;
  document.getElementById("q-gold").textContent = t.qGold;
  document.getElementById("q-nft").textContent = t.qNft;
  document.getElementById("q-assets").textContent = t.qAssets;
  document.getElementById("lbl-fg").textContent = t.fg;
  document.getElementById("lbl-api-state").textContent = t.apiState;
  document.getElementById("lbl-live-markets").textContent = t.liveMarkets;
  document.getElementById("mkt-all").textContent = t.mktAll;
  document.getElementById("mkt-fav").textContent = t.mktFav;
  document.getElementById("swap-title").textContent = t.swapTitle;
  document.getElementById("swap-badge").textContent = t.swapBadge;
  document.getElementById("lbl-from").textContent = t.swapFrom;
  document.getElementById("lbl-to").textContent = t.swapTo;
  document.getElementById("swap-action-btn").textContent = t.swapBtn;
  document.getElementById("nav-home").textContent = t.navHome;
  document.getElementById("nav-markets").textContent = t.navMarkets;
  document.getElementById("nav-swap").textContent = t.navSwap;
  document.getElementById("nav-discover").textContent = t.navDiscover;
  document.getElementById("nav-assets").textContent = t.navAssets;
  document.getElementById("home-notice").textContent = t.notice;
  renderBalance();
  renderMarkets();
}

function renderBalance() {
  const txt = hideBalance ? "******" : lastBalanceText;
  document.getElementById("home-balance").textContent = txt;
  document.getElementById("assets-balance").textContent = txt;
}

function switchTab(tabName) {
  document.querySelectorAll(".view").forEach((v) => v.classList.remove("active"));
  document.querySelectorAll(".nav-item").forEach((b) => b.classList.remove("active"));
  const view = document.getElementById(`view-${tabName}`);
  if (view) view.classList.add("active");
  const navBtn = document.querySelector(`.nav-item[data-tab="${tabName}"]`);
  if (navBtn) navBtn.classList.add("active");
  window.scrollTo({ top: 0, behavior: "smooth" });
}

function formatChange(feed) {
  const firstWithChange = (feed.quotes || []).find((q) => Number.isFinite(q.change24hPct));
  const val = firstWithChange ? Number(firstWithChange.change24hPct) : 0;
  const cls = val >= 0 ? "up" : "down";
  const sign = val >= 0 ? "+" : "";
  return `<span class="pill ${cls}">${sign}${val.toFixed(2)}%</span>`;
}

function renderHomeFeeds() {
  const el = document.getElementById("home-feed-list");
  if (!feeds.length) return;
  el.innerHTML = feeds
    .map((f) => {
      const price = f.consensusPriceUsd != null ? "$" + Number(f.consensusPriceUsd).toLocaleString() : "—";
      const srcs = (f.sourcesUsed || []).join(" • ");
      return `
        <div class="ticker-row">
          <div class="ticker-left">
            <button class="fav-btn ${favorites.has(f.symbol) ? "active" : ""}" data-fav="${f.symbol}" type="button">★</button>
            <div>
              <div class="ticker-sym">${f.symbol}/USD</div>
              <div class="muted tiny">${srcs || "—"}</div>
            </div>
          </div>
          <div class="ticker-right">
            <div class="ticker-price">${price}</div>
            ${formatChange(f)}
          </div>
        </div>`;
    })
    .join("");
  bindFavButtons(el);
}

function renderMarkets() {
  const t = I18N[lang];
  const el = document.getElementById("markets-list");
  const query = (document.getElementById("market-search").value || "").trim().toUpperCase();

  if (marketTab === "dex") {
    const filteredDex = dexPairs.filter((p) => !query || p.name.toUpperCase().includes(query));
    if (!filteredDex.length) {
      el.innerHTML = `<div class="muted center pad">${t.noDex}</div>`;
      return;
    }
    el.innerHTML = filteredDex
      .map(
        (p) => `
        <div class="ticker-row">
          <div>
            <div class="ticker-sym">${p.name}</div>
            <div class="muted tiny">${p.dex} • ${p.network}</div>
          </div>
          <div class="ticker-right">
            <div class="ticker-price">$${Number(p.volume24hUsd).toLocaleString()}</div>
            <div class="muted tiny">Liq: $${Number(p.liquidityUsd).toLocaleString()}</div>
          </div>
        </div>`
      )
      .join("");
    return;
  }

  let list = feeds.filter((f) => !query || f.symbol.includes(query));
  if (marketTab === "fav") {
    list = list.filter((f) => favorites.has(f.symbol));
    if (!list.length) {
      el.innerHTML = `<div class="muted center pad">${t.noFav}</div>`;
      return;
    }
  }

  el.innerHTML = list
    .map((f) => {
      const price = f.consensusPriceUsd != null ? "$" + Number(f.consensusPriceUsd).toLocaleString() : "—";
      const dev = f.deviationPct != null ? `Δ ${f.deviationPct}%` : "";
      return `
        <div class="ticker-row">
          <div class="ticker-left">
            <button class="fav-btn ${favorites.has(f.symbol) ? "active" : ""}" data-fav="${f.symbol}" type="button">★</button>
            <div>
              <div class="ticker-sym">${f.symbol}/USD</div>
              <div class="muted tiny">${(f.sourcesUsed || []).join(", ")} ${dev}</div>
            </div>
          </div>
          <div class="ticker-right">
            <div class="ticker-price">${price}</div>
            ${formatChange(f)}
          </div>
        </div>`;
    })
    .join("");
  bindFavButtons(el);
}

function bindFavButtons(container) {
  container.querySelectorAll(".fav-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      const sym = btn.dataset.fav;
      if (favorites.has(sym)) favorites.delete(sym);
      else favorites.add(sym);
      saveFavorites();
      renderHomeFeeds();
      renderMarkets();
    });
  });
}

function updateSwapQuote() {
  const from = document.getElementById("swap-from").value;
  const to = document.getElementById("swap-to").value;
  const amount = Number(document.getElementById("swap-amount").value || 0);
  const pFrom = pricesUsd[from];
  const pTo = pricesUsd[to];
  const outEl = document.getElementById("swap-output");
  const rateEl = document.getElementById("swap-rate");

  if (!pFrom || !pTo || !Number.isFinite(amount)) {
    outEl.textContent = "—";
    rateEl.textContent = "—";
    return;
  }

  const rate = pFrom / pTo;
  const result = amount * rate;
  outEl.textContent = result.toLocaleString(undefined, { maximumFractionDigits: to === "USD" ? 2 : 6 });
  rateEl.textContent = `1 ${from} ≈ ${rate.toLocaleString(undefined, { maximumFractionDigits: to === "USD" ? 2 : 6 })} ${to}`;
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
    // ignore
  }
}

async function loadAllData() {
  const t = I18N[lang];
  const statusEl = document.getElementById("home-status");
  try {
    const [sumRes, fgRes, dexRes] = await Promise.all([
      fetch("/api/v1/market/summary"),
      fetch("/api/v1/market/fear-greed").catch(() => null),
      fetch("/api/v1/market/dex-pairs?limit=10").catch(() => null)
    ]);

    if (!sumRes.ok) throw new Error("Summary HTTP " + sumRes.status);
    const sum = await sumRes.json();
    statusEl.textContent = t.online;
    statusEl.classList.add("ok");

    feeds = sum.feeds || [];
    feeds.forEach((f) => {
      if (f.consensusPriceUsd > 0) pricesUsd[f.symbol] = f.consensusPriceUsd;
    });

    if (sum.token) {
      document.getElementById("a-max-val").textContent =
        Number(sum.token.maxSupply).toLocaleString() + " " + sum.token.symbol;
      document.getElementById("a-circ-val").textContent =
        Number(sum.token.circulatingSupply).toLocaleString() + " " + sum.token.symbol;
      document.getElementById("disc-gold-oz").textContent =
        Number(sum.token.goldReserveOunces || 0).toLocaleString() + " oz";
      document.getElementById("a-gold-val").textContent =
        "$" + Number(sum.estimatedReserveValueUsd || 0).toLocaleString();
    }

    if (fgRes && fgRes.ok) {
      const fg = await fgRes.json();
      document.getElementById("home-fg").textContent = fg.available
        ? `${fg.value}/100 (${fg.classification})`
        : "—";
    }

    if (dexRes && dexRes.ok) {
      const dx = await dexRes.json();
      dexPairs = dx.available && Array.isArray(dx.pairs) ? dx.pairs : [];
    }

    renderHomeFeeds();
    renderMarkets();
    updateSwapQuote();
  } catch {
    statusEl.textContent = t.offline;
    statusEl.classList.remove("ok");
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
    const net = networksMap[decId];
    lastBalanceText = `${bal.toFixed(4)} ${net?.symbol || "ETH"}`;
    document.getElementById("a-net-val").textContent = net?.name || `Chain ${decId}`;
    renderBalance();
  } catch {
    // ignore
  }
}

async function connectWallet() {
  const t = I18N[lang];
  if (!window.ethereum) {
    alert(lang === "ar" ? "يرجى تثبيت MetaMask أو محفظة Web3 متوافقة." : "Please install MetaMask or a compatible Web3 wallet.");
    return;
  }
  try {
    const accounts = await window.ethereum.request({ method: "eth_requestAccounts" });
    if (accounts && accounts[0]) {
      activeAccount = accounts[0];
      const short = activeAccount.slice(0, 6) + "..." + activeAccount.slice(-4);
      document.getElementById("home-wallet-status").textContent = `${t.connected}: ${short}`;
      document.getElementById("assets-addr").textContent = activeAccount;
      document.getElementById("copy-addr-btn").hidden = false;
      document.getElementById("login-modal").classList.add("hidden");
      applyLang();
      await refreshBalance();
    }
  } catch (err) {
    console.warn("Wallet canceled:", err);
  }
}

async function switchWalletNetwork(chainId) {
  const net = networksMap[String(chainId)];
  document.getElementById("a-net-val").textContent = net?.name || `Chain ${chainId}`;
  if (!window.ethereum || !net) return;
  try {
    await window.ethereum.request({
      method: "wallet_switchEthereumChain",
      params: [{ chainId: net.hexId }]
    });
    await refreshBalance();
  } catch (err) {
    if (err.code === 4902 && net.rpc) {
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
    }
  }
}

// Event bindings
document.querySelectorAll(".nav-item").forEach((b) =>
  b.addEventListener("click", () => switchTab(b.dataset.tab))
);
document.querySelectorAll(".quick-item").forEach((b) =>
  b.addEventListener("click", () => switchTab(b.dataset.goto))
);
document.getElementById("mode-exchange").addEventListener("click", () => {
  document.getElementById("mode-exchange").classList.add("active");
  document.getElementById("mode-wallet").classList.remove("active");
  switchTab("home");
});
document.getElementById("mode-wallet").addEventListener("click", () => {
  document.getElementById("mode-wallet").classList.add("active");
  document.getElementById("mode-exchange").classList.remove("active");
  switchTab("assets");
});
document.querySelectorAll(".sub-tab").forEach((b) =>
  b.addEventListener("click", () => {
    document.querySelectorAll(".sub-tab").forEach((x) => x.classList.remove("active"));
    b.classList.add("active");
    marketTab = b.dataset.mkt;
    renderMarkets();
  })
);
document.getElementById("market-search").addEventListener("input", renderMarkets);
document.getElementById("swap-from").addEventListener("change", updateSwapQuote);
document.getElementById("swap-to").addEventListener("change", updateSwapQuote);
document.getElementById("swap-amount").addEventListener("input", updateSwapQuote);
document.getElementById("swap-flip").addEventListener("click", () => {
  const f = document.getElementById("swap-from");
  const t = document.getElementById("swap-to");
  const tmp = f.value;
  f.value = t.value;
  t.value = tmp;
  updateSwapQuote();
});
document.getElementById("swap-action-btn").addEventListener("click", loadAllData);
document.getElementById("eye-toggle").addEventListener("click", () => {
  hideBalance = !hideBalance;
  renderBalance();
});
document.getElementById("lang-toggle").addEventListener("click", () => {
  lang = lang === "ar" ? "en" : "ar";
  applyLang();
});
document.getElementById("refresh-home").addEventListener("click", loadAllData);
document.getElementById("network-select").addEventListener("change", (e) =>
  switchWalletNetwork(e.target.value)
);
document.getElementById("assets-switch-net-btn").addEventListener("click", () =>
  switchWalletNetwork(document.getElementById("network-select").value)
);
document.getElementById("home-connect-btn").addEventListener("click", connectWallet);
document.getElementById("assets-connect-btn").addEventListener("click", connectWallet);
document.getElementById("modal-wallet-btn").addEventListener("click", connectWallet);
document.getElementById("open-login-btn").addEventListener("click", () =>
  document.getElementById("login-modal").classList.remove("hidden")
);
document.getElementById("close-login-btn").addEventListener("click", () =>
  document.getElementById("login-modal").classList.add("hidden")
);
document.getElementById("copy-addr-btn").addEventListener("click", async () => {
  if (activeAccount && navigator.clipboard) {
    await navigator.clipboard.writeText(activeAccount);
    alert(lang === "ar" ? "تم نسخ العنوان" : "Address copied");
  }
});

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("sw.js").catch(() => {});
}

applyLang();
loadNetworks();
loadAllData();

/* === V3.3 Assets Sub-Tabs, Filters, Allocation & Supabase Auth Wiring === */
(() => {
  const safeGet = (id) => document.getElementById(id);

  // Assets sub-tabs
  document.querySelectorAll("#assets-subtabs .subtab").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.dataset.asub;
      document.querySelectorAll("#assets-subtabs .subtab").forEach((b) => b.classList.toggle("active", b === btn));
      document.querySelectorAll("#view-assets .assets-panel").forEach((p) => {
        p.classList.toggle("active", p.dataset.apanel === target);
      });
    });
  });

  // Asset filter pills
  document.querySelectorAll("#asset-filters .pill").forEach((btn) => {
    btn.addEventListener("click", () => {
      document.querySelectorAll("#asset-filters .pill").forEach((b) => b.classList.toggle("active", b === btn));
    });
  });

  // Quick actions routing
  const qaConvert = safeGet("qa-convert");
  if (qaConvert) {
    qaConvert.addEventListener("click", () => {
      const swapBtn = document.querySelector('.nav-item[data-tab="swap"]');
      if (swapBtn) swapBtn.click();
    });
  }
  const qaEarn = safeGet("qa-earn");
  if (qaEarn) {
    qaEarn.addEventListener("click", () => {
      const earnSub = document.querySelector('#assets-subtabs .subtab[data-asub="earn"]');
      if (earnSub) earnSub.click();
    });
  }
  const qaDeposit = safeGet("qa-deposit");
  if (qaDeposit) {
    qaDeposit.addEventListener("click", () => {
      const connectBtn = safeGet("assets-connect-btn");
      if (connectBtn) connectBtn.click();
    });
  }
  const qaSend = safeGet("qa-send");
  if (qaSend) {
    qaSend.addEventListener("click", () => {
      const fundingSub = document.querySelector('#assets-subtabs .subtab[data-asub="funding"]');
      if (fundingSub) fundingSub.click();
    });
  }

  // Eye privacy toggle synced with main balance display
  const eyeBtn = safeGet("assets-eye-btn");
  let hiddenBal = false;
  let savedBalText = "";
  if (eyeBtn) {
    eyeBtn.addEventListener("click", () => {
      const balEl = safeGet("assets-balance");
      if (!balEl) return;
      hiddenBal = !hiddenBal;
      if (hiddenBal) {
        savedBalText = balEl.textContent;
        balEl.textContent = "******";
      } else if (savedBalText) {
        balEl.textContent = savedBalText;
      }
    });
  }

  // Supabase Auth modal wiring
  let authMode = "signin";
  const badge = safeGet("auth-provider-badge");
  const signedInBox = safeGet("auth-signed-in");
  const signedOutBox = safeGet("auth-signed-out");
  const userEmailEl = safeGet("auth-user-email");
  const passWrap = safeGet("auth-pass-wrap");
  const submitBtn = safeGet("auth-submit-btn");
  const feedback = safeGet("auth-feedback");
  const form = safeGet("auth-form");
  const emailInput = safeGet("auth-email");
  const passInput = safeGet("auth-password");
  const googleBtn = safeGet("auth-google-btn");
  const signOutBtn = safeGet("auth-signout-btn");

  function setFeedback(msg, kind = "") {
    if (!feedback) return;
    feedback.textContent = msg;
    feedback.className = "auth-feedback tiny" + (kind ? " " + kind : "");
  }

  function updateAuthModeUI() {
    if (!passWrap || !submitBtn) return;
    passWrap.classList.toggle("hidden", authMode === "magic");
    if (passInput) passInput.required = authMode !== "magic";
    if (authMode === "signin") submitBtn.textContent = "تسجيل الدخول عبر Supabase";
    else if (authMode === "signup") submitBtn.textContent = "إنشاء حساب جديد";
    else submitBtn.textContent = "إرسال رابط دخول سريع";
  }

  document.querySelectorAll(".auth-tab").forEach((tab) => {
    tab.addEventListener("click", () => {
      authMode = tab.dataset.authtab || "signin";
      document.querySelectorAll(".auth-tab").forEach((t) => t.classList.toggle("active", t === tab));
      setFeedback("");
      updateAuthModeUI();
    });
  });

  function renderAuthState(st) {
    if (!badge || !signedInBox || !signedOutBox) return;
    if (st.enabled) {
      badge.textContent = "متصل بمزوّد Supabase Auth • المزامنة السحابية جاهزة";
      badge.classList.add("ready");
    } else {
      badge.textContent = "الوضع المحلي مفعّل — أضف SUPABASE_URL و SUPABASE_ANON_KEY في Render لتفعيل الحسابات السحابية.";
      badge.classList.remove("ready");
    }

    if (st.user && st.user.email) {
      signedInBox.classList.remove("hidden");
      signedOutBox.classList.add("hidden");
      if (userEmailEl) userEmailEl.textContent = st.user.email;
    } else {
      signedInBox.classList.add("hidden");
      signedOutBox.classList.remove("hidden");
    }
  }

  window.addEventListener("ast:auth-change", async (e) => {
    renderAuthState(e.detail || {});
    if (e.detail && e.detail.user && window.ASTAuth) {
      const cloudFavs = await window.ASTAuth.loadCloudFavorites();
      if (Array.isArray(cloudFavs) && cloudFavs.length > 0) {
        try {
          const local = JSON.parse(localStorage.getItem("ast_favorites") || "[]");
          const merged = Array.from(new Set([...local, ...cloudFavs]));
          localStorage.setItem("ast_favorites", JSON.stringify(merged));
        } catch {
          /* ignore */
        }
      }
    }
  });

  if (form) {
    form.addEventListener("submit", async (e) => {
      e.preventDefault();
      if (!window.ASTAuth) return;
      const email = (emailInput?.value || "").trim();
      const password = passInput?.value || "";
      if (!email) return;
      try {
        setFeedback("جارٍ المعالجة...");
        if (authMode === "signin") {
          await window.ASTAuth.signIn(email, password);
          setFeedback("تم تسجيل الدخول بنجاح.", "ok");
        } else if (authMode === "signup") {
          await window.ASTAuth.signUp(email, password);
          setFeedback("تم إنشاء الحساب. تحقق من بريدك لتأكيد التفعيل إن طُلب.", "ok");
        } else {
          await window.ASTAuth.sendMagicLink(email);
          setFeedback("تم إرسال رابط الدخول السريع إلى بريدك.", "ok");
        }
      } catch (err) {
        if (String(err.message) === "SUPABASE_NOT_CONFIGURED") {
          setFeedback("يرجى إضافة متغيرات Supabase في Render أولاً.", "err");
        } else {
          setFeedback(String(err.message || "تعذر إتمام الطلب"), "err");
        }
      }
    });
  }

  if (googleBtn) {
    googleBtn.addEventListener("click", () => {
      if (!window.ASTAuth) return;
      try {
        window.ASTAuth.signInWithGoogle();
      } catch {
        setFeedback("أضف متغيرات Supabase وفعّل مزوّد Google في لوحة Supabase أولاً.", "err");
      }
    });
  }

  if (signOutBtn) {
    signOutBtn.addEventListener("click", async () => {
      if (!window.ASTAuth) return;
      await window.ASTAuth.signOut();
      setFeedback("تم تسجيل الخروج.", "ok");
    });
  }

  updateAuthModeUI();
  if (window.ASTAuth) {
    window.ASTAuth.init();
  }
})();
