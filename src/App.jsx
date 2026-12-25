import React, { useState } from "react";
import { createThirdwebClient } from "thirdweb";
import { sepolia } from "thirdweb/chains";
import { ConnectButton, darkTheme, useActiveAccount } from "thirdweb/react";
import { inAppWallet, createWallet } from "thirdweb/wallets";

// Public frontend Client ID (safe for browser with Allowed Domains configured on thirdweb.com)
const THIRDWEB_CLIENT_ID =
  import.meta.env.VITE_THIRDWEB_CLIENT_ID || "7d48e269d5dac35f55ba4d6bbf69b3f5";

const AST_TOKEN_SEPOLIA = "0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd";
const AST_LOGO_URL = "https://ast-network-v3.onrender.com/assets/icon-256.png";
const MAIN_APP_URL = "https://ast-network-v3.onrender.com";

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

export default function App() {
  const account = useActiveAccount();
  const [copied, setCopied] = useState(false);

  const handleCopy = async () => {
    if (!account?.address) return;
    try {
      await navigator.clipboard.writeText(account.address);
      setCopied(true);
      setTimeout(() => setCopied(false), 1500);
    } catch {}
  };

  return (
    <div style={styles.page}>
      <div style={styles.card}>
        <img src={AST_LOGO_URL} alt="AST Network" style={styles.logo} />
        <h1 style={styles.title}>AST Network</h1>
        <p style={styles.subtitle}>
          سجّل الدخول بالبريد الإلكتروني أو <strong>Google</strong> لإنشاء{" "}
          <strong>محفظة مدمجة آمنة تلقائيًا</strong>، أو اربط محفظتك الخارجية
          (MetaMask / Trust / Binance / Rabby / OKX / 500+ محفظة).
        </p>

        <div style={styles.connectWrap}>
          <ConnectButton
            client={client}
            wallets={wallets}
            chain={sepolia}
            theme={astTheme}
            connectButton={{
              label: "دخول / ربط المحفظة (بريد • Google • 500+ محفظة)",
              style: { width: "100%", borderRadius: "12px", fontWeight: "700" },
            }}
            connectModal={{
              title: "AST Network Connect",
              titleIcon: AST_LOGO_URL,
              size: "compact",
              showThirdwebBranding: false,
            }}
            supportedTokens={{
              [sepolia.id]: [
                {
                  address: AST_TOKEN_SEPOLIA,
                  name: "AST Network Token",
                  symbol: "AST",
                  icon: AST_LOGO_URL,
                },
              ],
            }}
          />
        </div>

        {account && (
          <div style={styles.infoBox}>
            <div style={styles.row}>
              <span style={styles.muted}>عنوان المحفظة المتصلة</span>
              <span style={styles.badge}>متصل ✓</span>
            </div>
            <div style={styles.addr}>{account.address}</div>
            <button onClick={handleCopy} style={styles.copyBtn} type="button">
              {copied ? "تم نسخ العنوان ✓" : "نسخ عنوان المحفظة"}
            </button>
          </div>
        )}

        <div style={styles.kvBox}>
          <div style={styles.kvRow}>
            <span style={styles.muted}>الشبكة النشطة حاليًا</span>
            <strong>Ethereum Sepolia (11155111)</strong>
          </div>
          <div style={styles.kvRow}>
            <span style={styles.muted}>عقد ASTToken (0% Tax)</span>
            <span style={styles.monoSmall}>0x00a5...df8Dd</span>
          </div>
          <div style={styles.kvRow}>
            <span style={styles.muted}>الشبكة السيادية القادمة</span>
            <strong style={{ color: "#d4af37" }}>AST Network (9041993)</strong>
          </div>
        </div>

        <a href={MAIN_APP_URL} style={styles.backLink}>
          العودة إلى تطبيق AST Network الرئيسي ←
        </a>
      </div>
    </div>
  );
}

const styles = {
  page: {
    minHeight: "100vh",
    display: "flex",
    alignItems: "center",
    justifyContent: "center",
    padding: "20px",
    background:
      "radial-gradient(circle at top, rgba(212,175,55,0.12), #080c14 55%)",
  },
  card: {
    width: "100%",
    maxWidth: "440px",
    background: "#0b0f17",
    border: "1px solid rgba(212,175,55,0.28)",
    borderRadius: "20px",
    padding: "24px",
    textAlign: "center",
    boxShadow: "0 20px 60px rgba(0,0,0,0.45)",
  },
  logo: {
    width: "76px",
    height: "76px",
    borderRadius: "18px",
    marginBottom: "12px",
  },
  title: { margin: "0 0 8px", fontSize: "24px", color: "#d4af37" },
  subtitle: {
    margin: "0 0 20px",
    fontSize: "13px",
    lineHeight: "1.6",
    color: "#9aa4b2",
  },
  connectWrap: { marginBottom: "16px" },
  infoBox: {
    background: "rgba(22,199,132,0.08)",
    border: "1px solid rgba(22,199,132,0.35)",
    borderRadius: "14px",
    padding: "12px",
    marginBottom: "14px",
    textAlign: "right",
  },
  row: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    marginBottom: "6px",
    fontSize: "12px",
  },
  badge: {
    color: "#16c784",
    fontWeight: "700",
    fontSize: "11px",
  },
  addr: {
    fontFamily: "ui-monospace, Menlo, monospace",
    fontSize: "11px",
    color: "#f3f6fa",
    wordBreak: "break-all",
    direction: "ltr",
    textAlign: "left",
    marginBottom: "8px",
  },
  copyBtn: {
    width: "100%",
    padding: "8px",
    borderRadius: "10px",
    border: "1px solid rgba(212,175,55,0.4)",
    background: "rgba(212,175,55,0.12)",
    color: "#d4af37",
    fontWeight: "600",
    cursor: "pointer",
  },
  kvBox: {
    background: "rgba(255,255,255,0.03)",
    border: "1px solid rgba(255,255,255,0.08)",
    borderRadius: "14px",
    padding: "10px 14px",
    marginBottom: "16px",
    fontSize: "12px",
  },
  kvRow: {
    display: "flex",
    justifyContent: "space-between",
    alignItems: "center",
    padding: "6px 0",
    borderBottom: "1px solid rgba(255,255,255,0.05)",
  },
  muted: { color: "#9aa4b2" },
  monoSmall: { fontFamily: "ui-monospace, Menlo, monospace", color: "#16c784" },
  backLink: {
    display: "inline-block",
    fontSize: "13px",
    color: "#d4af37",
    textDecoration: "none",
    fontWeight: "600",
  },
};
