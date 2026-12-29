// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

/// @title Standard NFT Collection (ERC-721) with Max Supply, Mint Price, IPFS baseURI & Platform Fee
contract ASTLaunchedERC721 is ERC721URIStorage, Ownable2Step, ReentrancyGuard {
    using Strings for uint256;

    uint256 public immutable maxSupply;
    uint256 public mintPrice;
    uint256 public totalMinted;
    string private _baseTokenURI;
    bool public publicMintActive;

    address public immutable platformTreasury;
    uint16 public immutable platformFeeBps; // e.g., 200 = 2.00%

    event NFTMinted(address indexed to, uint256 indexed tokenId, string uri);
    event MintSettingsUpdated(uint256 mintPrice, bool publicMintActive, string baseURI);

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        uint256 mintPrice_,
        string memory baseURI_,
        address owner_,
        address platformTreasury_,
        uint16 platformFeeBps_
    ) ERC721(name_, symbol_) Ownable(owner_) {
        require(owner_ != address(0) && maxSupply_ > 0, "Invalid params");
        require(platformFeeBps_ <= 500, "Platform fee too high");
        maxSupply = maxSupply_;
        mintPrice = mintPrice_;
        _baseTokenURI = baseURI_;
        platformTreasury = platformTreasury_;
        platformFeeBps = platformFeeBps_;
    }

    function setMintSettings(uint256 price_, bool active_, string calldata baseURI_) external onlyOwner {
        mintPrice = price_;
        publicMintActive = active_;
        _baseTokenURI = baseURI_;
        emit MintSettingsUpdated(price_, active_, baseURI_);
    }

    function ownerMint(address to, string calldata customUri) external onlyOwner returns (uint256 tokenId) {
        require(totalMinted < maxSupply, "Max supply reached");
        tokenId = ++totalMinted;
        _safeMint(to, tokenId);
        if (bytes(customUri).length > 0) _setTokenURI(tokenId, customUri);
        emit NFTMinted(to, tokenId, tokenURI(tokenId));
    }

    function publicMint(uint256 quantity) external payable nonReentrant {
        require(publicMintActive, "Public mint paused");
        require(quantity > 0 && totalMinted + quantity <= maxSupply, "Invalid quantity");
        uint256 cost = mintPrice * quantity;
        require(msg.value >= cost, "Insufficient payment");

        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = ++totalMinted;
            _safeMint(msg.sender, tokenId);
            emit NFTMinted(msg.sender, tokenId, tokenURI(tokenId));
        }

        if (cost > 0) {
            uint256 pFee = (platformTreasury != address(0) && platformFeeBps > 0)
                ? (cost * platformFeeBps) / 10000
                : 0;
            if (pFee > 0) {
                (bool ok1, ) = payable(platformTreasury).call{value: pFee}("");
                require(ok1, "Platform fee failed");
            }
            (bool ok2, ) = payable(owner()).call{value: cost - pFee}("");
            require(ok2, "Owner payout failed");
        }
        uint256 excess = msg.value - cost;
        if (excess > 0) {
            (bool ok3, ) = payable(msg.sender).call{value: excess}("");
            require(ok3, "Refund failed");
        }
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        string memory stored = super.tokenURI(tokenId);
        if (bytes(stored).length > 0 && bytes(_baseTokenURI).length == 0) return stored;
        if (bytes(_baseTokenURI).length > 0) {
            return string(abi.encodePacked(_baseTokenURI, tokenId.toString(), ".json"));
        }
        return stored;
    }
}

/// @title Royalty NFT Collection (ERC-721 + EIP-2981) with Max Supply & Mint Price
contract ASTLaunchedERC721Royalty is ASTLaunchedERC721, ERC2981 {
    uint96 public constant MAX_ROYALTY_BPS = 1000; // 10.00%

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        uint256 mintPrice_,
        string memory baseURI_,
        address owner_,
        address royaltyReceiver_,
        uint96 royaltyBps_,
        address platformTreasury_,
        uint16 platformFeeBps_
    ) ASTLaunchedERC721(name_, symbol_, maxSupply_, mintPrice_, baseURI_, owner_, platformTreasury_, platformFeeBps_) {
        require(royaltyReceiver_ != address(0) && royaltyBps_ <= MAX_ROYALTY_BPS, "Invalid royalty");
        _setDefaultRoyalty(royaltyReceiver_, royaltyBps_);
    }

    function setDefaultRoyalty(address receiver, uint96 bps) external onlyOwner {
        require(bps <= MAX_ROYALTY_BPS, "Royalty too high");
        _setDefaultRoyalty(receiver, bps);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721URIStorage, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}

/// @title Multi-Token Collection (ERC-1155: Editions, Gaming, Tickets, RWA)
contract ASTLaunchedERC1155 is ERC1155URIStorage, Ownable2Step {
    string public name;
    string public symbol;

    constructor(string memory name_, string memory symbol_, string memory baseUri_, address owner_)
        ERC1155(baseUri_)
        Ownable(owner_)
    {
        require(owner_ != address(0), "Invalid owner");
        name = name_;
        symbol = symbol_;
    }

    function mint(address to, uint256 id, uint256 amount, string calldata tokenUri) external onlyOwner {
        _mint(to, id, amount, "");
        if (bytes(tokenUri).length > 0) _setURI(id, tokenUri);
    }

    function mintBatch(address to, uint256[] calldata ids, uint256[] calldata amounts) external onlyOwner {
        _mintBatch(to, ids, amounts, "");
    }
}
