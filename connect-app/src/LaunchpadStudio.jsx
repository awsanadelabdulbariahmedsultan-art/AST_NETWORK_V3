import React, { useState } from "react";
import { defineChain, getContract, prepareContractCall, sendTransaction } from "thirdweb";
import { ConnectButton, useActiveAccount, useSwitchActiveWalletChain } from "thirdweb/react";

const AST = defineChain({
  id: 9041993,
  name: "AST Network Mainnet",
  nativeCurrency: { name: "AST", symbol: "AST", decimals: 18 },
  rpc: "https://rpc.astnetwork.online",
  blockExplorers: [{ name: "AST Explorer", url: "https://explorer.astnetwork.online" }],
});
const EX = "https://explorer.astnetwork.online";
const F = {
  ASTTokenFactory: "0x4A169d10b3575741814ae4859D601ec16Bb57F3d",
  ASTNFTFactory: "0x85b063aB101BbC9a66A34c267904a0633b3b465A",
  ASTNFTRoyaltyFactory: "0x65E78b2f4FA902B8bA7b6069837cA1009f196EDf",
  ASTMultiTokenFactory: "0xbB16032BBB9B9Cb0a77Defc4C43338246DBa430b",
};
const CORE = [
  ["ASTSwap", "0xbfb17dbe412D3197c5e8421356213f6CFAEF5064"],
  ["ASTLaunchpadSale", "0x5c474Bd03f44f825a531698517739eC5a06a6B62"],
  ["AWSAN DEW (ADEW)", "0x773957447ab638503b90862a31d913787d28adcf"],
  ["ASTMultiSig", "0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd"],
  ["ASTToken", "0x00a56c683577C1da6e72Cb2A6e32772EccBdf8Dd"],
  ["GoldPriceOracle", "0x8bDedD82A0c22436A7052244801d92dAf31d9412"],
  ["ASTGoldTreasury", "0x6c3Fa9883D6a04a2e8645E680BC4A6A244c0aAe4"],
  ["ASTVaultsManager", "0x314E79b76C25B2DCaaF85D5c9fA428dBD679f108"],
  ["ASACollection", "0x06291B33a7Ea83b1fCa0Da4DE8816b249B0Fdac3"],
];
const pu = (v, d) => {
  const [w, f = ""] = String(v || "0").trim().split(".");
  return BigInt(w + (f + "0".repeat(d)).slice(0, d));
};
const MODES = [
  ["ERC20_FIXED", "ERC-20 Fixed"],
  ["ERC20_MINTABLE", "ERC-20 Mintable"],
  ["ERC721", "ERC-721 NFT"],
  ["ERC721_ROYALTY", "ERC-721 Royalty"],
  ["ERC1155", "ERC-1155 Multi"],
];

const EXTRA_CHAINS = [
  defineChain({ id: 4663, name: "Robinhood Chain", rpc: "https://rpc.mainnet.chain.robinhood.com", nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 }, blockExplorers: [{ name: "Blockscout", url: "https://robinhoodchain.blockscout.com" }] }),
  defineChain({ id: 1, name: "Ethereum", rpc: "https://ethereum-rpc.publicnode.com", nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 } }),
  defineChain({ id: 8453, name: "Base", rpc: "https://mainnet.base.org", nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 } }),
  defineChain({ id: 56, name: "BSC", rpc: "https://bsc-dataseed.binance.org", nativeCurrency: { name: "BNB", symbol: "BNB", decimals: 18 } }),
  defineChain({ id: 137, name: "Polygon", rpc: "https://polygon-bor-rpc.publicnode.com", nativeCurrency: { name: "POL", symbol: "POL", decimals: 18 } }),
  defineChain({ id: 42161, name: "Arbitrum", rpc: "https://arb1.arbitrum.io/rpc", nativeCurrency: { name: "Ether", symbol: "ETH", decimals: 18 } }),
];
const ALL_CHAINS = [AST, ...EXTRA_CHAINS];

export default function LaunchpadStudio({ client }) {
  const account = useActiveAccount();
  const switchChain = useSwitchActiveWalletChain();
  const [mode, setMode] = useState("ERC20_FIXED");
  const [name, setName] = useState("");
  const [symbol, setSymbol] = useState("");
  const [decimals, setDecimals] = useState("18");
  const [supply, setSupply] = useState("100000000");
  const [maxCap, setMaxCap] = useState("500000000");
  const [maxSupply, setMaxSupply] = useState("1000");
  const [mintPrice, setMintPrice] = useState("10");
  const [baseURI, setBaseURI] = useState("ipfs://");
  const [bps, setBps] = useState("500");
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState("");
  const [res, setRes] = useState(null);

  async function onDeploy(e) {
    e.preventDefault(); setErr(""); setRes(null);
    if (!account) return setErr("Connect wallet first");
    setBusy(true);
    try {
      await switchChain(AST);
      const d = Math.min(18, Math.max(0, Number(decimals) || 18));
      let tx, fn = "ASTTokenFactory";
      if (mode === "ERC20_FIXED") {
        tx = prepareContractCall({ contract: getContract({ client, chain: AST, address: F.ASTTokenFactory.toLowerCase() }), method: "function createFixedToken(string,string,uint256,uint8) payable returns (address)", params: [name.trim(), symbol.trim().toUpperCase(), pu(supply, d), d], value: 0n });
      } else if (mode === "ERC20_MINTABLE") {
        tx = prepareContractCall({ contract: getContract({ client, chain: AST, address: F.ASTTokenFactory.toLowerCase() }), method: "function createMintableToken(string,string,uint256,uint256,uint8) payable returns (address)", params: [name.trim(), symbol.trim().toUpperCase(), pu(supply, d), pu(maxCap, d), d], value: 0n });
      } else if (mode === "ERC721") {
        fn = "ASTNFTFactory";
        tx = prepareContractCall({ contract: getContract({ client, chain: AST, address: F.ASTNFTFactory.toLowerCase() }), method: "function createERC721(string,string,uint256,uint256,string) payable returns (address)", params: [name.trim(), symbol.trim().toUpperCase(), BigInt(maxSupply || "0"), pu(mintPrice, 18), baseURI.trim()], value: 0n });
      } else if (mode === "ERC721_ROYALTY") {
        fn = "ASTNFTRoyaltyFactory";
        tx = prepareContractCall({ contract: getContract({ client, chain: AST, address: F.ASTNFTRoyaltyFactory.toLowerCase() }), method: "function createERC721Royalty(string,string,uint256,uint256,string,address,uint96) payable returns (address)", params: [name.trim(), symbol.trim().toUpperCase(), BigInt(maxSupply || "0"), pu(mintPrice, 18), baseURI.trim(), account.address, BigInt(bps || "500")], value: 0n });
      } else {
        fn = "ASTMultiTokenFactory";
        tx = prepareContractCall({ contract: getContract({ client, chain: AST, address: F.ASTMultiTokenFactory.toLowerCase() }), method: "function createERC1155(string,string,string) payable returns (address)", params: [name.trim(), symbol.trim().toUpperCase(), baseURI.trim()], value: 0n });
      }
      const s = await sendTransaction({ transaction: tx, account });
      setRes({ tx: s.transactionHash, fn });
    } catch (x) { setErr(x?.shortMessage || x?.message || "Failed"); }
    setBusy(false);
  }

  const card = { background: "#121826", border: "1px solid rgba(212,175,55,.3)", borderRadius: 14, padding: 18, marginTop: 20, color: "#f3f4f6" };
  const inp = { width: "100%", padding: 10, borderRadius: 8, border: "1px solid #334155", background: "#080c14", color: "#fff", marginTop: 4, boxSizing: "border-box" };
  return (
    <section id="launchpad-studio" style={{ maxWidth: 940, margin: "24px auto", padding: "0 14px" }}>
      <div style={card}>
        <div style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", gap: 10 }}>
          <div><b style={{ color: "#d4af37", fontSize: 12 }}>AST MAINNET • 9041993</b><h2 style={{ margin: "4px 0" }}>Token &amp; NFT Launchpad Studio</h2><small style={{ color: "#9ca3af" }}>Launch Fee: <b style={{ color: "#16c784" }}>0 AST</b> • NFT Mint Fee: 1%</small></div>
          {client && <ConnectButton client={client} chain={AST} chains={ALL_CHAINS} />}
        </div>
        <div style={{ display: "flex", flexWrap: "wrap", gap: 8, marginTop: 14 }}>
          {MODES.map(([id, label]) => (
            <button key={id} type="button" onClick={() => setMode(id)} style={{ padding: "8px 12px", borderRadius: 10, cursor: "pointer", border: mode === id ? "1.5px solid #d4af37" : "1px solid #334155", background: mode === id ? "rgba(212,175,55,.15)" : "#0b0f17", color: mode === id ? "#d4af37" : "#fff", fontWeight: 600 }}>{label}</button>
          ))}
        </div>
        <form onSubmit={onDeploy} style={{ marginTop: 12, display: "grid", gap: 10 }}>
          <input style={inp} placeholder="Name (e.g. AWSAN DEW)" value={name} onChange={(e) => setName(e.target.value)} required />
          <input style={inp} placeholder="Symbol (e.g. ADEW)" value={symbol} onChange={(e) => setSymbol(e.target.value)} required />
          {(mode === "ERC20_FIXED" || mode === "ERC20_MINTABLE") && (<><input style={inp} placeholder="Initial Supply" value={supply} onChange={(e) => setSupply(e.target.value)} />{mode === "ERC20_MINTABLE" && <input style={inp} placeholder="Max Cap" value={maxCap} onChange={(e) => setMaxCap(e.target.value)} />}<input style={inp} placeholder="Decimals (18)" value={decimals} onChange={(e) => setDecimals(e.target.value)} /></>)}
          {(mode === "ERC721" || mode === "ERC721_ROYALTY") && (<><input style={inp} placeholder="Max Supply" value={maxSupply} onChange={(e) => setMaxSupply(e.target.value)} /><input style={inp} placeholder="Mint Price (AST)" value={mintPrice} onChange={(e) => setMintPrice(e.target.value)} /></>)}
          {(mode === "ERC721" || mode === "ERC721_ROYALTY" || mode === "ERC1155") && <input style={inp} placeholder="Base URI (ipfs://CID/)" value={baseURI} onChange={(e) => setBaseURI(e.target.value)} />}
          {mode === "ERC721_ROYALTY" && <input style={inp} placeholder="Royalty BPS (500 = 5%)" value={bps} onChange={(e) => setBps(e.target.value)} />}
          <small style={{ color: "#9ca3af" }}>Owner: <code style={{ color: "#d4af37" }}>{account ? account.address : "Connect wallet"}</code></small>
          <button type="submit" disabled={busy || !account} style={{ padding: 12, borderRadius: 10, border: "none", background: account ? "#d4af37" : "#374151", color: "#080c14", fontWeight: 800, cursor: "pointer" }}>{busy ? "Deploying..." : "Deploy Now"}</button>
        </form>
        {err && <div style={{ marginTop: 10, color: "#fca5a5", fontSize: 13 }}>{err}</div>}
        {res && <div style={{ marginTop: 12, padding: 12, borderRadius: 10, border: "1px solid #16c784", fontSize: 13 }}><b>Deployed via {res.fn}</b> — <a href={`${EX}/tx/${res.tx}`} target="_blank" rel="noreferrer" style={{ color: "#d4af37" }}>View Tx on Explorer ↗</a></div>}
      </div>
      <div style={card}>
        <h3 style={{ margin: "0 0 10px", color: "#d4af37", fontSize: 15 }}>Verified Official Contracts (16/16 + Hyperlane Core)</h3>
        {[...Object.entries(F), ...CORE].map(([n, a]) => (
          <div key={a} style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", padding: "6px 0", borderBottom: "1px solid rgba(255,255,255,.06)", fontSize: 12 }}>
            <span><b style={{ color: "#16c784" }}>✓</b> {n}</span>
            <a href={`${EX}/address/${a}`} target="_blank" rel="noreferrer" style={{ color: "#d4af37", fontFamily: "monospace" }}>{a}</a>
          </div>
        ))}
      </div>
    </section>
  );
}
