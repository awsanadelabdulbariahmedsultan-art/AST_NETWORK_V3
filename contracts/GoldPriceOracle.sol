// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title GoldPriceOracle
 * @notice Reads XAU/USD from Chainlink with staleness validation and circuit-breaker controls.
 */
contract GoldPriceOracle is AccessControl {
    bytes32 public constant ORACLE_ADMIN_ROLE = keccak256("ORACLE_ADMIN_ROLE");

    AggregatorV3Interface public priceFeed;
    uint256 public maxStaleness;
    uint256 public fallbackPriceUsd8;
    bool public useFallback;

    event FeedUpdated(address indexed newFeed);
    event MaxStalenessUpdated(uint256 newMaxStaleness);
    event FallbackStatusUpdated(bool enabled, uint256 fallbackPriceUsd8);

    error InvalidPrice();
    error StalePrice(uint256 updatedAt, uint256 currentTimestamp);
    error ZeroAddress();

    constructor(
        address _priceFeed,
        uint256 _maxStaleness,
        address _admin
    ) {
        if (_priceFeed == address(0) || _admin == address(0)) revert ZeroAddress();
        priceFeed = AggregatorV3Interface(_priceFeed);
        maxStaleness = _maxStaleness;

        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(ORACLE_ADMIN_ROLE, _admin);
    }

    function getLatestGoldPrice()
        external
        view
        returns (uint256 priceUsd8, uint256 updatedAt, bool isFallback)
    {
        if (useFallback) {
            if (fallbackPriceUsd8 == 0) revert InvalidPrice();
            return (fallbackPriceUsd8, block.timestamp, true);
        }

        (
            uint80 roundId,
            int256 answer,
            ,
            uint256 roundUpdatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        if (answer <= 0 || answeredInRound < roundId) revert InvalidPrice();
        if (roundUpdatedAt == 0 || block.timestamp - roundUpdatedAt > maxStaleness) {
            revert StalePrice(roundUpdatedAt, block.timestamp);
        }

        return (uint256(answer), roundUpdatedAt, false);
    }

    function setPriceFeed(address _newFeed) external onlyRole(ORACLE_ADMIN_ROLE) {
        if (_newFeed == address(0)) revert ZeroAddress();
        priceFeed = AggregatorV3Interface(_newFeed);
        emit FeedUpdated(_newFeed);
    }

    function setMaxStaleness(uint256 _newMaxStaleness)
        external
        onlyRole(ORACLE_ADMIN_ROLE)
    {
        maxStaleness = _newMaxStaleness;
        emit MaxStalenessUpdated(_newMaxStaleness);
    }

    function setFallback(bool _enabled, uint256 _fallbackPriceUsd8)
        external
        onlyRole(ORACLE_ADMIN_ROLE)
    {
        if (_enabled && _fallbackPriceUsd8 == 0) revert InvalidPrice();
        useFallback = _enabled;
        fallbackPriceUsd8 = _fallbackPriceUsd8;
        emit FallbackStatusUpdated(_enabled, _fallbackPriceUsd8);
    }
}
