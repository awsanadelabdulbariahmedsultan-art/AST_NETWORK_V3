const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const network = await hre.ethers.provider.getNetwork();
  const multiSigAddr = process.env.EXISTING_MULTISIG || deployer.address;

  console.log(`Deploying remaining contracts to chainId=${network.chainId} (${hre.network.name})`);
  console.log(`Deployer: ${deployer.address}`);
  console.log(`Using ASTMultiSig admin: ${multiSigAddr}`);

  // 5. Deploy ASTVaultsManager
  const Vaults = await hre.ethers.getContractFactory("ASTVaultsManager");
  const vaults = await Vaults.deploy(multiSigAddr);
  await vaults.waitForDeployment();
  const vaultsAddr = await vaults.getAddress();
  console.log(`ASTVaultsManager deployed at: ${vaultsAddr}`);

  // 6. Deploy ASACollection
  const Collection = await hre.ethers.getContractFactory("ASACollection");
  const collection = await Collection.deploy("Awsan Sultan Art", "ASA", multiSigAddr);
  await collection.waitForDeployment();
  const collectionAddr = await collection.getAddress();
  console.log(`ASACollection deployed at: ${collectionAddr}`);

  const outDir = path.join(__dirname, "..", "deployments");
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, `${hre.network.name}.json`);
  const deployment = {
    network: hre.network.name,
    chainId: Number(network.chainId),
    deployedAt: new Date().toISOString(),
    contracts: {
      ASTMultiSig: multiSigAddr,
      ASTVaultsManager: vaultsAddr,
      ASACollection: collectionAddr
    }
  };
  fs.writeFileSync(outPath, JSON.stringify(deployment, null, 2));
  console.log(`Saved to ${outPath}`);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
