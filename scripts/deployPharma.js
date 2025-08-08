const hre = require("hardhat");

async function main() {
  const PharmaNFT = await hre.ethers.getContractFactory("PharmaNFT");
  const pharma = await PharmaNFT.deploy();
  await pharma.deployed();

  console.log("PharmaNFT deployed to:", pharma.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
