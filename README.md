# 🛡️ Blockchain-Based Warranty Verification DApp

A decentralized application (DApp) built with **Solidity (^0.8.20)**, **Hardhat**, **Ethers.js (v6)**, and **Tailwind CSS** that enables authorized sellers to register tamper-proof product warranties on the Ethereum blockchain, allows customers to verify warranty validity at zero gas cost, and empowers product owners to transfer active warranties in the secondary market.

## 🚀 Core Smart Contract Functions
- `registerWarranty(string _productId, string _productName, address _owner, uint256 _purchaseDate, uint256 _expiryDate)`
- `checkWarranty(string _productId)`
- `transferWarranty(string _productId, address _newOwner)`
- `getWarrantyDetails(string _productId)`

## 🛠️ Quick Start Guide

1. **Install Dependencies:**
   ```bash
   npm install
   ```

2. **Compile Smart Contract & Run Unit Tests:**
   ```bash
   npx hardhat compile
   npx hardhat test
   ```

3. **Start Local Blockchain & Deploy:**
   ```bash
   npx hardhat node
   npx hardhat run scripts/deploy.js --network localhost
   ```

4. **Launch Frontend DApp:**
   Open `frontend/index.html` in any browser with the MetaMask extension installed.
