// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface IGoldPriceOracle {
    function getLatestGoldPrice()
        external
        view
        returns (uint256 priceUsd8, uint256 updatedAt, bool isFallback);
}

/**
 * @title ASTGoldTreasury
 * @notice On-chain proof-of-reserve ledger and treasury controlled by MultiSig governance.
 */
contract ASTGoldTreasury is AccessControl {
    using SafeERC20 for IERC20;

    bytes32 public constant AUDITOR_ROLE = keccak256("AUDITOR_ROLE");
    bytes32 public constant TREASURY_ROLE = keccak256("TREASURY_ROLE");

    IGoldPriceOracle public oracle;

    struct ReserveAttestation {
        uint256 goldOuncesScaled1e4; // e.g., 10000 = 1.0000 troy oz
        string reportUri;            // IPFS/HTTPS attestation report URI
        uint256 attestedAt;
        address auditor;
    }

    ReserveAttestation[] public attestations;

    event ReserveAttested(
        uint256 indexed attestationId,
        uint256 goldOuncesScaled1e4,
        string reportUri,
        address indexed auditor
    );
    event OracleUpdated(address indexed newOracle);
    event TreasuryTokenReleased(
        address indexed token,
        address indexed to,
        uint256 amount
    );

    error ZeroAddress();

    constructor(address _oracle, address _admin) {
        if (_oracle == address(0) || _admin == address(0)) revert ZeroAddress();
        oracle = IGoldPriceOracle(_oracle);

        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(AUDITOR_ROLE, _admin);
        _grantRole(TREASURY_ROLE, _admin);
    }

    function recordReserveAttestation(
        uint256 _goldOuncesScaled1e4,
        string calldata _reportUri
    ) external onlyRole(AUDITOR_ROLE) returns (uint256 id) {
        id = attestations.length;
        attestations.push(
            ReserveAttestation({
                goldOuncesScaled1e4: _goldOuncesScaled1e4,
                reportUri: _reportUri,
                attestedAt: block.timestamp,
                auditor: msg.sender
            })
        );
        emit ReserveAttested(id, _goldOuncesScaled1e4, _reportUri, msg.sender);
    }

    function getLatestReserveValueUsd8()
        external
        view
        returns (
            uint256 goldOuncesScaled1e4,
            uint256 reserveValueUsd8,
            uint256 attestedAt
        )
    {
        if (attestations.length == 0) {
            return (0, 0, 0);
        }
        ReserveAttestation memory latest = attestations[attestations.length - 1];
        (uint256 priceUsd8, , ) = oracle.getLatestGoldPrice();
        reserveValueUsd8 = (latest.goldOuncesScaled1e4 * priceUsd8) / 1e4;
        return (latest.goldOuncesScaled1e4, reserveValueUsd8, latest.attestedAt);
    }

    function setOracle(address _newOracle)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        if (_newOracle == address(0)) revert ZeroAddress();
        oracle = IGoldPriceOracle(_newOracle);
        emit OracleUpdated(_newOracle);
    }

    function releaseToken(
        address _token,
        address _to,
        uint256 _amount
    ) external onlyRole(TREASURY_ROLE) {
        if (_token == address(0) || _to == address(0)) revert ZeroAddress();
        IERC20(_token).safeTransfer(_to, _amount);
        emit TreasuryTokenReleased(_token, _to, _amount);
    }

    function getAttestationCount() external view returns (uint256) {
        return attestations.length;
    }
}
