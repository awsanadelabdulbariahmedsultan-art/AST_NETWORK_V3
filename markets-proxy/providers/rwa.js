export const isConfigured=()=>Boolean(process.env.RWA_API_URL&&process.env.RWA_API_KEY);
const base=()=>process.env.RWA_API_URL.replace(/\/$/,"");
const hdr=()=>({"Authorization":"Bearer "+process.env.RWA_API_KEY,"Content-Type":"application/json"});
export async function quote(symbol){const s=symbol.toUpperCase();const r=await fetch(base()+"/quote?symbol="+encodeURIComponent(s),{headers:hdr()});const d=await r.json();if(!r.ok)throw new Error(d.error||"rwa quote error");return {provider:"rwa",issuer:process.env.RWA_ISSUER||"custom",symbol:s,...d};}
export async function positions(){const r=await fetch(base()+"/positions",{headers:hdr()});const d=await r.json();if(!r.ok)throw new Error(d.error||"rwa positions error");return d;}
export async function placeOrder({symbol,qty,side,wallet}){const r=await fetch(base()+"/orders",{method:"POST",headers:hdr(),body:JSON.stringify({symbol:symbol.toUpperCase(),qty:Number(qty),side,wallet})});const d=await r.json();if(!r.ok)throw new Error(d.error||"rwa order error");return {provider:"rwa",issuer:process.env.RWA_ISSUER||"custom",...d};}
