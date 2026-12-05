// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title WarrantyVerification
 * @dev Decentralized Product Warranty Registration, Verification, and Transfer System
 * @notice Developed for Blockchain Technology (BAI505A) Case Study Report - BMSIT&M
 */
contract WarrantyVerification {

    struct Warranty {
        string productId;
        string productName;
        address currentOwner;
        address registeredBy;
        uint256 purchaseDate;
        uint256 expiryDate;
        bool isRegistered;
        uint256 transferCount;
    }

    address public admin;
    mapping(string => Warranty) private warranties;
    mapping(address => bool) public authorizedSellers;
    uint256 public totalWarrantiesRegistered;

    event SellerAuthorized(address indexed seller, bool status, uint256 timestamp);
    event WarrantyRegistered(
        string indexed productIdHash,
        string productId,
        string productName,
        address indexed initialOwner,
        address indexed seller,
        uint256 purchaseDate,
        uint256 expiryDate
    );
    event WarrantyTransferred(
        string indexed productIdHash,
        string productId,
        address indexed previousOwner,
        address indexed newOwner,
        uint256 transferTimestamp,
        uint256 totalTransfers
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Access Denied: Only contract admin allowed");
        _;
    }

    modifier onlySeller() {
        require(authorizedSellers[msg.sender], "Access Denied: Caller is not an authorized seller");
        _;
    }

    modifier warrantyExists(string memory _productId) {
        require(warranties[_productId].isRegistered, "Error: Product ID is not registered");
        _;
    }

    constructor() {
        admin = msg.sender;
        authorizedSellers[msg.sender] = true;
        emit SellerAuthorized(msg.sender, true, block.timestamp);
    }

    function authorizeSeller(address _seller, bool _status) external onlyAdmin {
        require(_seller != address(0), "Invalid seller address");
        authorizedSellers[_seller] = _status;
        emit SellerAuthorized(_seller, _status, block.timestamp);
    }

    function registerWarranty(
        string memory _productId,
        string memory _productName,
        address _owner,
        uint256 _purchaseDate,
        uint256 _expiryDate
    ) external onlySeller {
        require(bytes(_productId).length > 0, "Product ID cannot be empty");
        require(bytes(_productName).length > 0, "Product Name cannot be empty");
        require(!warranties[_productId].isRegistered, "Warranty already registered for this Product ID");
        require(_owner != address(0), "Invalid customer wallet address");
        require(_expiryDate > _purchaseDate, "Expiry date must be later than purchase date");
        require(_expiryDate > block.timestamp, "Expiry date must be in the future");

        warranties[_productId] = Warranty({
            productId: _productId,
            productName: _productName,
            currentOwner: _owner,
            registeredBy: msg.sender,
            purchaseDate: _purchaseDate,
            expiryDate: _expiryDate,
            isRegistered: true,
            transferCount: 0
        });

        totalWarrantiesRegistered++;

        emit WarrantyRegistered(
            _productId,
            _productId,
            _productName,
            _owner,
            msg.sender,
            _purchaseDate,
            _expiryDate
        );
    }

    function checkWarranty(string memory _productId)
        public
        view
        returns (
            bool isValid,
            string memory statusMessage,
            uint256 remainingSeconds
        )
    {
        if (!warranties[_productId].isRegistered) {
            return (false, "UNREGISTERED: No warranty record found for this Product ID.", 0);
        }

        Warranty memory w = warranties[_productId];

        if (block.timestamp < w.purchaseDate) {
            return (false, "PENDING: Warranty coverage period has not started yet.", w.expiryDate - w.purchaseDate);
        } else if (block.timestamp <= w.expiryDate) {
            uint256 remaining = w.expiryDate - block.timestamp;
            return (true, "ACTIVE: Product warranty is authentic and currently valid.", remaining);
        } else {
            return (false, "EXPIRED: Product warranty coverage period has ended.", 0);
        }
    }

    function transferWarranty(string memory _productId, address _newOwner)
        external
        warrantyExists(_productId)
    {
        Warranty storage w = warranties[_productId];

        require(msg.sender == w.currentOwner, "Access Denied: Only the current product owner can transfer warranty");
        require(_newOwner != address(0), "Invalid new owner address (zero address)");
        require(_newOwner != w.currentOwner, "New owner cannot be the same as the current owner");
        require(block.timestamp <= w.expiryDate, "Transfer Failed: Cannot transfer an expired warranty");

        address previousOwner = w.currentOwner;
        w.currentOwner = _newOwner;
        w.transferCount++;

        emit WarrantyTransferred(
            _productId,
            _productId,
            previousOwner,
            _newOwner,
            block.timestamp,
            w.transferCount
        );
    }

    function getWarrantyDetails(string memory _productId)
        external
        view
        warrantyExists(_productId)
        returns (
            string memory productId,
            string memory productName,
            address currentOwner,
            address registeredBy,
            uint256 purchaseDate,
            uint256 expiryDate,
            bool isCurrentlyValid,
            uint256 transferCount
        )
    {
        Warranty memory w = warranties[_productId];
        bool valid = (block.timestamp >= w.purchaseDate && block.timestamp <= w.expiryDate);

        return (
            w.productId,
            w.productName,
            w.currentOwner,
            w.registeredBy,
            w.purchaseDate,
            w.expiryDate,
            valid,
            w.transferCount
        );
    }
}
