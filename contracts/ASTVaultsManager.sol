// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title ASTVaultsManager
 * @notice Time-locked token vaults for vesting, staking pools, and ecosystem reserves.
 */
contract ASTVaultsManager is AccessControl, ReentrancyGuard {
    using SafeERC20 for IERC20;

    bytes32 public constant MANAGER_ROLE = keccak256("MANAGER_ROLE");

    struct Vault {
        address token;
        address beneficiary;
        uint256 amount;
        uint256 unlockTime;
        bool withdrawn;
    }

    Vault[] public vaults;

    event VaultCreated(
        uint256 indexed vaultId,
        address indexed token,
        address indexed beneficiary,
        uint256 amount,
        uint256 unlockTime
    );
    event VaultWithdrawn(
        uint256 indexed vaultId,
        address indexed beneficiary,
        uint256 amount
    );

    error ZeroAddress();
    error InvalidAmount();
    error InvalidUnlockTime();
    error VaultNotUnlocked(uint256 unlockTime, uint256 currentTime);
    error VaultAlreadyWithdrawn();
    error NotBeneficiary();

    constructor(address _admin) {
        if (_admin == address(0)) revert ZeroAddress();
        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(MANAGER_ROLE, _admin);
    }

    function createVault(
        address _token,
        address _beneficiary,
        uint256 _amount,
        uint256 _unlockTime
    ) external onlyRole(MANAGER_ROLE) nonReentrant returns (uint256 vaultId) {
        if (_token == address(0) || _beneficiary == address(0)) revert ZeroAddress();
        if (_amount == 0) revert InvalidAmount();
        if (_unlockTime <= block.timestamp) revert InvalidUnlockTime();

        IERC20(_token).safeTransferFrom(msg.sender, address(this), _amount);

        vaultId = vaults.length;
        vaults.push(
            Vault({
                token: _token,
                beneficiary: _beneficiary,
                amount: _amount,
                unlockTime: _unlockTime,
                withdrawn: false
            })
        );

        emit VaultCreated(vaultId, _token, _beneficiary, _amount, _unlockTime);
    }

    function withdrawVault(uint256 _vaultId) external nonReentrant {
        Vault storage v = vaults[_vaultId];
        if (v.withdrawn) revert VaultAlreadyWithdrawn();
        if (msg.sender != v.beneficiary) revert NotBeneficiary();
        if (block.timestamp < v.unlockTime) {
            revert VaultNotUnlocked(v.unlockTime, block.timestamp);
        }

        v.withdrawn = true;
        IERC20(v.token).safeTransfer(v.beneficiary, v.amount);
        emit VaultWithdrawn(_vaultId, v.beneficiary, v.amount);
    }

    function getVaultCount() external view returns (uint256) {
        return vaults.length;
    }
}
