import BridgeAndSwapTools from "./BridgeAndSwapTools";
import { useState } from "react";
import { defineChain, getContract, prepareContractCall, sendTransaction } from "thirdweb";
import { useActiveAccount } from "thirdweb/react";

const CHAIN = defineChain({ id: 9041993, name: "AST Network Mainnet", rpc: "https://rpc.astnetwork.online", nativeCurrency: { name: "AST", symbol: "AST", decimals: 18 } });
const SWAP = "0xbfb17dbe412d3197c5e8421356213f6cfaef5064";
const SALE = "0x5c474bd03f44f825a531698517739ec5a06a6b62";
const ADEW = "0x773957447ab638503b90862a31d913787d28adcf";
const pu = (v, d = 18) => { const [i, f = ""] = String(v || "0").trim().split("."); return BigInt(i || "0") * 10n ** BigInt(d) + BigInt((f + "0".repeat(d)).slice(0, d)); };

const box = { background: "#0f172a", border: "1px solid rgba(212,175,55,0.35)", borderRadius: 16, padding: 16, margin: "16px auto 96px", maxWidth: 460, color: "#fff", direction: "rtl" };
const inp = { width: "100%", padding: "10px 12px", borderRadius: 10, border: "1px solid #334155", background: "#080c14", color: "#fff", marginTop: 8, boxSizing: "border-box", fontSize: 13 };
const btn = { width: "100%", padding: "11px", borderRadius: 10, border: "none", background: "#d4af37", color: "#080c14", fontWeight: 700, marginTop: 10, cursor: "pointer" };
const sub = { ...btn, background: "#1e293b", color: "#d4af37", border: "1px solid #d4af37" };

export default function SuperAppTabs({ client }) {
  const account = useActiveAccount();
  const [tab, setTab] = useState("swap");
  const [msg, setMsg] = useState("");
  const [tx, setTx] = useState("");
  const [busy, setBusy] = useState(false);
  const [poolId, setPoolId] = useState("");
  const [tokenIn, setTokenIn] = useState(ADEW);
  const [amtIn, setAmtIn] = useState("100");
  const [minOut, setMinOut] = useState("0");
  const [saleId, setSaleId] = useState("0");
  const [buyAst, setBuyAst] = useState("10");
  const [saleTok, setSaleTok] = useState(ADEW);
  const [salePrice, setSalePrice] = useState("1");
  const [saleAmt, setSaleAmt] = useState("1000");

  const run = async (fn, label) => {
    if (!account) return setMsg("اربط المحفظة أولاً من الأعلى.");
    setBusy(true); setMsg("جارٍ الإرسال..."); setTx("");
    try {
      const r = await sendTransaction({ transaction: fn(), account });
      setTx(r.transactionHash); setMsg(label + " تم بنجاح ✅");
    } catch (e) { setMsg(e?.message || "تعذّر التنفيذ"); }
    setBusy(false);
  };

  const approve = (tok, spender, amt) => run(() => prepareContractCall({
    contract: getContract({ client, chain: CHAIN, address: tok.trim().toLowerCase() }),
    method: "function approve(address spender, uint256 value) returns (bool)",
    params: [spender, pu(amt)],
  }), "الموافقة (Approve)");

  return (
    <div style={box}>
      <div style={{ display: "flex", gap: 6, marginBottom: 12 }}>
        {[["swap", "Swap (DEX)"], ["sale", "Sale (بيع مباشر)"], ["bridge", "Bridge"]].map(([k, t]) => (
          <button key={k} onClick={() => { setTab(k); setMsg(""); setTx(""); }} style={{ flex: 1, padding: "8px 4px", borderRadius: 8, border: "1px solid #d4af37", background: tab === k ? "#d4af37" : "transparent", color: tab === k ? "#080c14" : "#d4af37", fontWeight: 700, fontSize: 12, cursor: "pointer" }}>{t}</button>
        ))}
      </div>

      {tab === "swap" && (<>
        <div style={{ fontSize: 12, color: "#94a3b8" }}>مبادلة فورية عبر ASTSwap (عمولة 0.30%)</div>
        <input style={inp} placeholder="Pool ID (bytes32)" value={poolId} onChange={(e) => setPoolId(e.target.value)} />
        <input style={inp} placeholder="Token In Address" value={tokenIn} onChange={(e) => setTokenIn(e.target.value)} />
        <input style={inp} placeholder="Amount In" value={amtIn} onChange={(e) => setAmtIn(e.target.value)} />
        <input style={inp} placeholder="Min Out (0 = افتراضي)" value={minOut} onChange={(e) => setMinOut(e.target.value)} />
        <button style={sub} disabled={busy} onClick={() => approve(tokenIn, SWAP, amtIn)}>1) Approve Token</button>
        <button style={btn} disabled={busy} onClick={() => run(() => prepareContractCall({
          contract: getContract({ client, chain: CHAIN, address: SWAP }),
          method: "function swap(bytes32 id, address tokenIn, uint256 amtIn, uint256 minOut) returns (uint256)",
          params: [poolId.trim(), tokenIn.trim().toLowerCase(), pu(amtIn), pu(minOut)],
        }), "التبادل (Swap)")}>2) Execute Swap</button>
      </>)}

      {tab === "sale" && (<>
        <div style={{ fontSize: 12, color: "#94a3b8" }}>شراء أو إنشاء بيع عبر ASTLaunchpadSale (عمولة 1%)</div>
        <input style={inp} placeholder="Sale ID للشراء" value={saleId} onChange={(e) => setSaleId(e.target.value)} />
        <input style={inp} placeholder="المبلغ بالـ AST" value={buyAst} onChange={(e) => setBuyAst(e.target.value)} />
        <button style={btn} disabled={busy} onClick={() => run(() => prepareContractCall({
          contract: getContract({ client, chain: CHAIN, address: SALE }),
          method: "function buy(uint256 id) payable",
          params: [BigInt(saleId || "0")],
          value: pu(buyAst),
        }), "الشراء")}>شراء من البيع (Buy)</button>
        <div style={{ borderTop: "1px solid #1e293b", margin: "12px 0", paddingTop: 8, fontSize: 12, color: "#d4af37" }}>إنشاء بيع جديد لمشروعك:</div>
        <input style={inp} placeholder="Token Address" value={saleTok} onChange={(e) => setSaleTok(e.target.value)} />
        <input style={inp} placeholder="السعر لكل توكن (AST)" value={salePrice} onChange={(e) => setSalePrice(e.target.value)} />
        <input style={inp} placeholder="إجمالي التوكنات للبيع" value={saleAmt} onChange={(e) => setSaleAmt(e.target.value)} />
        <button style={sub} disabled={busy} onClick={() => approve(saleTok, SALE, saleAmt)}>1) Approve Token</button>
        <button style={btn} disabled={busy} onClick={() => run(() => prepareContractCall({
          contract: getContract({ client, chain: CHAIN, address: SALE }),
          method: "function createSale(address token, uint256 priceWeiPerToken, uint256 totalTokens) returns (uint256)",
          params: [saleTok.trim().toLowerCase(), pu(salePrice), pu(saleAmt)],
        }), "إنشاء البيع")}>2) Create Sale</button>
      </>)}

      {tab === "bridge" && (
        <div style={{ fontSize: 13, lineHeight: 1.7, color: "#cbd5e1" }}>
          <b style={{ color: "#d4af37" }}>جسر متعدد الشبكات (Hyperlane Warp Route)</b><br />
          الحالة: <b>قريباً — قيد التجهيز</b> (لن نفتح النقل الحي قبل نقل ملكية العقود لمحفظة نظيفة وتشغيل الـ Relayer).<br />
          الشبكات المستهدفة: AST Mainnet (9041993) ⇄ Base • BSC • Polygon • Ethereum • Arbitrum.<br />
          <div style={{ marginTop: 10, padding: "8px 10px", borderRadius: 10, border: "1px solid #334155", fontSize: 12 }}>عقد توجيه الرسوم الموثّق (<b>ASTBridgeFeeRouter</b> — 0.05%: 30% / 70% ASTMultiSig):<br /><a href="https://explorer.astnetwork.online/address/0x2126cB6D7fF00A8771287CF44301341c61ADf2A6" target="_blank" rel="noreferrer" style={{ color: "#d4af37", wordBreak: "break-all" }}>0x2126cB6D7fF00A8771287CF44301341c61ADf2A6</a><br /><span style={{ color: "#94a3b8" }}>bridgeTarget: address(0) — بانتظار Hyperlane Warp Route</span></div>
        </div>
      )}

      {msg && <div style={{ marginTop: 10, fontSize: 12, color: tx ? "#4ade80" : "#fbbf24", wordBreak: "break-word" }}>{msg}</div>}
      {tx && <a href={`https://explorer.astnetwork.online/tx/${tx}`} target="_blank" rel="noreferrer" style={{ display: "block", marginTop: 4, fontSize: 12, color: "#d4af37" }}>عرض المعاملة على المستكشف ↗</a>}
      <BridgeAndSwapTools />
    </div>
  );
}
