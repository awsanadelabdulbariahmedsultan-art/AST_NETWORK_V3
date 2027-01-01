import { useState, useEffect } from "react";
import { useActiveAccount } from "thirdweb/react";
const EX="https://explorer.astnetwork.online";
const card={background:"rgba(13,17,28,0.88)",border:"1px solid rgba(212,175,55,0.28)",borderRadius:16,padding:16,margin:"14px auto",maxWidth:520,color:"#e5e7eb",direction:"rtl"};
const row={display:"flex",justifyContent:"space-between",padding:"8px 0",borderBottom:"1px solid #1f2937",fontSize:13};
const fmt=(v,d)=>{const n=Number(v||0)/Math.pow(10,Number(d||18));return Number.isFinite(n)?n.toLocaleString("en-US",{maximumFractionDigits:4}):"0";};
export default function MyAssetsPanel(){
  const acc=useActiveAccount();
  const [toks,setToks]=useState([]);
  const [nfts,setNfts]=useState([]);
  const [tab,setTab]=useState("tok");
  const [busy,setBusy]=useState(false);
  const load=async()=>{
    if(!acc?.address){setToks([]);setNfts([]);return;}
    setBusy(true);
    try{
      const [tr,nr]=await Promise.all([fetch(`${EX}/api/v2/addresses/${acc.address}/tokens?type=ERC-20`),fetch(`${EX}/api/v2/addresses/${acc.address}/nft`)]);
      if(tr.ok){const td=await tr.json();setToks(td.items||[]);}
      if(nr.ok){const nd=await nr.json();setNfts(nd.items||[]);}
    }catch{}
    setBusy(false);
  };
  useEffect(()=>{load();const id=setInterval(load,30000);return()=>clearInterval(id);},[acc?.address]);
  const tokView=toks.length===0?<div style={{color:"#9ca3af",fontSize:12}}>لا توجد توكنات ERC-20 حالياً.</div>:toks.map((it,i)=>{const t=it.token||{};const ad=t.address_hash||t.address||"";return <div key={i} style={row}><a href={`${EX}/token/${ad}`} target="_blank" rel="noreferrer" style={{color:"#d4af37",textDecoration:"none"}}>{t.symbol||t.name||"TOKEN"}</a><b>{fmt(it.value,t.decimals)}</b></div>;});
  const nftView=nfts.length===0?<div style={{color:"#9ca3af",fontSize:12}}>لا توجد NFTs مصكوكة بعد (نفّذ أول Mint على ASTNFT أو ADEWNFT).</div>:nfts.map((it,i)=>{const t=it.token||{};const ad=t.address_hash||t.address||"";return <div key={i} style={row}><a href={`${EX}/token/${ad}/instance/${it.id}`} target="_blank" rel="noreferrer" style={{color:"#d4af37",textDecoration:"none"}}>{t.symbol||t.name||"NFT"} #{it.id}</a><span style={{color:"#4ade80",fontSize:11}}>{t.type||"NFT"}</span></div>;});
  return(<div style={card}>
    <div style={{display:"flex",justifyContent:"space-between",alignItems:"center",marginBottom:10}}>
      <b style={{color:"#d4af37",fontSize:14}}>أصولي (مزامنة حية • AST Network 9041993)</b>
      <button onClick={load} style={{background:"rgba(212,175,55,0.14)",color:"#d4af37",border:"1px solid rgba(212,175,55,0.4)",borderRadius:8,padding:"4px 10px",fontSize:12,cursor:"pointer"}}>{busy?"...":"تحديث"}</button>
    </div>
    {!acc?.address && <div style={{color:"#9ca3af",fontSize:12}}>اربط محفظتك بالأعلى لعرض التوكنات و الـ NFTs مباشرة من المستكشف.</div>}
    {acc?.address && <div>
      <div style={{display:"flex",gap:8,marginBottom:10}}>
        <button onClick={()=>setTab("tok")} style={{flex:1,padding:7,borderRadius:10,border:"none",cursor:"pointer",fontWeight:700,background:tab==="tok"?"#d4af37":"#1f2937",color:tab==="tok"?"#111":"#cbd5e1"}}>التوكنات ({toks.length})</button>
        <button onClick={()=>setTab("nft")} style={{flex:1,padding:7,borderRadius:10,border:"none",cursor:"pointer",fontWeight:700,background:tab==="nft"?"#d4af37":"#1f2937",color:tab==="nft"?"#111":"#cbd5e1"}}>NFTs ({nfts.length})</button>
      </div>
      {tab==="tok" ? tokView : nftView}
    </div>}
  </div>);}
