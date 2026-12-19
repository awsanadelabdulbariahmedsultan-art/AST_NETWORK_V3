const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("AST Network V3 Core Contracts", function () {
  it("deploys ASTToken with capped supply and enforces cap", async function () {
    const [admin, user] = await ethers.getSigners();
    const maxSupply = ethers.parseEther("1000");
    const initial = ethers.parseEther("250");
    const Token = await ethers.getContractFactory("ASTToken");
    const token = await Token.deploy("AST Token", "AST", maxSupply, initial, admin.address);
    await token.waitForDeployment();

    expect(await token.totalSupply()).to.equal(initial);
    expect(await token.balanceOf(admin.address)).to.equal(initial);

    await expect(token.mint(user.address, ethers.parseEther("800"))).to.be.reverted;
    await token.mint(user.address, ethers.parseEther("750"));
    expect(await token.totalSupply()).to.equal(maxSupply);
  });

  it("executes ASTMultiSig only after reaching threshold", async function () {
    const [o1, o2, recipient] = await ethers.getSigners();
    const MultiSig = await ethers.getContractFactory("ASTMultiSig");
    const ms = await MultiSig.deploy([o1.address, o2.address], 2);
    await ms.waitForDeployment();

    await o1.sendTransaction({ to: await ms.getAddress(), value: ethers.parseEther("1") });
    await ms.connect(o1).submitTransaction(recipient.address, ethers.parseEther("0.5"), "0x");
    await ms.connect(o1).confirmTransaction(0);

    await expect(ms.connect(o1).executeTransaction(0)).to.be.reverted;
    await ms.connect(o2).confirmTransaction(0);
    await ms.connect(o2).executeTransaction(0);

    const tx = await ms.transactions(0);
    expect(tx.executed).to.equal(true);
  });

  it("mints ASACollection NFT with tokenURI", async function () {
    const [admin, user] = await ethers.getSigners();
    const Collection = await ethers.getContractFactory("ASACollection");
    const nft = await Collection.deploy("AST Assets", "ASA", admin.address);
    await nft.waitForDeployment();

    await nft.safeMint(user.address, "ipfs://example-metadata-uri");
    expect(await nft.ownerOf(0)).to.equal(user.address);
    expect(await nft.tokenURI(0)).to.equal("ipfs://example-metadata-uri");
  });
});
