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
  console.log(`   ${name}: ${addr} (block ${receipt.blockNumber})`);
  return addr;
}

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const net = await hre.ethers.provider.getNetwork();
  const chainId = Number(net.chainId);
  const TREASURY = hre.ethers.getAddress("0xb636d3e19d1e61460367c2aec1d7e171978eeabd"); // ASTMultiSig
  const LABEL = chainId === 9041993 ? "AST Network Mainnet" : `Chain-${chainId}`;
  const txOpts = chainId === 9041993 ? { gasPrice: 0n, type: 0 } : {};

  console.log("Deployer:", deployer.address, "| Chain:", chainId, "| Label:", LABEL);
  console.log("Treasury (ASTMultiSig):", TREASURY);

  const tokenFactoryAddr = await deployOne("ASTTokenFactory", [deployer.address, LABEL, 0n, TREASURY], txOpts);
  const nftFactoryAddr = await deployOne("ASTNFTFactory", [deployer.address, LABEL, 0n, 100, TREASURY], txOpts);
  const multiFactoryAddr = await deployOne("ASTMultiTokenFactory", [deployer.address, LABEL, 0n, TREASURY], txOpts);

  const out = {
    network: hre.network.name,
    chainId,
    label: LABEL,
    deployer: deployer.address,
    treasury: TREASURY,
    deployedAt: new Date().toISOString(),
    config: { tokenFeeWei: "0", nftFeeWei: "0", nftFeeBps: 100, multiTokenFeeWei: "0" },
    contracts: {
      ASTTokenFactory: tokenFactoryAddr,
      ASTNFTFactory: nftFactoryAddr,
      ASTMultiTokenFactory: multiFactoryAddr
    }
  };
  const outPath = path.join(__dirname, "..", "deployments", `launchpad-${hre.network.name}.json`);
  fs.mkdirSync(path.dirname(outPath), { recursive: true });
  fs.writeFileSync(outPath, JSON.stringify(out, null, 2));
  console.log("Saved manifest:", outPath);
}

main().catch((err) => { console.error(err); process.exit(1); });
