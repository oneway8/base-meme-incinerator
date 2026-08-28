const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Base Meme Incinerator", function () {
  let badgeNFT, incinerator, mockToken1, mockToken2, mockToken3;
  let owner, user1;

  beforeEach(async function () {
    [owner, user1] = await ethers.getSigners();

    // 1. Deploy Badge NFT
    const IncineratorBadgeNFT = await ethers.getContractFactory("IncineratorBadgeNFT");
    badgeNFT = await IncineratorBadgeNFT.deploy();
    await badgeNFT.waitForDeployment();

    // 2. Deploy Incinerator
    const MemeIncinerator = await ethers.getContractFactory("MemeIncinerator");
    incinerator = await MemeIncinerator.deploy(await badgeNFT.getAddress());
    await incinerator.waitForDeployment();

    // 3. Link Incinerator to NFT contract
    await badgeNFT.setIncineratorContract(await incinerator.getAddress());

    // 4. Deploy Mock Meme Tokens
    const MockERC20 = await ethers.getContractFactory("MockERC20");
    mockToken1 = await MockERC20.deploy("DogeTrash", "DTRASH");
    mockToken2 = await MockERC20.deploy("PepeScam", "PSCAM");
    mockToken3 = await MockERC20.deploy("RugCoin", "RUG");

    // Transfer mock tokens to user1
    const amount = ethers.parseEther("1000");
    await mockToken1.transfer(user1.address, amount);
    await mockToken2.transfer(user1.address, amount);
    await mockToken3.transfer(user1.address, amount);
  });

  it("Should burn a single meme token and transfer to DEAD_ADDRESS", async function () {
    const deadAddress = "0x000000000000000000000000000000000000dEaD";
    const burnAmount = ethers.parseEther("100");

    // Approve incinerator
    await mockToken1.connect(user1).approve(await incinerator.getAddress(), burnAmount);

    // Burn
    await expect(incinerator.connect(user1).burnToken(await mockToken1.getAddress(), burnAmount))
      .to.emit(incinerator, "TokenBurned");

    // Check balances
    const deadBalance = await mockToken1.balanceOf(deadAddress);
    expect(deadBalance).to.equal(burnAmount);

    // Check unique count
    expect(await incinerator.uniqueTokensBurned(user1.address)).to.equal(1);
  });

  it("Should batch burn multiple tokens in 1 transaction", async function () {
    const burnAmount = ethers.parseEther("50");
    const incineratorAddr = await incinerator.getAddress();

    await mockToken1.connect(user1).approve(incineratorAddr, burnAmount);
    await mockToken2.connect(user1).approve(incineratorAddr, burnAmount);
    await mockToken3.connect(user1).approve(incineratorAddr, burnAmount);

    const tokens = [
      await mockToken1.getAddress(),
      await mockToken2.getAddress(),
      await mockToken3.getAddress(),
    ];
    const amounts = [burnAmount, burnAmount, burnAmount];

    await incinerator.connect(user1).batchBurn(tokens, amounts);

    expect(await incinerator.uniqueTokensBurned(user1.address)).to.equal(3);
    expect(await incinerator.totalBurnTransactions(user1.address)).to.equal(3);
  });

  it("Should correctly track tier thresholds", async function () {
    expect(await incinerator.calculateTier(0)).to.equal(0); // NONE
    expect(await incinerator.calculateTier(99)).to.equal(0); // NONE
    expect(await incinerator.calculateTier(100)).to.equal(1); // BRONZE
    expect(await incinerator.calculateTier(300)).to.equal(2); // SILVER
    expect(await incinerator.calculateTier(1000)).to.equal(3); // GOLD
    expect(await incinerator.calculateTier(10000)).to.equal(4); // DIAMOND
  });
});
