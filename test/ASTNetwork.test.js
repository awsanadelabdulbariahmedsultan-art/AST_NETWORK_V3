const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("AST Network V3 Core Contracts", function () {
  const EXPECTED_AST_SUPPLY = ethers.parseEther("9041993000");

  it("deploys ASTToken with fixed 9,041,993,000 supply, 0% tax, burn and pause", async function () {
    const [admin, user] = await ethers.getSigners();
    const Token = await ethers.getContractFactory("ASTToken");
    const token = await Token.deploy("Awsan Sultan Token", "AST", 0, 0, admin.address);
    await token.waitForDeployment();

    expect(await token.totalSupply()).to.equal(EXPECTED_AST_SUPPLY);
    expect(await token.balanceOf(admin.address)).to.equal(EXPECTED_AST_SUPPLY);
    expect(await token.AST_PER_GOLD_GRAM()).to.equal(100n);
    expect(await token.GOLD_GRAMS_TARGET()).to.equal(90419930n);

    // 0% transfer tax check
    const amount = ethers.parseEther("1000");
    await token.transfer(user.address, amount);
    expect(await token.balanceOf(user.address)).to.equal(amount);

    // Pause blocks transfers
    await token.setPaused(true);
    await expect(token.connect(user).transfer(admin.address, ethers.parseEther("1"))).to.be.revertedWith(
      "AST: System is paused for security maintenance"
    );
    await token.setPaused(false);

    // Burn works
    await token.connect(user).burn(ethers.parseEther("100"));
    expect(await token.balanceOf(user.address)).to.equal(ethers.parseEther("900"));
  });

  it("executes ASTMultiSig automatically on threshold and supports replaceOwner", async function () {
    const [o1, o2, o3, recipient] = await ethers.getSigners();
    const MultiSig = await ethers.getContractFactory("ASTMultiSig");
    const ms = await MultiSig.deploy([o1.address, o2.address], 2);
    await ms.waitForDeployment();

    await o1.sendTransaction({ to: await ms.getAddress(), value: ethers.parseEther("1") });

    // submitTransaction auto-confirms for o1 (1/2)
    await ms.connect(o1).submitTransaction(recipient.address, ethers.parseEther("0.5"), "0x");
    let tx = await ms.transactions(0);
    expect(tx.executed).to.equal(false);
    expect(tx.signatureCount).to.equal(1n);

    // duplicate confirmation by o1 reverts
    await expect(ms.connect(o1).confirmTransaction(0)).to.be.reverted;

    // o2 confirms (2/2) -> auto-executes
    const beforeBal = await ethers.provider.getBalance(recipient.address);
    await ms.connect(o2).confirmTransaction(0);
    tx = await ms.transactions(0);
    expect(tx.executed).to.equal(true);
    expect(await ethers.provider.getBalance(recipient.address)).to.equal(beforeBal + ethers.parseEther("0.5"));

    // replaceOwner works for superAdmin
    await ms.connect(o1).replaceOwner(o2.address, o3.address);
    expect(await ms.isOwner(o2.address)).to.equal(false);
    expect(await ms.isOwner(o3.address)).to.equal(true);
  });

  it("configures ASTVaultsManager with allocations matching AST_SUPPLY", async function () {
    const [admin] = await ethers.getSigners();
    const Vaults = await ethers.getContractFactory("ASTVaultsManager");
    const vaults = await Vaults.deploy(admin.address);
    await vaults.waitForDeployment();

    const v1 = await vaults.vaults(1);
    const v2 = await vaults.vaults(2);
    const v3 = await vaults.vaults(3);
    const v4 = await vaults.vaults(4);
    expect(v1.totalAllocated + v2.totalAllocated + v3.totalAllocated + v4.totalAllocated).to.equal(EXPECTED_AST_SUPPLY);

    const [gramPriceUsd8, isLive] = await vaults.getGoldGramPriceUsd8();
    expect(gramPriceUsd8).to.equal(12157000000n);
    expect(isLive).to.equal(false);
  });

  it("prevents duplicate employee payroll entries in GoldPriceOracle", async function () {
    const [admin, employee] = await ethers.getSigners();
    const Token = await ethers.getContractFactory("ASTToken");
    const token = await Token.deploy("Awsan Sultan Token", "AST", 0, 0, admin.address);
    await token.waitForDeployment();

    const Oracle = await ethers.getContractFactory("GoldPriceOracle");
    const oracle = await Oracle.deploy(ethers.ZeroAddress, 3600, admin.address);
    await oracle.waitForDeployment();

    await oracle.setAstToken(await token.getAddress());
    expect(await oracle.getLatestGoldPrice()).to.equal(377500000000n);

    const salary = ethers.parseEther("500");
    await oracle.addOrUpdateEmployee(employee.address, salary);
    await oracle.deactivateEmployee(employee.address);
    await oracle.addOrUpdateEmployee(employee.address, salary);

    // Must remain 1 entry (never duplicated)
    expect(await oracle.getCompanyEmployeesCount(admin.address)).to.equal(1n);

    await token.approve(await oracle.getAddress(), salary * 2n);
    await oracle.payAllRegisteredEmployees();
    expect(await token.balanceOf(employee.address)).to.equal(salary);
  });

  it("protects investor commitments inside ASTGoldTreasury", async function () {
    const [admin, investor] = await ethers.getSigners();
    const Token = await ethers.getContractFactory("ASTToken");
    const token = await Token.deploy("Awsan Sultan Token", "AST", 0, 0, admin.address);
    await token.waitForDeployment();

    const Treasury = await ethers.getContractFactory("ASTGoldTreasury");
    const treasury = await Treasury.deploy(ethers.ZeroAddress, admin.address);
    await treasury.waitForDeployment();

    const tAddr = await treasury.getAddress();
    await treasury.setAstToken(await token.getAddress());

    const lockedAmt = ethers.parseEther("1000");
    await token.transfer(tAddr, lockedAmt);
    await treasury.registerInvestorWithOption(investor.address, lockedAmt, 0, 86400, false);

    // Cannot withdraw committed investor funds
    await expect(treasury.withdrawUnallocatedTokens(admin.address, ethers.parseEther("1"))).to.be.revertedWith(
      "Committed to investors"
    );

    await treasury.connect(investor).lockMyVestingForever();
    const info = await treasury.seedInvestors(investor.address);
    expect(info.isImmutableLock).to.equal(true);
  });

  it("mints ASACollection NFT with ownerMint, tokenURI and 10% royalty", async function () {
    const [admin, user] = await ethers.getSigners();
    const Collection = await ethers.getContractFactory("ASACollection");
    const nft = await Collection.deploy("Awsan Sultan Art", "ASA", admin.address);
    await nft.waitForDeployment();

    await nft.ownerMint(user.address, 1);
    expect(await nft.ownerOf(0)).to.equal(user.address);
    expect(await nft.tokenURI(0)).to.equal("ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/0.json");
    expect(await nft.MAX_NFT_SUPPLY()).to.equal(45000n);

    const [receiver, royaltyAmt] = await nft.royaltyInfo(0, 10000);
    expect(receiver).to.equal(admin.address);
    expect(royaltyAmt).to.equal(1000n);
  });
});
