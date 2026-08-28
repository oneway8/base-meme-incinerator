const hre = require("hardhat");

async function main() {
  console.log("==========================================================");
  console.log("🔥 Base Meme Incinerator Deployment");
  console.log(`🌐 Network: ${hre.network.name} (Chain ID: ${hre.network.config.chainId || 8453})`);

  const [deployer] = await hre.ethers.getSigners();
  console.log(`👤 Deployer Address: ${deployer.address}`);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log(`💰 Deployer Balance: ${hre.ethers.formatEther(balance)} ETH`);
  console.log("==========================================================\n");

  // 1. Deploy IncineratorBadgeNFT
  console.log("1️⃣ Deploying IncineratorBadgeNFT...");
  const IncineratorBadgeNFT = await hre.ethers.getContractFactory("IncineratorBadgeNFT");
  const badgeNFT = await IncineratorBadgeNFT.deploy();
  await badgeNFT.waitForDeployment();
  const badgeAddress = await badgeNFT.getAddress();
  console.log(`   ✅ IncineratorBadgeNFT deployed: ${badgeAddress}`);

  // 2. Deploy MemeIncinerator
  console.log("2️⃣ Deploying MemeIncinerator...");
  const MemeIncinerator = await hre.ethers.getContractFactory("MemeIncinerator");
  const incinerator = await MemeIncinerator.deploy(badgeAddress);
  await incinerator.waitForDeployment();
  const incineratorAddress = await incinerator.getAddress();
  console.log(`   ✅ MemeIncinerator deployed: ${incineratorAddress}`);

  // 3. Set Incinerator in Badge NFT
  console.log("3️⃣ Linking Incinerator permissions on Badge NFT...");
  const tx = await badgeNFT.setIncineratorContract(incineratorAddress);
  await tx.wait();
  console.log("   ✅ Permissions linked successfully!");

  console.log("\n==========================================================");
  console.log("🎉 Deployment Complete!");
  console.log(`📍 Badge NFT Address:    ${badgeAddress}`);
  console.log(`📍 Incinerator Address:   ${incineratorAddress}`);
  console.log(`🔗 Basescan NFT:         https://basescan.org/address/${badgeAddress}`);
  console.log(`🔗 Basescan Incinerator: https://basescan.org/address/${incineratorAddress}`);
  console.log("==========================================================");
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exitCode = 1;
});
