const fs = require("fs");
const path = require("path");
const hre = require("hardhat");

async function deployOne(name, args, txOpts) {
  console.log(`-> Deploying ${name}...`);
  const Factory = await hre.ethers.getContractFactory(name);
  const c = await Factory.deploy(...args, txOpts);
  const tx = c.deploymentTransaction();
  console.log(`   tx: ${tx.hash}`);
  const receipt = await tx.wait(1);
  const addr = await c.getAddress();
  const code = await hre.ethers.provider.getCode(addr);
  console.log(`   ${name}: ${addr} (block ${receipt.blockNumber}, bytes=${(code.length - 2) / 2})`);
  return addr;
}

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const net = await hre.ethers.provider.getNetwork();
  const chainId = Number(net.chainId);
  const TREASURY = hre.ethers.getAddress("0xb636d3e19d1e61460367c2aec1d7e171978eeabd");
  const LABEL = chainId === 9041993 ? "AST Network Mainnet" : `Chain-${chainId}`;
  const txOpts = chainId === 9041993 ? { gasPrice: 0n, type: 0 } : {};

  const nftAddr = await deployOne("ASTNFTFactory", [deployer.address, LABEL, 0n, 100, TREASURY], txOpts);
  const royaltyAddr = await deployOne("ASTNFTRoyaltyFactory", [deployer.address, LABEL, 0n, 100, TREASURY], txOpts);

  const p = path.join(__dirname, "..", "deployments", `launchpad-${hre.network.name}.json`);
  const m = JSON.parse(fs.readFileSync(p, "utf8"));
  m.contracts.ASTNFTFactory = nftAddr;
  m.contracts.ASTNFTRoyaltyFactory = royaltyAddr;
  m.updatedAt = new Date().toISOString();
  fs.writeFileSync(p, JSON.stringify(m, null, 2));
  console.log("Updated manifest:", p);
}

main().catch((err) => { console.error(err); process.exit(1); });
