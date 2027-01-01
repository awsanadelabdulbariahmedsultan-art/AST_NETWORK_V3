import { useState, useEffect } from "react";
import { defineChain, getContract, prepareContractCall, readContract, sendTransaction } from "thirdweb";
import { useActiveAccount } from "thirdweb/react";

const CHAIN = defineChain({ id: 9041993, name: "AST Network Mainnet", rpc: "https://rpc.astnetwork.online", nativeCurrency: { name: "AST", symbol: "AST", decimals: 18 } });
const SWAP = "0xbfb17dbe412d3197c5e8421356213f6cfaef5064";
const SALE = "0x5c474bd03f44f825a531698517739ec5a06a6b62";
const AST = "0x00a56c683577c1da6e72cb2a6e32772eccbdf8dd";
const ADEW = "0x773957447ab638503b90862a31d913787d28adcf";
const ROUTER = "0x2126cb6d7ff00a8771287cf44301341c61adf2a6";
const MAILBOX = "0x4438651c34b4038ac2aded68e1b941fde81cb292";
const TOKENS = [{ s: "AST", a: AST }, { s: "ADEW", a: ADEW }];
const BASE_NETS = [
  { id: "astnetwork", n: "AST Network (9041993)" },
  { id: "robinhood", n: "Robinhood (4663)" },
  { id: "base", n: "Base (8453)" },
  { id: "bsc", n: "BSC (56)" },
  { id: "polygon", n: "Polygon (137)" },
  { id: "arbitrum", n: "Arbitrum (42161)" },
  { id: "ethereum", n: "Ethereum (1)" },
];

const pu = (v, d = 18) => {
  const [i, f = ""] = String(v || "0").trim().split(".");
  return BigInt(i || "0") * 10n ** BigInt(d) + BigInt((f + "0".repeat(d)).slice(0, d));
};

export default function SuperAppTabs({ client }) {
  const account = useActiveAccount();
  const [tab, setTab] = useState("swapbridge");
  const [nets, setNets] = useState(BASE_NETS);
  const [fromNet, setFromNet] = useState("astnetwork");
  const [toNet, setToNet] = useState("astnetwork");
  const [tokList, setTokList] = useState(TOKENS);
  useEffect(() => {
    let alive = true;
    const syncVerified = async () => {
      try {
        const r = await fetch("https://explorer.astnetwork.online/api/v2/tokens?type=ERC-20");
        if (!r.ok) return;
        const d = await r.json();
        const items = (d.items || []).slice(0, 25);
        const added = [];
        for (const it of items) {
          const a = (it.address || it.address_hash || "").toLowerCase();
          const sy = it.symbol || "";
          if (!a || !sy) continue;
          const sr = await fetch("https://explorer.astnetwork.online/api/v2/smart-contracts/" + a);
          if (!sr.ok) continue;
          const sc = await sr.json();
          if (sc.is_verified === true) added.push({ s: sy, a });
        }
        if (!alive || !added.length) return;
        setTokList((prev) => {
          const seen = new Set(prev.map((x) => x.a.toLowerCase()));
          const next = [...prev];
          for (const t of added) { if (!seen.has(t.a)) { seen.add(t.a); next.push(t); } }
          return next.length === prev.length ? prev : next;
        });
      } catch {}
    };
    syncVerified();
    const id = setInterval(syncVerified, 30000);
    return () => { alive = false; clearInterval(id); };
  }, []);
  const [impAddr, setImpAddr] = useState("");
  const [impInfo, setImpInfo] = useState(null);
  const [tokIn, setTokIn] = useState(AST);
  const [tokOut, setTokOut] = useState(ADEW);
  const [amt, setAmt] = useState("100");
  const [slip, setSlip] = useState(1);
  const [showSlip, setShowSlip] = useState(false);
  const [cName, setCName] = useState("");
  const [cId, setCId] = useState("");
  const [cRpc, setCRpc] = useState("");
  const [cSym, setCSym] = useState("ETH");
  const [qNet, setQNet] = useState("");
  const [allDir, setAllDir] = useState([]);
  const [found, setFound] = useState([]);
  const [saleId, setSaleId] = useState("1");
  const [buyAst, setBuyAst] = useState("10");
  const [newTok, setNewTok] = useState(ADEW);
  const [salePrice, setSalePrice] = useState("1");
  const [saleAmt, setSaleAmt] = useState("1000");
  const [msg, setMsg] = useState("");
  const [tx, setTx] = useState("");
  const [busy, setBusy] = useState(false);

  const isCross = fromNet !== toNet;
  const setFromSmart = (v) => { setFromNet(v); if (v !== "astnetwork") setToNet("astnetwork"); };
  const setToSmart = (v) => { setToNet(v); if (v !== "astnetwork") setFromNet("astnetwork"); };

  const run = async (fn, label) => {
    if (!account) return setMsg("اربط المحفظة أولاً من الأعلى.");
    setBusy(true); setMsg("جاري الإرسال..."); setTx("");
    try {
      const r = await sendTransaction({ transaction: fn(), account });
      setTx(r.transactionHash); setMsg(label + " تم بنجاح ✅");
    } catch (e) { setMsg(e?.shortMessage || e?.message || "تعذّر التنفيذ"); }
    setBusy(false);
  };

  const switchAst = async () => {
    if (!window.ethereum) return setMsg("افتح الموقع عبر MetaMask.");
    try {
      await window.ethereum.request({ method: "wallet_switchEthereumChain", params: [{ chainId: "0x89f849" }] });
      setMsg("تم التبديل إلى AST Network ✅");
    } catch (e) {
      if (e.code === 4902) {
        await window.ethereum.request({ method: "wallet_addEthereumChain", params: [{ chainId: "0x89f849", chainName: "AST Network Mainnet", nativeCurrency: { name: "AST", symbol: "AST", decimals: 18 }, rpcUrls: ["https://rpc.astnetwork.online"], blockExplorerUrls: ["https://explorer.astnetwork.online"] }] });
        setMsg("تمت إضافة AST Network ✅");
      } else setMsg(e?.message || "تعذّر التبديل");
    }
  };

  const approveTok = (t, sp, v) => run(() => prepareContractCall({
    contract: getContract({ client, chain: CHAIN, address: t }),
    method: "function approve(address spender, uint256 value) returns (bool)",
    params: [sp, pu(v)],
  }), "الموافقة (Approve)");

  const doSwap = () => run(async () => {
    const sc = getContract({ client, chain: CHAIN, address: SWAP });
    const pid = await readContract({
      contract: sc,
      method: "function getPoolId(address a, address b) view returns (bytes32)",
      params: [tokIn, tokOut],
    });
    return prepareContractCall({
      contract: sc,
      method: "function swap(bytes32 id, address tokenIn, uint256 amtIn, uint256 minOut) returns (uint256)",
      params: [pid, tokIn, pu(amt), 0n],
    });
  }, "التبديل (Swap)");

  const searchGlobal = async (val) => {
    setQNet(val);
    if (val.trim().length < 2) return setFound([]);
    let list = allDir;
    if (!list.length) {
      try { const r = await fetch("https://chainid.network/chains.json"); list = await r.json(); setAllDir(list); } catch { return setMsg("تعذّر تحميل دليل الشبكات"); }
    }
    const ql = val.trim().toLowerCase();
    setFound(list.filter((c) => (c.name || "").toLowerCase().includes(ql) || String(c.chainId) === ql).slice(0, 6));
  };
  const pickGlobal = async (c) => {
    const rpc = (c.rpc || []).find((u) => u.startsWith("https://") && !u.includes("${"));
    if (!rpc) return setMsg("لا يوجد RPC عام لهذه الشبكة");
    const key = "custom-" + c.chainId;
    if (!nets.some((x) => x.id === key)) setNets([...nets, { id: key, n: c.name + " (" + c.chainId + ")" }]);
    setFromNet("astnetwork"); setToNet(key); setFound([]); setQNet("");
    if (window.ethereum) {
      try { await window.ethereum.request({ method: "wallet_addEthereumChain", params: [{ chainId: "0x" + c.chainId.toString(16), chainName: c.name, nativeCurrency: c.nativeCurrency || { name: "ETH", symbol: "ETH", decimals: 18 }, rpcUrls: [rpc] }] }); setMsg("تمت إضافة " + c.name + " للقائمة و MetaMask ✅"); } catch (e) { setMsg(e?.message || "أُضيفت للقائمة فقط"); }
    } else setMsg("تمت إضافة " + c.name + " للقائمة ✅");
  };
  const importTokenOrNft = async () => {
    const addr = impAddr.trim();
    if (!addr.startsWith("0x") || addr.length !== 42) return setMsg("أدخل عنوان عقد صحيح (0x...)");
    setMsg("جاري فحص التوثيق على Blockscout..."); setImpInfo(null);
    try {
      const [scRes, tkRes] = await Promise.all([
        fetch("https://explorer.astnetwork.online/api/v2/smart-contracts/" + addr),
        fetch("https://explorer.astnetwork.online/api/v2/tokens/" + addr),
      ]);
      const sc = scRes.ok ? await scRes.json() : {};
      const tk = tkRes.ok ? await tkRes.json() : {};
      const verified = Boolean(sc.is_verified);
      const isNft = (tk.type || "").includes("721") || (tk.type || "").includes("1155") || (sc.name || "").includes("ERC721") || (sc.name || "").includes("ERC1155");
      const sym = tk.symbol || sc.name || "UNKNOWN";
      const name = tk.name || sc.name || addr.slice(0, 10);
      setImpInfo({ addr, sym, name, type: tk.type || "CONTRACT", verified, isNft });
      if (!verified) return setMsg("⚠️ عقد غير موثّق على Blockscout — لم يُضَف للقائمة الرسمية");
      if (!isNft && !tokList.some((x) => x.a.toLowerCase() === addr.toLowerCase())) {
        setTokList([...tokList, { s: sym, a: addr.toLowerCase() }]);
      }
      if (!isNft && window.ethereum) {
        try { await window.ethereum.request({ method: "wallet_watchAsset", params: { type: "ERC20", options: { address: addr, symbol: sym, decimals: Number(tk.decimals || 18) } } }); } catch {}
      }
      setMsg(isNft ? "✅ NFT موثّق على Blockscout: " + sym : "✅ توكن موثّق وأُضيف للقائمة: " + sym);
    } catch { setMsg("تعذّر الاتصال بـ Blockscout للتحقق"); }
  };
  const addCustomNet = async () => {
    if (!cId || !cRpc || !cName) return setMsg("أكمل الاسم و Chain ID و RPC");
    const idNum = Number(cId);
    const key = "custom-" + idNum;
    if (!nets.some((x) => x.id === key)) setNets([...nets, { id: key, n: cName + " (" + idNum + ")" }]);
    setFromNet("astnetwork"); setToNet(key);
    if (window.ethereum) {
      try {
        await window.ethereum.request({ method: "wallet_addEthereumChain", params: [{ chainId: "0x" + idNum.toString(16), chainName: cName, nativeCurrency: { name: cSym || "ETH", symbol: cSym || "ETH", decimals: 18 }, rpcUrls: [cRpc] }] });
        setMsg("تمت إضافة " + cName + " للقائمة و MetaMask ✅");
      } catch (e) { setMsg(e?.message || "أُضيفت للقائمة فقط"); }
    } else setMsg("تمت إضافة " + cName + " للقائمة ✅");
  };

  const card = { maxWidth: 440, margin: "18px auto 96px", padding: 18, borderRadius: 24, background: "linear-gradient(160deg, rgba(15,23,42,0.92), rgba(2,6,23,0.96))", border: "1px solid rgba(212,175,55,0.28)", boxShadow: "0 20px 60px rgba(0,0,0,0.45)", color: "#f8fafc", direction: "rtl", fontFamily: "system-ui, sans-serif" };
  const segWrap = { display: "grid", gridTemplateColumns: "1fr 1fr", gap: 6, padding: 4, borderRadius: 16, background: "rgba(30,41,59,0.7)", marginBottom: 16 };
  const seg = (on) => ({ padding: "10px 0", borderRadius: 12, border: "none", cursor: "pointer", fontWeight: 800, fontSize: 13, background: on ? "linear-gradient(135deg,#f3cf65,#d4af37)" : "transparent", color: on ? "#0b1120" : "#94a3b8" });
  const pane = { padding: 14, borderRadius: 18, background: "rgba(30,41,59,0.48)", border: "1px solid rgba(148,163,184,0.16)" };
  const numInp = { width: "100%", background: "transparent", border: "none", outline: "none", color: "#fff", fontSize: 22, fontWeight: 700, minWidth: 0 };
  const sel = { background: "rgba(2,6,23,0.85)", color: "#f8fafc", border: "1px solid rgba(212,175,55,0.35)", borderRadius: 12, padding: "7px 9px", fontWeight: 700, fontSize: 12, cursor: "pointer" };
  const primary = (dis) => ({ width: "100%", padding: "13px", borderRadius: 16, border: "none", marginTop: 12, fontWeight: 800, fontSize: 15, cursor: dis ? "not-allowed" : "pointer", background: dis ? "rgba(71,85,105,0.45)" : "linear-gradient(135deg,#f3cf65,#d4af37)", color: dis ? "#94a3b8" : "#0b1120" });
  const ghost = { width: "100%", padding: "10px", borderRadius: 14, marginTop: 8, fontWeight: 700, fontSize: 13, cursor: "pointer", background: "rgba(30,41,59,0.5)", border: "1px solid rgba(212,175,55,0.35)", color: "#f3cf65" };

  return (
    <div style={card}>
      <div style={segWrap}>
        <button style={seg(tab === "swapbridge")} onClick={() => setTab("swapbridge")}>Swap & Bridge</button>
        <button style={seg(tab === "sale")} onClick={() => setTab("sale")}>Sale (الطرح)</button>
      </div>

      {tab === "swapbridge" && (
        <div>
          <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 10, fontSize: 12 }}>
            <span style={{ color: isCross ? "#fbbf24" : "#4ade80", fontWeight: 700 }}>
              {isCross ? "● Cross-Chain (0.05%)" : "● ASTSwap DEX (0.30%)"}
            </span>
            {!isCross && <button onClick={() => setShowSlip(!showSlip)} style={{ background: "transparent", border: "1px solid rgba(148,163,184,0.25)", color: "#cbd5e1", borderRadius: 10, padding: "4px 8px", fontSize: 12, cursor: "pointer" }}>⚙ {slip}%</button>}
          </div>
          {!isCross && showSlip && (
            <div style={{ display: "flex", gap: 6, marginBottom: 10 }}>
              {[0.5, 1, 3].map((v) => (
                <button key={v} onClick={() => setSlip(v)} style={{ flex: 1, padding: "6px", borderRadius: 10, border: "1px solid #d4af37", background: slip === v ? "#d4af37" : "transparent", color: slip === v ? "#0b1120" : "#e2e8f0", fontWeight: 700, fontSize: 12, cursor: "pointer" }}>{v}%</button>
              ))}
            </div>
          )}

          <div style={pane}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 8 }}>
              <span style={{ fontSize: 12, color: "#94a3b8" }}>من (Pay)</span>
              <select style={sel} value={fromNet} onChange={(e) => setFromSmart(e.target.value)}>
                {nets.map((n) => <option key={n.id} value={n.id}>{n.n}</option>)}
              </select>
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <input style={numInp} value={amt} onChange={(e) => setAmt(e.target.value)} placeholder="0.0" />
              <select style={sel} value={tokIn} onChange={(e) => setTokIn(e.target.value)}>
                {tokList.map((t) => <option key={t.a} value={t.a}>{t.s}</option>)}
              </select>
            </div>
          </div>

          <div style={{ display: "flex", justifyContent: "center", margin: "-12px 0", position: "relative", zIndex: 2 }}>
            <button onClick={() => { setFromNet(toNet); setToNet(fromNet); setTokIn(tokOut); setTokOut(tokIn); }} style={{ width: 36, height: 36, borderRadius: 12, border: "2px solid #0f172a", background: "#1e293b", color: "#f3cf65", fontSize: 16, fontWeight: 800, cursor: "pointer" }}>⇅</button>
          </div>

          <div style={pane}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 8 }}>
              <span style={{ fontSize: 12, color: "#94a3b8" }}>إلى (Receive)</span>
              <select style={sel} value={toNet} onChange={(e) => setToSmart(e.target.value)}>
                {nets.map((n) => <option key={n.id} value={n.id}>{n.n}</option>)}
              </select>
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: 10 }}>
              <div style={{ ...numInp, fontSize: 18, color: isCross ? "#4ade80" : "#94a3b8" }}>
                {isCross ? (Number(amt || 0) * 0.9995).toFixed(4) : "حساب تلقائي"}
              </div>
              <select style={sel} value={tokOut} onChange={(e) => setTokOut(e.target.value)}>
                {tokList.map((t) => <option key={t.a} value={t.a}>{t.s}</option>)}
              </select>
            </div>
          </div>

          {!isCross ? (
            <>
              <button style={ghost} disabled={busy} onClick={() => approveTok(tokIn, SWAP, amt)}>1. موافقة التوكن (Approve)</button>
              <button style={primary(busy)} disabled={busy} onClick={doSwap}>2. تبديل الآن (Swap)</button>
            </>
          ) : (
            <>
              <div style={{ marginTop: 10, padding: "9px 12px", borderRadius: 12, background: "rgba(15,23,42,0.7)", fontSize: 12, color: "#94a3b8", display: "flex", justifyContent: "space-between" }}>
                <span>Hyperlane Core</span><b style={{ color: "#4ade80" }}>Live (0 AST)</b>
              </div>
              <button style={primary(true)} disabled>قريباً — بانتظار تمويل Warp Route</button>
              <button style={ghost} onClick={switchAst}>إضافة / تبديل AST Network في MetaMask</button>
            </>
          )}

          <details style={{ marginTop: 12, fontSize: 12, color: "#94a3b8" }}>
            <summary style={{ cursor: "pointer", color: "#f3cf65" }}>+ بحث / إضافة أي شبكة عالمية</summary>
            <div style={{ marginTop: 8, display: "grid", gap: 6 }}>
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={qNet} onChange={(e) => searchGlobal(e.target.value)} placeholder="ابحث بأي اسم أو Chain ID (مثل Avalanche أو 10)..." />
              {found.map((c) => <button key={c.chainId} style={{ ...ghost, marginTop: 0, textAlign: "right" }} onClick={() => pickGlobal(c)}>+ {c.name} ({c.chainId})</button>)}
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={cName} onChange={(e) => setCName(e.target.value)} placeholder="اسم الشبكة (مثل Optimism)" />
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={cId} onChange={(e) => setCId(e.target.value)} placeholder="Chain ID (مثل 10)" />
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={cRpc} onChange={(e) => setCRpc(e.target.value)} placeholder="RPC URL (https://...)" />
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={cSym} onChange={(e) => setCSym(e.target.value)} placeholder="العملة (مثل ETH)" />
              <button style={ghost} onClick={addCustomNet}>إضافة للقائمة و MetaMask</button>
            </div>
          </details>

          <details style={{ marginTop: 10, fontSize: 12, color: "#94a3b8" }}>
            <summary style={{ cursor: "pointer", color: "#4ade80" }}>+ استيراد توكن أو NFT (فحص توثيق إلزامي)</summary>
            <div style={{ marginTop: 8, display: "grid", gap: 6 }}>
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={impAddr} onChange={(e) => setImpAddr(e.target.value)} placeholder="عنوان عقد التوكن أو NFT (0x...)" />
              <button style={ghost} onClick={importTokenOrNft}>فحص التوثيق واستيراد (Token / NFT)</button>
              {impInfo && (
                <div style={{ padding: 8, borderRadius: 10, background: "rgba(15,23,42,0.8)", border: "1px solid " + (impInfo.verified ? "#16a34a" : "#dc2626"), color: impInfo.verified ? "#4ade80" : "#fca5a5" }}>
                  <b>{impInfo.verified ? "✓ موثّق" : "⚠️ غير موثّق — محجوب عن القائمة الرسمية"}</b> — {impInfo.name} ({impInfo.sym}) [{impInfo.type}]
                </div>
              )}
            </div>
          </details>
          <details style={{ marginTop: 10, fontSize: 12, color: "#94a3b8" }}>
            <summary style={{ cursor: "pointer", color: "#cbd5e1" }}>إدارة السيولة والعقود التقنية</summary>
            <div style={{ marginTop: 8, lineHeight: 1.8 }}>
              Pools: <a href={`https://explorer.astnetwork.online/address/${SWAP}#writeContract`} target="_blank" rel="noreferrer" style={{ color: "#f3cf65" }}>ASTSwap (createPool / addLiquidity) ↗</a><br />
              Mailbox: <a href={`https://explorer.astnetwork.online/address/${MAILBOX}`} target="_blank" rel="noreferrer" style={{ color: "#f3cf65", wordBreak: "break-all" }}>{MAILBOX}</a><br />
              FeeRouter: <a href={`https://explorer.astnetwork.online/address/${ROUTER}`} target="_blank" rel="noreferrer" style={{ color: "#f3cf65", wordBreak: "break-all" }}>{ROUTER}</a>
            </div>
          </details>
        </div>
      )}

      {tab === "sale" && (
        <div>
          <div style={pane}>
            <div style={{ fontSize: 12, color: "#94a3b8", marginBottom: 8 }}>شراء مباشر عبر ASTLaunchpadSale (رسوم 1%)</div>
            <input style={{ ...sel, width: "100%", boxSizing: "border-box", marginBottom: 8 }} value={saleId} onChange={(e) => setSaleId(e.target.value)} placeholder="رقم الطرح (Sale ID — مثل 1)" />
            <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={buyAst} onChange={(e) => setBuyAst(e.target.value)} placeholder="المبلغ بـ AST" />
          </div>
          <button style={primary(busy)} disabled={busy} onClick={() => run(() => prepareContractCall({
            contract: getContract({ client, chain: CHAIN, address: SALE }),
            method: "function buy(uint256 id) payable",
            params: [BigInt(saleId || "0")],
            value: pu(buyAst),
          }), "الشراء")}>شراء الآن (Buy)</button>
          <details style={{ marginTop: 12, fontSize: 12, color: "#94a3b8" }}>
            <summary style={{ cursor: "pointer", color: "#cbd5e1" }}>إنشاء طرح جديد (للمشاريع)</summary>
            <div style={{ marginTop: 8, display: "grid", gap: 6 }}>
              <select style={sel} value={newTok} onChange={(e) => setNewTok(e.target.value)}>
                {tokList.map((t) => <option key={t.a} value={t.a}>{t.s}</option>)}
              </select>
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={salePrice} onChange={(e) => setSalePrice(e.target.value)} placeholder="السعر لكل توكن (AST)" />
              <input style={{ ...sel, width: "100%", boxSizing: "border-box" }} value={saleAmt} onChange={(e) => setSaleAmt(e.target.value)} placeholder="الكمية" />
              <button style={ghost} disabled={busy} onClick={() => approveTok(newTok, SALE, saleAmt)}>1. موافقة التوكن</button>
              <button style={primary(busy)} disabled={busy} onClick={() => run(() => prepareContractCall({
                contract: getContract({ client, chain: CHAIN, address: SALE }),
                method: "function createSale(address token, uint256 pricePerToken, uint256 amount) returns (uint256)",
                params: [newTok, pu(salePrice), pu(saleAmt)],
              }), "إنشاء الطرح")}>2. إطلاق البيع</button>
            </div>
          </details>
        </div>
      )}

      {msg && <div style={{ marginTop: 12, fontSize: 12, color: tx ? "#4ade80" : "#fbbf24", textAlign: "center" }}>{msg}</div>}
      {tx && <a href={`https://explorer.astnetwork.online/tx/${tx}`} target="_blank" rel="noreferrer" style={{ display: "block", textAlign: "center", marginTop: 4, fontSize: 12, color: "#f3cf65" }}>عرض المعاملة على Blockscout ↗</a>}
    </div>
  );
}
