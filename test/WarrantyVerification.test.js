const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("WarrantyVerification Smart Contract", function () {
  let contract, seller, customer1, customer2;

  beforeEach(async function () {
    [seller, customer1, customer2] = await ethers.getSigners();
    const Factory = await ethers.getContractFactory("WarrantyVerification");
    contract = await Factory.deploy();
    await contract.waitForDeployment();
  });

  it("Should register a valid warranty and verify its active status", async function () {
    const now = Math.floor(Date.now() / 1000);
    const expiry = now + 31536000; // +1 year

    await contract.registerWarranty(
      "PROD-LAPTOP-2026-001",
      "ASUS ROG Zephyrus G16",
      customer1.address,
      now,
      expiry
    );

    const [isValid, status] = await contract.checkWarranty("PROD-LAPTOP-2026-001");
    expect(isValid).to.equal(true);
    expect(status).to.include("ACTIVE");
  });

  it("Should allow the current owner to transfer warranty to a new buyer", async function () {
    const now = Math.floor(Date.now() / 1000);
    const expiry = now + 31536000;

    await contract.registerWarranty(
      "PROD-LAPTOP-2026-001",
      "ASUS ROG Zephyrus G16",
      customer1.address,
      now,
      expiry
    );

    await contract.connect(customer1).transferWarranty("PROD-LAPTOP-2026-001", customer2.address);
    const details = await contract.getWarrantyDetails("PROD-LAPTOP-2026-001");
    expect(details.currentOwner).to.equal(customer2.address);
    expect(details.transferCount).to.equal(1n);
  });
});
