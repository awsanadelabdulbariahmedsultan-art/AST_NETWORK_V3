// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "./ASTStandardTokens.sol";

contract ASTTokenFactory is Ownable2Step, ReentrancyGuard {
    uint256 public constant AST_CHAIN_ID = 9041993;
    string public networkLabel;
    bool public immutable isASTChain;
    uint256 public tokenFee;
    address public treasury;
    address[] public allTokens;

    event TokenCreated(
        address indexed creator,
        address indexed token,
        string name,
        string symbol,
        string tokenType,
        uint256 initialSupply,
        uint256 feePaid
    );
    event ConfigUpdated(string label, uint256 fee, address treasury);

    constructor(
        address initialOwner,
        string memory label_,
        uint256 fee_,
        address treasury_
    ) Ownable(initialOwner) {
        require(treasury_ != address(0), "Invalid treasury");
        networkLabel = label_;
        isASTChain = (block.chainid == AST_CHAIN_ID);
        tokenFee = fee_;
        treasury = treasury_;
    }

    function updateConfig(
        string calldata label_,
        uint256 fee_,
        address treasury_
    ) external onlyOwner {
        require(treasury_ != address(0), "Invalid treasury");
        networkLabel = label_;
        tokenFee = fee_;
        treasury = treasury_;
        emit ConfigUpdated(label_, fee_, treasury_);
    }

    function allTokensLength() external view returns (uint256) {
        return allTokens.length;
    }

    function createFixedToken(
        string calldata name_,
        string calldata symbol_,
        uint256 initialSupply_,
        uint8 decimals_
    ) external payable nonReentrant returns (address addr) {
        _collectFee();
        addr = address(new ASTLaunchedERC20(name_, symbol_, initialSupply_, decimals_, msg.sender));
        allTokens.push(addr);
        emit TokenCreated(msg.sender, addr, name_, symbol_, "ERC20_FIXED", initialSupply_, tokenFee);
    }

    function createMintableToken(
        string calldata name_,
        string calldata symbol_,
        uint256 initialSupply_,
        uint256 maxCap_,
        uint8 decimals_
    ) external payable nonReentrant returns (address addr) {
        _collectFee();
        addr = address(new ASTLaunchedMintableERC20(name_, symbol_, initialSupply_, maxCap_, decimals_, msg.sender));
        allTokens.push(addr);
        emit TokenCreated(msg.sender, addr, name_, symbol_, "ERC20_MINTABLE", initialSupply_, tokenFee);
    }

    function _collectFee() internal {
        require(msg.value >= tokenFee, "Insufficient fee");
        if (tokenFee > 0) {
            (bool ok, ) = payable(treasury).call{value: tokenFee}("");
            require(ok, "Fee failed");
        }
        uint256 excess = msg.value - tokenFee;
        if (excess > 0) {
            (bool r, ) = payable(msg.sender).call{value: excess}("");
            require(r, "Refund failed");
        }
    }
}
