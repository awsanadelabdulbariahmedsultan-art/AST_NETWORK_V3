// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable2Step.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title AST Network Bridge Fee Router (Hyperlane-ready)
/// @author Eng. Awsan Adel Abdulbari Ahmed Sultan
/// @custom:security-contact info@astnetwork.online
contract ASTBridgeFeeRouter is Ownable2Step, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;

    uint16 public constant MAX_FEE_BPS = 50; // 0.50% hard cap
    uint16 public feeBps = 5;                // 0.05% ultra-low default
    uint16 public founderShareBps = 3000;    // 30% of fee to founderWallet

    address public treasury;      // ASTMultiSig
    address public founderWallet; // Founder personal fee wallet
    address public bridgeTarget;  // Hyperlane Warp Route / bridge adapter

    event BridgeRequested(address indexed sender, address indexed token, uint32 indexed destChainId, address recipient, uint256 netAmount, uint256 feeAmount);
    event ConfigUpdated(uint16 feeBps, uint16 founderShareBps, address treasury, address founderWallet);
    event BridgeTargetUpdated(address bridgeTarget);

    constructor(address _treasury, address _founderWallet, address _owner) Ownable(_owner) {
        require(_treasury != address(0) && _founderWallet != address(0), "Zero addr");
        treasury = _treasury;
        founderWallet = _founderWallet;
    }

    function setConfig(uint16 _feeBps, uint16 _founderShareBps, address _treasury, address _founderWallet) external onlyOwner {
        require(_feeBps <= MAX_FEE_BPS && _founderShareBps <= 10000, "Bad bps");
        require(_treasury != address(0) && _founderWallet != address(0), "Zero addr");
        feeBps = _feeBps; founderShareBps = _founderShareBps;
        treasury = _treasury; founderWallet = _founderWallet;
        emit ConfigUpdated(_feeBps, _founderShareBps, _treasury, _founderWallet);
    }

    function setBridgeTarget(address _target) external onlyOwner {
        bridgeTarget = _target;
        emit BridgeTargetUpdated(_target);
    }

    function pause() external onlyOwner { _pause(); }
    function unpause() external onlyOwner { _unpause(); }

    function bridgeNative(uint32 destChainId, address recipient) external payable nonReentrant whenNotPaused {
        require(bridgeTarget != address(0), "Bridge not live");
        require(recipient != address(0) && msg.value > 0, "Bad input");
        uint256 fee = (msg.value * feeBps) / 10000;
        uint256 founderFee = (fee * founderShareBps) / 10000;
        uint256 treasuryFee = fee - founderFee;
        uint256 net = msg.value - fee;
        if (founderFee > 0) { (bool ok1,) = founderWallet.call{value: founderFee}(""); require(ok1, "Founder fee fail"); }
        if (treasuryFee > 0) { (bool ok2,) = treasury.call{value: treasuryFee}(""); require(ok2, "Treasury fee fail"); }
        (bool ok3,) = bridgeTarget.call{value: net}(""); require(ok3, "Bridge send fail");
        emit BridgeRequested(msg.sender, address(0), destChainId, recipient, net, fee);
    }

    function bridgeERC20(address token, uint256 amount, uint32 destChainId, address recipient) external nonReentrant whenNotPaused {
        require(bridgeTarget != address(0), "Bridge not live");
        require(token != address(0) && recipient != address(0) && amount > 0, "Bad input");
        uint256 fee = (amount * feeBps) / 10000;
        uint256 founderFee = (fee * founderShareBps) / 10000;
        uint256 treasuryFee = fee - founderFee;
        uint256 net = amount - fee;
        IERC20(token).safeTransferFrom(msg.sender, address(this), amount);
        if (founderFee > 0) IERC20(token).safeTransfer(founderWallet, founderFee);
        if (treasuryFee > 0) IERC20(token).safeTransfer(treasury, treasuryFee);
        IERC20(token).safeTransfer(bridgeTarget, net);
        emit BridgeRequested(msg.sender, token, destChainId, recipient, net, fee);
    }
}
