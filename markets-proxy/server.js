import express from "express";
import cors from "cors";
import * as alpaca from "./providers/alpaca.js";
import * as ibkr from "./providers/ibkr.js";
import * as rwa from "./providers/rwa.js";
const app=express();
app.use(express.json());
app.use(cors({origin:(process.env.ALLOWED_ORIGIN||"https://connect.astnetwork.online").split(",")}));
const P={alpaca,ibkr,rwa};
const DP={SPY:585.4,QQQ:512.8,VTI:291.2,GLD:244.6,AAPL:229.1,MSFT:424.5,NVDA:138.7};
const isDemo=()=>process.env.DEMO_MODE==="true";
const pick=(name)=>{const k=(name||process.env.DEFAULT_PROVIDER||"alpaca").toLowerCase();return [k,P[k]];};
const checkKyc=(req,res,demo)=>{
  const w=(req.headers["x-wallet-address"]||"").toLowerCase();
  if(!w)return res.status(401).json({error:"Missing X-Wallet-Address"});
  if(!demo&&process.env.KYC_REQUIRED!=="false"){
    const ok=(process.env.KYC_APPROVED_WALLETS||"").toLowerCase().split(",").map(x=>x.trim()).filter(Boolean);
    if(!ok.includes(w))return res.status(403).json({error:"Wallet not KYC-approved"});
  }
  return w;
};
app.get("/api/markets/health",(_,res)=>res.json({ok:true,demoMode:isDemo(),defaultProvider:process.env.DEFAULT_PROVIDER||"alpaca",providers:{alpaca:alpaca.isConfigured(),ibkr:ibkr.isConfigured(),rwa:rwa.isConfigured()},kycRequired:process.env.KYC_REQUIRED!=="false"}));
app.get("/api/markets/quote",async(req,res)=>{const [k,p]=pick(req.query.provider);if(!p)return res.status(400).json({error:"Unknown provider"});const sym=String(req.query.symbol||"SPY").toUpperCase();if(!p.isConfigured()){if(isDemo())return res.json({provider:k,symbol:sym,price:DP[sym]||100,simulated:true});return res.status(503).json({error:"Provider not configured: "+k});}try{res.json(await p.quote(sym));}catch(e){res.status(502).json({error:e.message});}});
app.get("/api/markets/positions",async(req,res)=>{const [k,p]=pick(req.query.provider);if(!p)return res.status(400).json({error:"Unknown provider"});if(!p.isConfigured()){if(isDemo())return res.json({provider:k,simulated:true,positions:[]});return res.status(503).json({error:"Provider not configured: "+k});}try{res.json(await p.positions());}catch(e){res.status(502).json({error:e.message});}});
app.post("/api/markets/order",async(req,res)=>{const [k,p]=pick(req.body?.provider);if(!p)return res.status(400).json({error:"Unknown provider"});const useDemo=!p.isConfigured()&&isDemo();const w=checkKyc(req,res,useDemo);if(typeof w!=="string")return;const {symbol,qty,side,conid}=req.body||{};if(!symbol||!(Number(qty)>0)||!["buy","sell"].includes(side))return res.status(400).json({error:"Invalid order params"});if(useDemo)return res.json({provider:k,id:"DEMO-"+Date.now(),status:"simulated",symbol:String(symbol).toUpperCase(),qty:Number(qty),side,simulated:true});if(!p.isConfigured())return res.status(503).json({error:"Provider not configured: "+k});try{res.json(await p.placeOrder({symbol,qty,side,conid,wallet:w}));}catch(e){res.status(502).json({error:e.message});}});
const port=Number(process.env.PORT||4100);
app.listen(port,()=>console.log("AST Markets Proxy listening on :"+port));
