const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying WarrantyVerification contract with account:", deployer.address);

  const WarrantyVerification = await hre.ethers.getContractFactory("WarrantyVerification");
  const contract = await WarrantyVerification.deploy();
  await contract.waitForDeployment();

  const contractAddress = await contract.getAddress();
  console.log("WarrantyVerification successfully deployed to:", contractAddress);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
