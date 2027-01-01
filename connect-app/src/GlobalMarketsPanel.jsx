import { useState } from "react";
import { useActiveAccount } from "thirdweb/react";
const API=(import.meta.env.VITE_MARKETS_API_URL||"").replace(/\/$/,"");
const SYMS=["SPY","QQQ","VTI","GLD","AAPL","MSFT","NVDA"];
const card={background:"rgba(13,17,28,0.88)",border:"1px solid rgba(212,175,55,0.28)",borderRadius:16,padding:16,margin:"14px auto",maxWidth:520,color:"#e5e7eb",direction:"rtl"};
const inp={width:"100%",boxSizing:"border-box",background:"#0b1220",color:"#fff",border:"1px solid #334155",borderRadius:10,padding:"9px 10px",fontSize:13,marginBottom:8};
export default function GlobalMarketsPanel(){
  const acc=useActiveAccount();
  const [sym,setSym]=useState("SPY");
  const [qty,setQty]=useState("1");
  const [side,setSide]=useState("buy");
  const [quote,setQuote]=useState(null);
  const [msg,setMsg]=useState("");
  const [busy,setBusy]=useState(false);
  const getQuote=async(s)=>{
    setSym(s); if(!API) return setMsg("بانتظار ضبط VITE_MARKETS_API_URL على Render للربط مع الخادم الخلفي الآمن.");
    setBusy(true); setMsg("");
    try{const r=await fetch(`${API}/api/markets/quote?symbol=${encodeURIComponent(s)}`);const d=await r.json();setQuote(d);}catch{setMsg("تعذر جلب السعر من الخادم الخلفي.");}
    setBusy(false);
  };
  const submit=async()=>{
    if(!API) return; if(!acc?.address) return setMsg("اربط محفظتك أولاً.");
    setBusy(true); setMsg("");
    try{const r=await fetch(`${API}/api/markets/order`,{method:"POST",headers:{"Content-Type":"application/json","X-Wallet-Address":acc.address},body:JSON.stringify({symbol:sym.toUpperCase(),qty:Number(qty),side})});const d=await r.json();setMsg(r.ok?"✅ تم إرسال الأمر: "+(d.id||d.status||"OK"):"⚠️ "+(d.error||"فشل الأمر"));}catch{setMsg("تعذر الاتصال بالخادم الخلفي.");}
    setBusy(false);
  };
  return(<div style={card}>
    <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:8}}>
      <b style={{color:"#d4af37",fontSize:14}}>الأسواق والصناديق العالمية (Stocks & ETFs)</b>
      <span style={{fontSize:11,color:API?"#4ade80":"#fbbf24"}}>{API?"● متصل بالخادم الخلفي":"● بانتظار API الخلفي"}</span>
    </div>
    <div style={{fontSize:11,color:"#9ca3af",marginBottom:10}}>مفاتيح الوسيط المالي (Alpaca / IBKR / RWA) تُحفظ حصراً في الخادم الخلفي عبر ENV — لا تُخزّن أبداً في المتصفح.</div>
    <div style={{display:"flex",flexWrap:"wrap",gap:6,marginBottom:10}}>{SYMS.map((s)=>(<button key={s} onClick={()=>getQuote(s)} style={{padding:"4px 10px",borderRadius:8,border:"1px solid #334155",cursor:"pointer",fontSize:12,background:sym===s?"#d4af37":"#0f172a",color:sym===s?"#111":"#e5e7eb",fontWeight:700}}>{s}</button>))}</div>
    <input style={inp} value={sym} onChange={(e)=>setSym(e.target.value.toUpperCase())} placeholder="الرمز (مثال: SPY, AAPL, VTI)"/>
    {quote&&<div style={{fontSize:12,color:"#4ade80",marginBottom:8}}>آخر سعر {quote.symbol||sym}: <b>{quote.price??quote.ask??"—"}</b></div>}
    <div style={{display:"flex",gap:8,marginBottom:8}}>
      <button onClick={()=>setSide("buy")} style={{flex:1,padding:8,borderRadius:10,border:"none",cursor:"pointer",fontWeight:700,background:side==="buy"?"#16a34a":"#1f2937",color:"#fff"}}>شراء (Buy)</button>
      <button onClick={()=>setSide("sell")} style={{flex:1,padding:8,borderRadius:10,border:"none",cursor:"pointer",fontWeight:700,background:side==="sell"?"#dc2626":"#1f2937",color:"#fff"}}>بيع (Sell)</button>
    </div>
    <input style={inp} type="number" min="0.01" step="0.01" value={qty} onChange={(e)=>setQty(e.target.value)} placeholder="الكمية"/>
    <button onClick={submit} disabled={!API||busy} style={{width:"100%",padding:10,borderRadius:12,border:"none",fontWeight:800,cursor:API?"pointer":"not-allowed",background:API?"#d4af37":"#334155",color:API?"#111":"#94a3b8"}}>{API?(busy?"جاري التنفيذ...":(side==="buy"?"تنفيذ شراء ":"تنفيذ بيع ")+sym):"مغلق مؤقتاً حتى ربط VITE_MARKETS_API_URL"}</button>
    {msg&&<div style={{marginTop:8,fontSize:12,color:"#fbbf24"}}>{msg}</div>}
  </div>);}
