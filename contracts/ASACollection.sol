// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/**
 * @title Awsan Sultan Art (ASA) - Official Sovereign NFT Collection
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN
 * @dev Official Repository: https://github.com
 */

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract ASACollection is ERC721Enumerable, ERC2981, Ownable {
    using Strings for uint256;

    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant CONTACT = "YEMEN | +967777852433 | +967776633003 | awsan.sultan@gmail.com";
    string public constant IP_REGISTRATION = "Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com";
    uint256 public constant MAX_NFT_SUPPLY = 45000;

    uint256 public mintPrice = 0;
    bool public publicMintActive = false;
    bool public paused = false;

    string private _baseTokenURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private _contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    event NFTMinted(address indexed to, uint256 fromTokenId, uint256 quantity);
    event PauseStateChanged(bool isPaused);

    constructor(string memory _name, string memory _symbol, address _admin) 
        ERC721(bytes(_name).length > 0 ? _name : "Awsan Sultan Art", bytes(_symbol).length > 0 ? _symbol : "ASA") 
        Ownable(_admin != address(0) ? _admin : msg.sender) 
    {
        _setDefaultRoyalty(_admin != address(0) ? _admin : msg.sender, 1000);
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(!paused, "ASA: Contract is paused");
        require(to != address(0) && quantity > 0, "ASA: Invalid parameters");
        require(totalSupply() + quantity <= MAX_NFT_SUPPLY, "ASA: Exceeds max supply of 45,000");

        uint256 startId = totalSupply();
        for (uint256 i = 0; i < quantity; i++) {
            _safeMint(to, startId + i);
        }
        emit NFTMinted(to, startId, quantity);
    }

    function publicMint(uint256 quantity) external payable {
        require(!paused, "ASA: Contract is paused");
        require(publicMintActive, "ASA: Public mint is not active");
        require(quantity > 0 && quantity <= 20, "ASA: Max 20 per tx");
        require(totalSupply() + quantity <= MAX_NFT_SUPPLY, "ASA: Exceeds max supply");
        require(msg.value >= mintPrice * quantity, "ASA: Insufficient payment");

        uint256 startId = totalSupply();
        for (uint256 i = 0; i < quantity; i++) {
            _safeMint(msg.sender, startId + i);
        }
        emit NFTMinted(msg.sender, startId, quantity);
    }

    function setPublicMintState(bool _active, uint256 _newPriceWei) external onlyOwner {
        publicMintActive = _active;
        mintPrice = _newPriceWei;
    }

    function setPaused(bool _state) external onlyOwner {
        paused = _state;
        emit PauseStateChanged(_state);
    }

    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
    }

    function setContractURI(string calldata newContractURI) external onlyOwner {
        _contractMetadataURI = newContractURI;
    }

    function updateRoyalty(address receiver, uint96 feeNumerator) external onlyOwner {
        require(receiver != address(0) && feeNumerator <= 1000, "ASA: Max royalty 10%");
        _setDefaultRoyalty(receiver, feeNumerator);
    }

    function withdrawFunds() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "ASA: No balance");
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "ASA: Withdraw failed");
    }

    function _baseURI() internal view override returns (string memory) {
        return _baseTokenURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        return string(abi.encodePacked(_baseTokenURI, tokenId.toString(), ".json"));
    }

    function contractURI() public view returns (string memory) {
        return _contractMetadataURI;
    }

    function _update(address to, uint256 tokenId, address auth) 
        internal override(ERC721Enumerable) returns (address) 
    {
        require(!paused, "ASA: System is paused");
        return super._update(to, tokenId, auth);
    }

    function supportsInterface(bytes4 interfaceId) 
        public view override(ERC721Enumerable, ERC2981) returns (bool) 
    {
        return super.supportsInterface(interfaceId);
    }
}
