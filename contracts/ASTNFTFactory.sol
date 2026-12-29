// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "./ASTNFTStandards.sol";
import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract ASTNFTFactory is Ownable2Step, ReentrancyGuard {
    uint256 public constant AST_CHAIN_ID = 9041993;
    uint16 public constant MAX_FEE_BPS = 500;

    string public networkLabel;
    bool public immutable isASTChain;
    uint256 public nftFee;
    uint16 public feeBps;
    address public treasury;
    address[] public allCollections;

    event ConfigUpdated(string networkLabel, uint256 nftFee, uint16 feeBps, address treasury);
    event CollectionCreated(address indexed creator, address indexed collection, string kind, string name, string symbol, uint256 maxSupply, uint256 mintPrice, uint256 feePaid);

    constructor(address initialOwner, string memory label_, uint256 fee_, uint16 bps_, address treasury_) Ownable(initialOwner) {
        require(treasury_ != address(0) && bps_ <= MAX_FEE_BPS, "Invalid config");
        networkLabel = label_;
        isASTChain = (block.chainid == AST_CHAIN_ID);
        nftFee = fee_;
        feeBps = bps_;
        treasury = treasury_;
    }

    function updateConfig(string calldata label_, uint256 fee_, uint16 bps_, address tr_) external onlyOwner {
        require(tr_ != address(0) && bps_ <= MAX_FEE_BPS, "Invalid config");
        networkLabel = label_; nftFee = fee_; feeBps = bps_; treasury = tr_;
        emit ConfigUpdated(label_, fee_, bps_, tr_);
    }

    function createERC721(string calldata name_, string calldata symbol_, uint256 maxSupply_, uint256 mintPrice_, string calldata baseURI_)
        external payable nonReentrant returns (address addr)
    {
        require(msg.value >= nftFee, "Insufficient fee");
        addr = address(new ASTLaunchedERC721(name_, symbol_, maxSupply_, mintPrice_, baseURI_, msg.sender, treasury, feeBps));
        allCollections.push(addr);
        _collect(nftFee);
        emit CollectionCreated(msg.sender, addr, "ERC721", name_, symbol_, maxSupply_, mintPrice_, nftFee);
    }

    function createERC721Royalty(string calldata name_, string calldata symbol_, uint256 maxSupply_, uint256 mintPrice_, string calldata baseURI_, address receiver_, uint96 royaltyBps_)
        external payable nonReentrant returns (address addr)
    {
        require(msg.value >= nftFee, "Insufficient fee");
        addr = address(new ASTLaunchedERC721Royalty(name_, symbol_, maxSupply_, mintPrice_, baseURI_, msg.sender, receiver_, royaltyBps_, treasury, feeBps));
        allCollections.push(addr);
        _collect(nftFee);
        emit CollectionCreated(msg.sender, addr, "ERC721_ROYALTY", name_, symbol_, maxSupply_, mintPrice_, nftFee);
    }

    function _collect(uint256 fee) internal {
        if (fee > 0) { (bool ok, ) = payable(treasury).call{value: fee}(""); require(ok, "Fee failed"); }
        uint256 excess = msg.value - fee;
        if (excess > 0) { (bool r, ) = payable(msg.sender).call{value: excess}(""); require(r, "Refund failed"); }
    }
}
