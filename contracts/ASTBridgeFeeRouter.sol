// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

interface IHypERC20Collateral {
    function quoteGasPayment(uint32 destinationDomain) external view returns (uint256);

    function transferRemote(
        uint32 destination,
        bytes32 recipient,
        uint256 amountOrId
    ) external payable returns (bytes32 messageId);
}

/// @title ASTBridgeFeeRouter
/// @notice Collects a capped bridge service fee (default 0.20%) routed to ASTMultiSig
///         before forwarding the net AST amount to Hyperlane's HypERC20Collateral.
/// @dev ASTToken itself remains 0% transfer tax. Requires OpenZeppelin Contracts v5.x.
contract ASTBridgeFeeRouter is Ownable2Step, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;

    uint256 public constant BPS_DENOMINATOR = 10_000;
    uint256 public constant MAX_FEE_BPS = 100; // Hard cap: 1.00%

    IERC20 public immutable astToken;
    IHypERC20Collateral public immutable collateral;

    address public treasury; // ASTMultiSig
    uint256 public feeBps;   // Default: 20 (0.20%)

    error ZeroAddress();
    error ZeroAmount();
    error InvalidFeeBps(uint256 feeBps);
    error InsufficientGasPayment(uint256 required, uint256 provided);
    error RefundFailed();

    event Bridged(
        address indexed sender,
        uint32 indexed destinationDomain,
        bytes32 indexed recipient,
        uint256 grossAmount,
        uint256 feeAmount,
        uint256 netAmount,
        bytes32 messageId
    );
    event TreasuryUpdated(address indexed oldTreasury, address indexed newTreasury);
    event FeeBpsUpdated(uint256 oldFeeBps, uint256 newFeeBps);
    event TokensRescued(address indexed token, address indexed to, uint256 amount);
    event ETHRescued(address indexed to, uint256 amount);

    constructor(
        address _astToken,
        address _collateral,
        address _treasury,
        address _initialOwner,
        uint256 _feeBps
    ) Ownable(_initialOwner) {
        if (
            _astToken == address(0) ||
            _collateral == address(0) ||
            _treasury == address(0) ||
            _initialOwner == address(0)
        ) revert ZeroAddress();
        if (_feeBps > MAX_FEE_BPS) revert InvalidFeeBps(_feeBps);

        astToken = IERC20(_astToken);
        collateral = IHypERC20Collateral(_collateral);
        treasury = _treasury;
        feeBps = _feeBps;
    }

    /// @notice Allows Hyperlane Mailbox/IGP to refund excess native gas payments.
    receive() external payable {}

    function quoteBridge(uint32 destinationDomain, uint256 grossAmount)
        external
        view
        returns (uint256 feeAmount, uint256 netAmount, uint256 gasQuote)
    {
        feeAmount = (grossAmount * feeBps) / BPS_DENOMINATOR;
        netAmount = grossAmount - feeAmount;
        gasQuote = collateral.quoteGasPayment(destinationDomain);
    }

    function bridgeTo(
        uint32 destinationDomain,
        bytes32 recipient,
        uint256 grossAmount
    ) external payable nonReentrant whenNotPaused returns (bytes32 messageId) {
        if (recipient == bytes32(0)) revert ZeroAddress();
        if (grossAmount == 0) revert ZeroAmount();

        uint256 feeAmount = (grossAmount * feeBps) / BPS_DENOMINATOR;
        uint256 netAmount = grossAmount - feeAmount;
        if (netAmount == 0) revert ZeroAmount();

        uint256 gasQuote = collateral.quoteGasPayment(destinationDomain);
        if (msg.value < gasQuote) revert InsufficientGasPayment(gasQuote, msg.value);

        // Exclude msg.value so only excess gas from this call is refunded (never stray ETH).
        uint256 balanceBefore = address(this).balance - msg.value;

        astToken.safeTransferFrom(msg.sender, address(this), grossAmount);

        if (feeAmount > 0) {
            astToken.safeTransfer(treasury, feeAmount);
        }

        astToken.forceApprove(address(collateral), netAmount);
        messageId = collateral.transferRemote{value: msg.value}(
            destinationDomain,
            recipient,
            netAmount
        );
        astToken.forceApprove(address(collateral), 0);

        uint256 balanceAfter = address(this).balance;
        if (balanceAfter > balanceBefore) {
            uint256 refund = balanceAfter - balanceBefore;
            (bool ok, ) = payable(msg.sender).call{value: refund}("");
            if (!ok) revert RefundFailed();
        }

        emit Bridged(
            msg.sender,
            destinationDomain,
            recipient,
            grossAmount,
            feeAmount,
            netAmount,
            messageId
        );
    }

    function setTreasury(address _newTreasury) external onlyOwner {
        if (_newTreasury == address(0)) revert ZeroAddress();
        emit TreasuryUpdated(treasury, _newTreasury);
        treasury = _newTreasury;
    }

    function setFeeBps(uint256 _newFeeBps) external onlyOwner {
        if (_newFeeBps > MAX_FEE_BPS) revert InvalidFeeBps(_newFeeBps);
        emit FeeBpsUpdated(feeBps, _newFeeBps);
        feeBps = _newFeeBps;
    }

    function rescueERC20(address token, address to, uint256 amount) external onlyOwner {
        if (token == address(0) || to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        IERC20(token).safeTransfer(to, amount);
        emit TokensRescued(token, to, amount);
    }

    function rescueETH(address payable to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        (bool ok, ) = to.call{value: amount}("");
        if (!ok) revert RefundFailed();
        emit ETHRescued(to, amount);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }
}
