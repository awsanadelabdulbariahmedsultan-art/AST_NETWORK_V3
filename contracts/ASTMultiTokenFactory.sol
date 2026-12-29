// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "./ASTNFTStandards.sol";
import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract ASTMultiTokenFactory is Ownable2Step, ReentrancyGuard {
    uint256 public constant AST_CHAIN_ID = 9041993;

    string public networkLabel;
    bool public immutable isASTChain;
    uint256 public multiTokenFee;
    address public treasury;
    address[] public allCollections;

    event ConfigUpdated(string networkLabel, uint256 multiTokenFee, address treasury);
    event MultiTokenCreated(address indexed creator, address indexed collection, string name, string symbol, uint256 feePaid);

    constructor(address initialOwner, string memory label_, uint256 fee_, address treasury_) Ownable(initialOwner) {
        require(treasury_ != address(0), "Invalid treasury");
        networkLabel = label_;
        isASTChain = (block.chainid == AST_CHAIN_ID);
        multiTokenFee = fee_;
        treasury = treasury_;
    }

    function updateConfig(string calldata label_, uint256 fee_, address tr_) external onlyOwner {
        require(tr_ != address(0), "Invalid treasury");
        networkLabel = label_; multiTokenFee = fee_; treasury = tr_;
        emit ConfigUpdated(label_, fee_, tr_);
    }

    function createERC1155(string calldata name_, string calldata symbol_, string calldata baseUri_)
        external payable nonReentrant returns (address addr)
    {
        require(msg.value >= multiTokenFee, "Insufficient fee");
        addr = address(new ASTLaunchedERC1155(name_, symbol_, baseUri_, msg.sender));
        allCollections.push(addr);
        if (multiTokenFee > 0) { (bool ok, ) = payable(treasury).call{value: multiTokenFee}(""); require(ok, "Fee failed"); }
        uint256 excess = msg.value - multiTokenFee;
        if (excess > 0) { (bool r, ) = payable(msg.sender).call{value: excess}(""); require(r, "Refund failed"); }
        emit MultiTokenCreated(msg.sender, addr, name_, symbol_, multiTokenFee);
    }
}
