const hre = require("hardhat");
const fs = require("fs");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const treasury = hre.ethers.getAddress("0xB636D3E19d1E61460367C2aeC1D7e171978eeaBd");
  const txOpts = { gasPrice: 0n, type: 0 };

  const Sale = await hre.ethers.getContractFactory("ASTLaunchpadSale");
  const sale = await Sale.deploy(treasury, txOpts);
  await sale.waitForDeployment();
  const saleAddr = await sale.getAddress();

  const Swap = await hre.ethers.getContractFactory("ASTSwap");
  const swap = await Swap.deploy(txOpts);
  await swap.waitForDeployment();
  const swapAddr = await swap.getAddress();

  const out = {
    network: hre.network.name,
    chainId: 9041993,
    deployer: deployer.address,
    treasury,
    ASTLaunchpadSale: saleAddr,
    ASTSwap: swapAddr,
    deployedAt: new Date().toISOString(),
  };
  fs.writeFileSync("deployments/superapp-besu.json", JSON.stringify(out, null, 2));
  console.log(JSON.stringify(out, null, 2));
}

main().catch((e) => { console.error(e); process.exit(1); });
