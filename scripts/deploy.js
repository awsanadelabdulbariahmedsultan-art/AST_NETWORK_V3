const hre = require("hardhat");
const fs = require("fs");
const path = require("path");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const network = await hre.ethers.provider.getNetwork();
  console.log(`Deploying AST Network V3 to chainId=${network.chainId} (${hre.network.name})`);
  console.log(`Deployer: ${deployer.address}`);

  const ownersEnv = (process.env.MULTISIG_OWNERS || "")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
  const owners = ownersEnv.length > 0 ? ownersEnv : [deployer.address];
  const required = Math.min(
    Number(process.env.MULTISIG_REQUIRED_CONFIRMATIONS || 1),
    owners.length
  );

  // 1. Deploy MultiSig Governance
  const MultiSig = await hre.ethers.getContractFactory("ASTMultiSig");
  const multiSig = await MultiSig.deploy(owners, required);
  await multiSig.waitForDeployment();
  const multiSigAddr = await multiSig.getAddress();
  console.log(`ASTMultiSig deployed at: ${multiSigAddr}`);

  // 2. Deploy ASTToken (1B max, 250M initial)
  const maxSupply = hre.ethers.parseEther(process.env.AST_MAX_SUPPLY || "1000000000");
  const initialSupply = hre.ethers.parseEther(process.env.AST_CIRCULATING_SUPPLY || "250000000");
  const Token = await hre.ethers.getContractFactory("ASTToken");
  const token = await Token.deploy(
    process.env.AST_TOKEN_NAME || "AST Network Token",
    process.env.AST_TOKEN_SYMBOL || "AST",
    maxSupply,
    initialSupply,
    multiSigAddr
  );
  await token.waitForDeployment();
  const tokenAddr = await token.getAddress();
  console.log(`ASTToken deployed at: ${tokenAddr}`);

  // 3. Deploy GoldPriceOracle (uses configured Chainlink feed or placeholder notice)
  const feedAddr = process.env.CHAINLINK_XAU_USD_FEED || deployer.address;
  const maxStaleness = 3600; // 1 hour
  const Oracle = await hre.ethers.getContractFactory("GoldPriceOracle");
  const oracle = await Oracle.deploy(feedAddr, maxStaleness, multiSigAddr);
  await oracle.waitForDeployment();
  const oracleAddr = await oracle.getAddress();
  console.log(`GoldPriceOracle deployed at: ${oracleAddr}`);

  // 4. Deploy ASTGoldTreasury
  const Treasury = await hre.ethers.getContractFactory("ASTGoldTreasury");
  const treasury = await Treasury.deploy(oracleAddr, multiSigAddr);
  await treasury.waitForDeployment();
  const treasuryAddr = await treasury.getAddress();
  console.log(`ASTGoldTreasury deployed at: ${treasuryAddr}`);

  // 5. Deploy ASTVaultsManager
  const Vaults = await hre.ethers.getContractFactory("ASTVaultsManager");
  const vaults = await Vaults.deploy(multiSigAddr);
  await vaults.waitForDeployment();
  const vaultsAddr = await vaults.getAddress();
  console.log(`ASTVaultsManager deployed at: ${vaultsAddr}`);

  // 6. Deploy ASACollection
  const Collection = await hre.ethers.getContractFactory("ASACollection");
  const collection = await Collection.deploy("AST Certified Assets", "ASA", multiSigAddr);
  await collection.waitForDeployment();
  const collectionAddr = await collection.getAddress();
  console.log(`ASACollection deployed at: ${collectionAddr}`);

  const deployment = {
    network: hre.network.name,
    chainId: Number(network.chainId),
    deployedAt: new Date().toISOString(),
    contracts: {
      ASTMultiSig: multiSigAddr,
      ASTToken: tokenAddr,
      GoldPriceOracle: oracleAddr,
      ASTGoldTreasury: treasuryAddr,
      ASTVaultsManager: vaultsAddr,
      ASACollection: collectionAddr
    }
  };

  const outDir = path.join(__dirname, "..", "deployments");
  fs.mkdirSync(outDir, { recursive: true });
  const outPath = path.join(outDir, `${hre.network.name}.json`);
  fs.writeFileSync(outPath, JSON.stringify(deployment, null, 2));
  console.log(`Deployment manifest saved to ${outPath}`);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
