import React, { useState } from "react";
const MAILBOX="0x4438651C34b4038AC2aDEd68e1B941FdE81CB292";
const ROUTER="0x2126cB6D7fF00A8771287CF44301341c61ADf2A6";
const SWAP="0xbfb17dbe412D3197c5e8421356213f6CFAEF5064";
export default function BridgeAndSwapTools(){
  const [amtIn,setAmtIn]=useState("100");
  const [resIn,setResIn]=useState("10000");
  const [resOut,setResOut]=useState("10000");
  const [slip,setSlip]=useState(1);
  const [status,setStatus]=useState("");
  const ai=Number(amtIn)||0, ri=Number(resIn)||0, ro=Number(resOut)||0;
  const est=(ai>0&&ri>0&&ro>0)?(ai*997*ro)/(ri*1000+ai*997):0;
  const minOut=est*(1-slip/100);
  const switchAst=async()=>{
    if(!window.ethereum){setStatus("افتح الموقع عبر MetaMask للتبديل التلقائي.");return;}
    try{
      await window.ethereum.request({method:"wallet_switchEthereumChain",params:[{chainId:"0x89f849"}]});
      setStatus("تم التبديل إلى AST Network (9041993) ✅");
    }catch(e){
      if(e.code===4902){
        await window.ethereum.request({method:"wallet_addEthereumChain",params:[{chainId:"0x89f849",chainName:"AST Network Mainnet",nativeCurrency:{name:"AST",symbol:"AST",decimals:18},rpcUrls:["https://rpc.astnetwork.online"],blockExplorerUrls:["https://explorer.astnetwork.online"]}]});
        setStatus("تمت إضافة AST Network (9041993) ✅");
      }else{setStatus(e.message||"تعذّر التبديل");}
    }
  };
  const box={marginTop:14,padding:12,borderRadius:12,border:"1px solid #334155",fontSize:12,lineHeight:1.6,color:"#cbd5e1"};
  const inp={width:"100%",padding:"6px 8px",borderRadius:8,border:"1px solid #475569",background:"#0f172a",color:"#f8fafc",marginTop:4,boxSizing:"border-box"};
  const pill=(v)=>({padding:"4px 10px",borderRadius:8,border:"1px solid #d4af37",background:slip===v?"#d4af37":"transparent",color:slip===v?"#0f172a":"#f8fafc",cursor:"pointer",fontWeight:600});
  return (
    <div style={box}>
      <div style={{fontWeight:700,color:"#d4af37",marginBottom:6}}>أدوات Swap & Bridge المتقدمة</div>
      <button onClick={switchAst} style={{width:"100%",padding:"8px 10px",borderRadius:10,border:"none",background:"#d4af37",color:"#0f172a",fontWeight:700,cursor:"pointer",marginBottom:8}}>إضافة / تبديل شبكة AST Network (9041993)</button>
      {status && <div style={{color:"#4ade80",marginBottom:8}}>{status}</div>}
      <div style={{fontWeight:600,marginBottom:4}}>حاسبة السعر الحيّ و Slippage (0.30%):</div>
      <div style={{display:"grid",gridTemplateColumns:"1fr 1fr 1fr",gap:6}}>
        <label>المبلغ<input style={inp} value={amtIn} onChange={e=>setAmtIn(e.target.value)}/></label>
        <label>Reserve In<input style={inp} value={resIn} onChange={e=>setResIn(e.target.value)}/></label>
        <label>Reserve Out<input style={inp} value={resOut} onChange={e=>setResOut(e.target.value)}/></label>
      </div>
      <div style={{display:"flex",gap:6,marginTop:8,alignItems:"center"}}>
        <span>Slippage:</span>
        {[0.5,1,3].map(v=><button key={v} onClick={()=>setSlip(v)} style={pill(v)}>{v}%</button>)}
      </div>
      <div style={{marginTop:8}}>Expected Out: <b>{est.toFixed(4)}</b> | Min Out: <b style={{color:"#4ade80"}}>{minOut.toFixed(4)}</b></div>
      <div style={{marginTop:8,paddingTop:8,borderTop:"1px solid #334155"}}>
        <div>Hyperlane Core: <b style={{color:"#4ade80"}}>Live (0 AST)</b> | Warp Route: <b style={{color:"#fbbf24"}}>Pending Funding</b></div>
        <div>Mailbox: <a href={`https://explorer.astnetwork.online/address/${MAILBOX}`} target="_blank" rel="noreferrer" style={{color:"#d4af37",wordBreak:"break-all"}}>{MAILBOX}</a></div>
        <div>FeeRouter: <a href={`https://explorer.astnetwork.online/address/${ROUTER}`} target="_blank" rel="noreferrer" style={{color:"#d4af37",wordBreak:"break-all"}}>{ROUTER}</a></div>
        <div>ASTSwap (Pools): <a href={`https://explorer.astnetwork.online/address/${SWAP}#writeContract`} target="_blank" rel="noreferrer" style={{color:"#d4af37",wordBreak:"break-all"}}>createPool / addLiquidity</a></div>
      </div>
    </div>
  );
}
