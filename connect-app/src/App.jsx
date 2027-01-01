import MyAssetsPanel from "./MyAssetsPanel";
import GlobalMarketsPanel from "./GlobalMarketsPanel";
import LaunchpadStudio from "./LaunchpadStudio.jsx";
import SuperAppTabs from "./SuperAppTabs.jsx";
import ThemeSwitcher from "./ThemeSwitcher.jsx";
import React, { useEffect, useState } from "react";
import { createThirdwebClient } from "thirdweb";
import { sepolia } from "thirdweb/chains";
import {
  ConnectButton,
  darkTheme,
  useActiveAccount,
  useWalletBalance,
} from "thirdweb/react";
import { inAppWallet, createWallet } from "thirdweb/wallets";

// Public frontend Client ID (protected by Domain Restrictions on thirdweb.com)
const THIRDWEB_CLIENT_ID =
  import.meta.env.VITE_THIRDWEB_CLIENT_ID || "7d48e269d5dac35f55ba4d6bbf69b3f5";

const AST_LOGO_URL = "/icon-256.png";
const AST_TOKEN_SEPOLIA = "0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd";
const BACKEND_HEALTH_URL = "https://app.astnetwork.online/api/health";

const VERIFIED_CONTRACTS = [
  {
    name: "ASTMultiSig",
    addr: "0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd",
    roleAr: "خزينة الحوكمة متعددة التوقيعات",
    roleEn: "Multi-Signature Governance Treasury",
  },
  {
    name: "ASTToken",
    addr: "0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd",
    roleAr: "عملة الشبكة (9,041,993,000 | 0% ضريبة)",
    roleEn: "Fixed Supply Token (9,041,993,000 | 0% Tax)",
  },
  {
    name: "GoldPriceOracle",
    addr: "0x8bDedD82A0c22436A7052244801d92dAf31d9412",
    roleAr: "أوراكل تسعير الذهب",
    roleEn: "Gold Price Oracle",
  },
  {
    name: "ASTGoldTreasury",
    addr: "0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4",
    roleAr: "خزينة احتياطي الذهب",
    roleEn: "Gold Reserve Treasury",
  },
  {
    name: "ASTVaultsManager",
    addr: "0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108",
    roleAr: "مدير الخزائن الذكية",
    roleEn: "Smart Vaults Manager",
  },
  {
    name: "ASACollection",
    addr: "0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3",
    roleAr: "مجموعة NFT الرسمية",
    roleEn: "Official NFT Collection",
  },
];

const client = createThirdwebClient({
  clientId: THIRDWEB_CLIENT_ID,
});

const wallets = [
  inAppWallet({
    auth: {
      options: ["email", "google", "passkey", "x", "apple", "discord"],
    },
    metadata: {
      name: "AST Network",
      image: { src: AST_LOGO_URL, width: 100, height: 100 },
    },
  }),
  createWallet("io.metamask"),
  createWallet("com.trustwallet.app"),
  createWallet("com.binance"),
  createWallet("io.rabby"),
  createWallet("com.coinbase.wallet"),
  createWallet("com.okex.wallet"),
];

const astTheme = darkTheme({
  colors: {
    modalBg: "#0b0f17",
    borderColor: "rgba(212,175,55,0.28)",
    accentText: "#d4af37",
    primaryButtonBg: "#d4af37",
    primaryButtonText: "#080c14",
    secondaryButtonBg: "#121826",
    secondaryButtonText: "#f3f6fa",
    connectedButtonBg: "#121826",
    connectedButtonBgHover: "#182135",
  },
});

const COPY = {
  ar: {
    platform: "المنصة",
    wallet: "المحفظة",
    home: "الرئيسية",
    markets: "الأسواق",
    assets: "الأصول",
    discover: "اكتشف",
    connectFull: "دخول / ربط المحفظة (Google • بريد • +500 محفظة)",
    connectedBalance: "الرصيد المتصل (AST Network • 9041993)",
    notConnected: "سجّل الدخول أو اربط محفظتك لعرض رصيدك الفعلي والإرسال/الاستلام.",
    livePrices: "الأسعار المباشرة (CoinGecko)",
    refresh: "تحديث",
    apiOnline: "الخادم متصل",
    apiStandby: "وضع العرض المباشر",
    searchPh: "ابحث عن عملة (PAXG, BTC, ETH, BNB)...",
    walletAddr: "عنوان المحفظة المتصلة",
    connected: "متصل ✓",
    copyAddr: "نسخ العنوان",
    copied: "تم النسخ ✓",
    addMetaMask: "إضافة AST لـ MetaMask",
    walletActionsHint: "لـ Send / Receive / Transactions / View Assets اضغط زر عنوان محفظتك بالأعلى.",
    tokenSummary: "ملخص رمز الشبكة (AST)",
    maxSupply: "الحد الأقصى الثابت",
    transferTax: "ضريبة التحويل",
    activeNet: "الشبكة النشطة",
    plannedNet: "الشبكة السيادية النشطة",
    eco: "المنظومة",
    bridge: "الجسر",
    devs: "المطورون",
    exactMatch: "Exact Match ✓",
    viewExplorer: "عرض في Etherscan",
    bridgeTitle: "جسر Hyperlane (معاينة ما قبل الإطلاق)",
    bridgeNote: "رسم الجسر المخطط 0.20% يُحوّل إلى خزينة ASTMultiSig — التنفيذ متاح بعد إطلاق شبكة 9041993.",
    amountAst: "المبلغ (AST)",
    feeLbl: "رسم الجسر (0.20%)",
    netLbl: "الصافي المستلم",
    bridgeDisabled: "متاح بعد إطلاق الشبكة السيادية (9041993)",
    devSpecs: "المواصفات التقنية والمجتمع",
    quickAssets: "الأصول",
    quickMarkets: "الأسواق",
    quickBridge: "الجسر",
    quickContracts: "العقود",
  },
  en: {
    platform: "Platform",
    wallet: "Wallet",
    home: "Home",
    markets: "Markets",
    assets: "Assets",
    discover: "Discover",
    connectFull: "Sign In / Connect (Google • Email • 500+ Wallets)",
    connectedBalance: "Connected Balance (AST Network • 9041993)",
    notConnected: "Sign in or connect your wallet to view real balances and send/receive.",
    livePrices: "Live Prices (CoinGecko)",
    refresh: "Refresh",
    apiOnline: "API Connected",
    apiStandby: "Live Market Feed",
    searchPh: "Search asset (PAXG, BTC, ETH, BNB)...",
    walletAddr: "Connected Wallet Address",
    connected: "Connected ✓",
    copyAddr: "Copy Address",
    copied: "Copied ✓",
    addMetaMask: "Add AST to MetaMask",
    walletActionsHint: "Tap your wallet button at the top for Send / Receive / Transactions / View Assets.",
    tokenSummary: "AST Token Summary",
    maxSupply: "Fixed Max Supply",
    transferTax: "Transfer Tax",
    activeNet: "Active Testnet",
    plannedNet: "Live Sovereign Mainnet",
    eco: "Ecosystem",
    bridge: "Bridge",
    devs: "Developers",
    exactMatch: "Exact Match ✓",
    viewExplorer: "View on Etherscan",
    bridgeTitle: "Hyperlane Bridge (Pre-Launch Preview)",
    bridgeNote: "Planned 0.20% fee routes to ASTMultiSig — execution unlocks once Hyperlane Warp Route deploys on Chain ID 9041993.",
    amountAst: "Amount (AST)",
    feeLbl: "Bridge Fee (0.20%)",
    netLbl: "Estimated Received",
    bridgeDisabled: "Unlocks after Hyperlane Bridge deployment",
    devSpecs: "Technical Specs & Community",
    quickAssets: "Assets",
    quickMarkets: "Markets",
    quickBridge: "Bridge",
    quickContracts: "Contracts",
  },
};

export default function App() {
  const account = useActiveAccount();
  const [lang, setLang] = useState("ar");
  const [tab, setTab] = useState("home"); // home | markets | assets | discover
  const [subtab, setSubtab] = useState("eco"); // eco | bridge | devs
  const [copiedKey, setCopiedKey] = useState("");
  const [search, setSearch] = useState("");
  const [bridgeAmt, setBridgeAmt] = useState("1000");
  const [prices, setPrices] = useState([]);
  const [loadingPrices, setLoadingPrices] = useState(false);
  const [apiOk, setApiOk] = useState(false);

  const t = COPY[lang];

  // Keep HTML dir & lang synced
  useEffect(() => {
    document.documentElement.lang = lang;
    document.documentElement.dir = lang === "ar" ? "rtl" : "ltr";
  }, [lang]);

  // Live on-chain Sepolia balances for the connected wallet
  const { data: ethBal } = useWalletBalance({
    chain: sepolia,
    address: account?.address,
    client,
  });

  const { data: astBal } = useWalletBalance({
    chain: sepolia,
    address: account?.address,
    client,
    tokenAddress: AST_TOKEN_SEPOLIA,
  });

  const fetchPrices = async () => {
    setLoadingPrices(true);
    try {
      const res = await fetch(
        "https://api.coingecko.com/api/v3/simple/price?ids=pax-gold,bitcoin,ethereum,binancecoin&vs_currencies=usd&include_24hr_change=true"
      );
      if (res.ok) {
        const d = await res.json();
        setPrices([
          { sym: "PAXG/USD", name: "PAX Gold", price: d["pax-gold"]?.usd ?? 0, chg: d["pax-gold"]?.usd_24h_change ?? 0 },
          { sym: "BTC/USD", name: "Bitcoin", price: d.bitcoin?.usd ?? 0, chg: d.bitcoin?.usd_24h_change ?? 0 },
          { sym: "ETH/USD", name: "Ethereum", price: d.ethereum?.usd ?? 0, chg: d.ethereum?.usd_24h_change ?? 0 },
          { sym: "BNB/USD", name: "BNB", price: d.binancecoin?.usd ?? 0, chg: d.binancecoin?.usd_24h_change ?? 0 },
        ]);
      }
    } catch {}
    setLoadingPrices(false);
  };

  useEffect(() => {
    fetchPrices();
    fetch(BACKEND_HEALTH_URL)
      .then((r) => setApiOk(r.ok))
      .catch(() => setApiOk(false));
  }, []);

  const copyText = async (txt, key) => {
    try {
      await navigator.clipboard.writeText(txt);
      setCopiedKey(key);
      setTimeout(() => setCopiedKey(""), 1500);
    } catch {}
  };

  const addAstToMetaMask = async () => {
    if (!window.ethereum) return;
    try {
      await window.ethereum.request({
        method: "wallet_watchAsset",
        params: {
          type: "ERC20",
          options: {
            address: AST_TOKEN_SEPOLIA,
            symbol: "AST",
            decimals: 18,
            image: `${window.location.origin}/icon-256.png`,
          },
        },
      });
    } catch {}
  };

  const connectTokens = {
    [sepolia.id]: [
      {
        address: AST_TOKEN_SEPOLIA,
        name: "AST Network Token",
        symbol: "AST",
        icon: AST_LOGO_URL,
      },
    ],
  };

  const filteredPrices = prices.filter(
    (p) =>
      p.sym.toLowerCase().includes(search.toLowerCase()) ||
      p.name.toLowerCase().includes(search.toLowerCase())
  );

  const amtNum = Math.max(0, Number(bridgeAmt) || 0);
  const feeNum = amtNum * 0.002;
  const netNum = Math.max(0, amtNum - feeNum);

  const modeIsWallet = tab === "assets";

  return (
    <div className="app-shell">
      {/* Top Sticky Header */}
      <header className="topbar">
        <div className="brand">
          <img src={AST_LOGO_URL} alt="AST Network" className="brand-logo" />
          <span className="brand-name">AST Network</span>
        </div>

        <div className="mode-switch">
          <button
            type="button"
            className={`mode-btn ${!modeIsWallet ? "active" : ""}`}
            onClick={() => setTab("home")}
          >
            {t.platform}
          </button>
          <button
            type="button"
            className={`mode-btn ${modeIsWallet ? "active" : ""}`}
            onClick={() => setTab("assets")}
          >
            {t.wallet}
          </button>
        </div>

        <div className="topbar-right">
          <button
            type="button"
            className="lang-btn"
            onClick={() => setLang(lang === "ar" ? "en" : "ar")}
          >
            {lang === "ar" ? "EN" : "AR"}
          </button>
          <div className="connect-compact">
            <ConnectButton
              client={client}
              wallets={wallets}
              chain={sepolia}
              theme={astTheme}
              connectButton={{
                label: lang === "ar" ? "دخول" : "Connect",
              }}
              connectModal={{
                title: "AST Network Connect",
                titleIcon: AST_LOGO_URL,
                size: "compact",
                showThirdwebBranding: false,
              }}
              supportedTokens={connectTokens}
            />
          </div>
        </div>
      </header>

      <main className="content">
        {/* HOME TAB */}
        {tab === "home" && (
          <>
            <section className="card card-gold">
              <div className="card-title">
                <span>{t.connectedBalance}</span>
                <span className={apiOk ? "pill-live" : "pill-warn"}>
                  {apiOk ? t.apiOnline : t.apiStandby}
                </span>
              </div>

              {account ? (
                <>
                  <div className="balance-row">
                    <div className="balance-val">
                      {ethBal ? `${Number(ethBal.displayValue).toFixed(4)} ETH` : "... ETH"}
                    </div>
                    <div className="balance-sub">
                      {astBal ? `${Number(astBal.displayValue).toLocaleString()} AST` : "... AST"}
                    </div>
                  </div>
                  <div className="muted mono" style={{ direction: "ltr", textAlign: "left", marginBottom: 8 }}>
                    {account.address}
                  </div>
                </>
              ) : (
                <>
                  <p className="muted" style={{ marginTop: 0 }}>{t.notConnected}</p>
                  <ConnectButton
                    client={client}
                    wallets={wallets}
                    chain={sepolia}
                    theme={astTheme}
                    connectButton={{
                      label: t.connectFull,
                      style: { width: "100%", borderRadius: "12px", fontWeight: "700" },
                    }}
                    connectModal={{
                      title: "AST Network Connect",
                      titleIcon: AST_LOGO_URL,
                      size: "compact",
                      showThirdwebBranding: false,
                    }}
                    supportedTokens={connectTokens}
                  />
                </>
              )}
            </section>

            <section className="quick-grid">
              <button type="button" className="quick-tile" onClick={() => setTab("assets")}>
                <span className="quick-ico">💼</span>
                <span>{t.quickAssets}</span>
              </button>
              <button type="button" className="quick-tile" onClick={() => setTab("markets")}>
                <span className="quick-ico">📊</span>
                <span>{t.quickMarkets}</span>
              </button>
              <button
                type="button"
                className="quick-tile"
                onClick={() => {
                  setSubtab("bridge");
                  setTab("discover");
                }}
              >
                <span className="quick-ico">🌉</span>
                <span>{t.quickBridge}</span>
              </button>
              <button
                type="button"
                className="quick-tile"
                onClick={() => {
                  setSubtab("eco");
                  setTab("discover");
                }}
              >
                <span className="quick-ico">🛡️</span>
                <span>{t.quickContracts}</span>
              </button>
            </section>

            <section className="card">
              <div className="card-title">
                <span>{t.livePrices}</span>
                <button type="button" className="btn" onClick={fetchPrices}>
                  {loadingPrices ? "..." : t.refresh}
                </button>
              </div>
              {prices.length === 0 ? (
                <div className="muted">{loadingPrices ? "..." : "—"}</div>
              ) : (
                prices.map((p) => (
                  <div key={p.sym} className="market-row">
                    <div>
                      <div className="sym">{p.sym}</div>
                      <div className="muted">{p.name}</div>
                    </div>
                    <div className="price-col">
                      <div className="price">
                        ${p.price.toLocaleString(undefined, { maximumFractionDigits: 3 })}
                      </div>
                      <div className={p.chg >= 0 ? "chg-pos" : "chg-neg"}>
                        {p.chg >= 0 ? "+" : ""}
                        {p.chg.toFixed(2)}%
                      </div>
                    </div>
                  </div>
                ))
              )}
            </section>
          </>
        )}

        {/* MARKETS TAB */}
        {tab === "markets" && (
          <section className="card">
            <div className="card-title">
              <span>{t.livePrices}</span>
              <button type="button" className="btn" onClick={fetchPrices}>
                {loadingPrices ? "..." : t.refresh}
              </button>
            </div>
            <input
              className="input"
              placeholder={t.searchPh}
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              style={{ marginBottom: 10 }}
            />
            {filteredPrices.map((p) => (
              <div key={p.sym} className="market-row">
                <div>
                  <div className="sym">{p.sym}</div>
                  <div className="muted">{p.name}</div>
                </div>
                <div className="price-col">
                  <div className="price">
                    ${p.price.toLocaleString(undefined, { maximumFractionDigits: 3 })}
                  </div>
                  <div className={p.chg >= 0 ? "chg-pos" : "chg-neg"}>
                    {p.chg >= 0 ? "+" : ""}
                    {p.chg.toFixed(2)}%
                  </div>
                </div>
              </div>
            ))}
          </section>
        )}

        {/* ASSETS / WALLET TAB */}
        {tab === "assets" && (
          <>
            <section className="card card-gold">
              <div className="card-title">
                <span>{t.wallet}</span>
                {account && <span className="pill-live">{t.connected}</span>}
              </div>

              {account ? (
                <>
                  <div className="addr-box">
                    <div className="muted">{t.walletAddr}</div>
                    <div className="addr-text">{account.address}</div>
                    <button
                      type="button"
                      className="btn btn-full"
                      onClick={() => copyText(account.address, "mainAddr")}
                    >
                      {copiedKey === "mainAddr" ? t.copied : t.copyAddr}
                    </button>
                  </div>

                  <div className="kv-row">
                    <span>Sepolia Ether (ETH)</span>
                    <strong className="mono">
                      {ethBal ? Number(ethBal.displayValue).toFixed(5) : "..."} ETH
                    </strong>
                  </div>
                  <div className="kv-row">
                    <span>AST Network Token (AST)</span>
                    <strong className="mono" style={{ color: "var(--gold)" }}>
                      {astBal ? Number(astBal.displayValue).toLocaleString() : "..."} AST
                    </strong>
                  </div>

                  <p className="muted" style={{ marginBottom: 10 }}>{t.walletActionsHint}</p>

                  <button type="button" className="btn btn-full" onClick={addAstToMetaMask}>
                    {t.addMetaMask}
                  </button>
                </>
              ) : (
                <>
                  <p className="muted" style={{ marginTop: 0 }}>{t.notConnected}</p>
                  <ConnectButton
                    client={client}
                    wallets={wallets}
                    chain={sepolia}
                    theme={astTheme}
                    connectButton={{
                      label: t.connectFull,
                      style: { width: "100%", borderRadius: "12px", fontWeight: "700" },
                    }}
                    connectModal={{
                      title: "AST Network Connect",
                      titleIcon: AST_LOGO_URL,
                      size: "compact",
                      showThirdwebBranding: false,
                    }}
                    supportedTokens={connectTokens}
                  />
                </>
              )}
            </section>

            <section className="card">
              <div className="card-title">{t.tokenSummary}</div>
              <div className="kv-row">
                <span className="muted">{t.maxSupply}</span>
                <strong>9,041,993,000 AST</strong>
              </div>
              <div className="kv-row">
                <span className="muted">{t.transferTax}</span>
                <strong style={{ color: "var(--emerald)" }}>0%</strong>
              </div>
              <div className="kv-row">
                <span className="muted">{t.activeNet}</span>
                <strong>AST Network Mainnet (9041993)</strong>
              </div>
              <div className="kv-row">
                <span className="muted">{t.plannedNet}</span>
                <strong style={{ color: "var(--gold)" }}>AST Network (9041993)</strong>
              </div>
            </section>
          </>
        )}

        {/* DISCOVER TAB */}
        {tab === "discover" && (
          <section className="card">
            <div className="subtabs">
              <button
                type="button"
                className={`subtab ${subtab === "eco" ? "active" : ""}`}
                onClick={() => setSubtab("eco")}
              >
                {t.eco}
              </button>
              <button
                type="button"
                className={`subtab ${subtab === "bridge" ? "active" : ""}`}
                onClick={() => setSubtab("bridge")}
              >
                {t.bridge}
              </button>
              <button
                type="button"
                className={`subtab ${subtab === "devs" ? "active" : ""}`}
                onClick={() => setSubtab("devs")}
              >
                {t.devs}
              </button>
            </div>

            {subtab === "eco" &&
              VERIFIED_CONTRACTS.map((c) => (
                <div key={c.name} className="contract-item">
                  <div className="contract-head">
                    <strong>{c.name}</strong>
                    <span className="pill-live">{t.exactMatch}</span>
                  </div>
                  <div className="muted" style={{ marginBottom: 4 }}>
                    {lang === "ar" ? c.roleAr : c.roleEn}
                  </div>
                  <div className="contract-addr">{c.addr}</div>
                  <div className="row-actions">
                    <button
                      type="button"
                      className="btn"
                      onClick={() => copyText(c.addr, c.name)}
                    >
                      {copiedKey === c.name ? t.copied : t.copyAddr}
                    </button>
                    <a
                      className="link-btn"
                      href={`https://sepolia.etherscan.io/address/${c.addr}`}
                      target="_blank"
                      rel="noopener noreferrer"
                    >
                      {t.viewExplorer}
                    </a>
                  </div>
                </div>
              ))}

            {subtab === "bridge" && (
              <div>
                <h3 style={{ margin: "4px 0 6px", color: "var(--gold)", fontSize: 14 }}>
                  {t.bridgeTitle}
                </h3>
                <p className="muted" style={{ marginTop: 0 }}>{t.bridgeNote}</p>
                <label className="muted">{t.amountAst}</label>
                <input
                  type="number"
                  min="0"
                  className="input"
                  value={bridgeAmt}
                  onChange={(e) => setBridgeAmt(e.target.value)}
                  style={{ margin: "6px 0 12px" }}
                />
                <div className="kv-row">
                  <span className="muted">{t.feeLbl}</span>
                  <strong className="mono">{feeNum.toFixed(4)} AST</strong>
                </div>
                <div className="kv-row" style={{ marginBottom: 12 }}>
                  <span className="muted">{t.netLbl}</span>
                  <strong className="mono" style={{ color: "var(--emerald)" }}>
                    {netNum.toFixed(4)} AST
                  </strong>
                </div>
                <button type="button" className="btn btn-full" disabled style={{ opacity: 0.6 }}>
                  {t.bridgeDisabled}
                </button>
              </div>
            )}

            {subtab === "devs" && (
              <div>
                <div className="card-title">{t.devSpecs}</div>
                <div className="kv-row">
                  <span className="muted">Chain ID (Mainnet)</span>
                  <strong className="mono">9041993 (0x89f849)</strong>
                </div>
                <div className="kv-row">
                  <span className="muted">Consensus / EVM</span>
                  <strong>Besu QBFT • Cancun</strong>
                </div>
                <div className="kv-row">
                  <span className="muted">AST Token Supply</span>
                  <strong>9,041,993,000 AST (0% Tax)</strong>
                </div>
                <div className="kv-row">
                  <span className="muted">Official X</span>
                  <a className="link-btn" href="https://x.com/ASTNETWORKss" target="_blank" rel="noopener noreferrer">
                    @ASTNETWORKss
                  </a>
                </div>
                <div className="kv-row">
                  <span className="muted">Telegram</span>
                  <a className="link-btn" href="https://t.me/ASTNetworkOfficial" target="_blank" rel="noopener noreferrer">
                    t.me/ASTNetworkOfficial
                  </a>
                </div>
                <div className="kv-row">
                  <span className="muted">GitHub</span>
                  <a
                    className="link-btn"
                    href="https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3"
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    AST_NETWORK_V3
                  </a>
                </div>
              </div>
            )}
          </section>
        )}
      </main>

      {/* Bottom Navigation */}
      <nav className="bottom-nav">
        <button
          type="button"
          className={`nav-item ${tab === "home" ? "active" : ""}`}
          onClick={() => setTab("home")}
        >
          <span className="nav-ico">🏠</span>
          <span>{t.home}</span>
        </button>
        <button
          type="button"
          className={`nav-item ${tab === "markets" ? "active" : ""}`}
          onClick={() => setTab("markets")}
        >
          <span className="nav-ico">📈</span>
          <span>{t.markets}</span>
        </button>
        <button
          type="button"
          className={`nav-item ${tab === "assets" ? "active" : ""}`}
          onClick={() => setTab("assets")}
        >
          <span className="nav-ico">💼</span>
          <span>{t.assets}</span>
        </button>
        <button
          type="button"
          className={`nav-item ${tab === "discover" ? "active" : ""}`}
          onClick={() => setTab("discover")}
        >
          <span className="nav-ico">🧭</span>
          <span>{t.discover}</span>
        </button>
      </nav>
      <a href="#launchpad-studio" style={{position:"fixed",left:14,bottom:74,zIndex:999,background:"#d4af37",color:"#080c14",fontWeight:700,fontSize:12,padding:"8px 14px",borderRadius:999,textDecoration:"none",boxShadow:"0 4px 16px rgba(0,0,0,0.45)"}}>🚀 المصانع</a>
      <LaunchpadStudio client={client} />
          <SuperAppTabs client={client} />
      <MyAssetsPanel />
      <GlobalMarketsPanel />
          <ThemeSwitcher />
</div>
  );
}
