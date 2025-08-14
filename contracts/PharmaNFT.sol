// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract PharmaNFT is ERC721URIStorage, Ownable {

    uint256 public tokenCounter;

    enum Role { None, Manufacturer, Distributor, Retailer, Pharmacy }

    struct Batch {
        uint256 tokenId;
        address currentOwner;
        Role currentRole;
        string batchID;
        string metadataURI;
        string qrCodeURI;
    }

    mapping(uint256 => Batch) public batches;
    mapping(address => Role) public roles;

    event BatchMinted(uint256 indexed tokenId, address indexed owner, string batchID);
    event OwnershipTransferred(uint256 indexed tokenId, address indexed from, address indexed to, Role newRole);
    event BatchVerified(uint256 indexed tokenId, address indexed verifier, bool valid);

    constructor() ERC721("PharmaBatchNFT", "PHB") Ownable(msg.sender) {
        tokenCounter = 1;
    }

    modifier onlyRole(Role role) {
        require(roles[msg.sender] == role, "Unauthorized Role");
        _;
    }

    function setRole(address user, Role role) external onlyOwner {
        roles[user] = role;
    }

    function mintBatch(string memory tokenURI, string memory batchID) public onlyRole(Role.Manufacturer) {
        uint256 tokenId = tokenCounter++;
        _mint(msg.sender, tokenId);
        _setTokenURI(tokenId, tokenURI);
        // For prototype, use tokenURI as metadataURI and QR code URI
        batches[tokenId] = Batch({
            tokenId: tokenId,
            currentOwner: msg.sender,
            currentRole: Role.Manufacturer,
            batchID: batchID,
            metadataURI: tokenURI,
            qrCodeURI: tokenURI
        });

        emit BatchMinted(tokenId, msg.sender, batchID);
    }

    function transferBatch(uint256 tokenId, address newOwner) public {
        require(_ownerOf(tokenId) != address(0), "Token doesn't exist");
        require(ownerOf(tokenId) == msg.sender, "Not the owner");

        Role current = batches[tokenId].currentRole;
        Role next = roles[newOwner];

        require(
            (current == Role.Manufacturer && next == Role.Distributor) ||
            (current == Role.Distributor && next == Role.Retailer) ||
            (current == Role.Retailer && next == Role.Pharmacy),
            "Invalid transfer"
        );

        _transfer(msg.sender, newOwner, tokenId);
        batches[tokenId].currentOwner = newOwner;
        batches[tokenId].currentRole = next;

        emit OwnershipTransferred(tokenId, msg.sender, newOwner, next);
    }

    // Verification function for Distributor, Retailer, Pharmacy
    function verifyBatch(uint256 tokenId) public returns (bool) {
        require(_ownerOf(tokenId) != address(0), "Token doesn't exist");
        Role userRole = roles[msg.sender];
        require(
            userRole == Role.Distributor || userRole == Role.Retailer || userRole == Role.Pharmacy,
            "Unauthorized verifier"
        );
        Batch memory batch = batches[tokenId];
        bool valid = ownerOf(tokenId) == batch.currentOwner;
        emit BatchVerified(tokenId, msg.sender, valid);
        return valid;
    }

    function getBatchDetails(uint256 tokenId) public view returns (Batch memory) {
        return batches[tokenId];
    }

}
