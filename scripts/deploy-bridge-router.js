const fs = require("fs");
const hre = require("hardhat");
async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const treasury = "0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd"; // ASTMultiSig
  const founder = process.env.FOUNDER_FEE_WALLET || deployer.address;
  const F = await hre.ethers.getContractFactory("ASTBridgeFeeRouter");
  const c = await F.deploy(treasury, founder, deployer.address, { gasPrice: 0n, type: 0 });
  await c.waitForDeployment();
  const addr = await c.getAddress();
  fs.writeFileSync("deployments/bridge-besu.json", JSON.stringify({ chainId: 9041993, ASTBridgeFeeRouter: addr, treasury, founderWallet: founder, owner: deployer.address, feeBps: 5, founderShareBps: 3000, maxFeeBps: 50 }, null, 2));
  console.log("ASTBridgeFeeRouter:", addr);
}
main().catch((e) => { console.error(e); process.exit(1); });
