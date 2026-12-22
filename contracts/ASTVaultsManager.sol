// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface AggregatorV3Interface {
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80);
    function decimals() external view returns (uint8);
}

/**
 * @title Awsan Sultan Global Vaults, Strategic Emergency Reserve & Multi-Currency Manager
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Official AST Network Vaults & Reserve Manager
 * @dev Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3
 */
contract ASTVaultsManager is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant JURISDICTION = "YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3";

    IERC20 public astToken;
    address public immutable multisigAdmin;

    AggregatorV3Interface public goldUsdFeed;
    uint256 public constant TOTAL_GOLD_GRAMS_TARGET = 90_419_930;
    uint256 public constant AST_PER_GOLD_GRAM = 100;

    uint256 public fallbackGoldUsdPerGram = 12157000000;
    uint256 public oracleMaxAge = 24 hours;
    uint256 public constant NOTICE_PERIOD = 24 hours;

    struct Vault {
        string name;
        uint256 totalAllocated;
        uint256 amountWithdrawn;
        uint256 startReleaseTime;
        uint256 releaseDuration;
        bool isStrictLocked;
    }

    mapping(uint256 => Vault) public vaults;
    uint256 public totalVaultsCount = 5;

    uint256 public constant LIQUIDITY_VAULT = 1;
    uint256 public constant ASSET_VAULT = 2;
    uint256 public constant TRUST_VAULT = 3;
    uint256 public constant ECOSYSTEM_VAULT = 4;
    uint256 public constant STRATEGIC_RESERVE_VAULT = 5;

    bool public emergencyVaultActive = false;

    struct ScheduleProposal {
        uint256 vaultId;
        uint256 newStartReleaseTime;
        uint256 newReleaseDuration;
        uint256 unlockExecutionTime;
        bool executed;
    }

    struct RebalanceProposal {
        uint256 fromVaultId;
        uint256 toVaultId;
        uint256 amount;
        uint256 unlockExecutionTime;
        bool executed;
    }

    mapping(uint256 => ScheduleProposal) public scheduleProposals;
    uint256 public scheduleProposalCount;
    mapping(uint256 => RebalanceProposal) public rebalanceProposals;
    uint256 public rebalanceProposalCount;
    mapping(uint256 => bool) public pendingLockConfirmation;
    mapping(uint256 => uint256) public emergencyUnlockNoticeTime;

    mapping(string => uint256) public fiatRatesPerUsd;
    string[] public supportedCurrencies;
    mapping(string => bool) private isCurrencyRegistered;

    event AstTokenLinked(address indexed tokenAddress);
    event FundWithdrawn(uint256 indexed vaultId, address indexed to, uint256 amount);
    event EmergencyReserveDeposited(address indexed from, uint256 amount, uint256 newTotalAllocated);
    event EmergencyVaultActivationChanged(bool isActive);
    event EmergencyReserveWithdrawn(address indexed to, uint256 amount, string purpose);
    event CustomVaultCreated(uint256 indexed vaultId, string name, uint256 allocation, bool isStrictLocked);
    event VaultStrictLockConfirmed(uint256 indexed vaultId);
    event VaultEmergencyUnlocked(uint256 indexed vaultId);
    event ScheduleChangeProposed(uint256 indexed proposalId, uint256 indexed vaultId, uint256 executeAfter);
    event ScheduleChangeExecuted(uint256 indexed proposalId, uint256 indexed vaultId);
    event RebalanceProposed(uint256 indexed proposalId, uint256 fromVault, uint256 toVault, uint256 amount, uint256 executeAfter);
    event RebalanceExecuted(uint256 indexed proposalId, uint256 fromVault, uint256 toVault, uint256 amount);
    event GoldOracleUpdated(address indexed newFeed, uint256 fallbackGramPriceUsd8);
    event CurrencyRateUpdated(string currencyCode, uint256 ratePerUsd8);

    constructor(address _multisigAdmin) Ownable(_multisigAdmin != address(0) ? _multisigAdmin : msg.sender) {
        multisigAdmin = _multisigAdmin != address(0) ? _multisigAdmin : msg.sender;

        vaults[LIQUIDITY_VAULT]         = Vault("Liquidity & Clearing Vault", 3616797200 * 10**18, 0, block.timestamp, 0, false);
        vaults[ASSET_VAULT]             = Vault("Asset-Backed Development Vault", 2260498250 * 10**18, 0, block.timestamp, 730 days, false);
        vaults[TRUST_VAULT]             = Vault("Sovereign Trust Vault", 1356298950 * 10**18, 0, block.timestamp + 180 days, 730 days, false);
        vaults[ECOSYSTEM_VAULT]         = Vault("Ecosystem & Airdrop Vault", 1808398600 * 10**18, 0, block.timestamp, 365 days, false);
        vaults[STRATEGIC_RESERVE_VAULT] = Vault("Strategic Emergency & Variance Reserve", 0, 0, block.timestamp, 0, false);

        _setRate("USD", 100000000);
        _setRate("EUR", 92000000);
        _setRate("GBP", 79000000);
        _setRate("SAR", 375000000);
        _setRate("AED", 367250000);
        _setRate("YER", 53500000000);
        _setRate("KWD", 30700000);
        _setRate("QAR", 364000000);
        _setRate("BHD", 37700000);
        _setRate("OMR", 38500000);
        _setRate("JOD", 70900000);
        _setRate("EGP", 5050000000);
        _setRate("IQD", 131000000000);
        _setRate("MAD", 1000000000);
        _setRate("DZD", 13400000000);
        _setRate("TND", 315000000);
        _setRate("TRY", 3500000000);
        _setRate("JPY", 15400000000);
        _setRate("CNY", 725000000);
        _setRate("INR", 8450000000);
        _setRate("CHF", 88000000);
        _setRate("CAD", 140000000);
        _setRate("AUD", 154000000);
        _setRate("RUB", 10000000000);
        _setRate("BRL", 600000000);
    }

    function setAstToken(address _astToken) external onlyOwner {
        require(_astToken != address(0), "Invalid AST address");
        astToken = IERC20(_astToken);
        emit AstTokenLinked(_astToken);
    }

    function depositAndAllocateToEmergencyVault(uint256 _amount) external onlyOwner nonReentrant {
        require(address(astToken) != address(0) && _amount > 0, "Invalid params");
        astToken.safeTransferFrom(msg.sender, address(this), _amount);
        vaults[STRATEGIC_RESERVE_VAULT].totalAllocated += _amount;
        emit EmergencyReserveDeposited(msg.sender, _amount, vaults[STRATEGIC_RESERVE_VAULT].totalAllocated);
    }

    function allocateUnassignedVarianceToEmergency(uint256 _varianceAmount) external onlyOwner {
        require(_varianceAmount > 0, "Variance must be > 0");
        vaults[STRATEGIC_RESERVE_VAULT].totalAllocated += _varianceAmount;
        emit EmergencyReserveDeposited(msg.sender, _varianceAmount, vaults[STRATEGIC_RESERVE_VAULT].totalAllocated);
    }

    function setEmergencyVaultActivation(bool _isActive) external onlyOwner {
        emergencyVaultActive = _isActive;
        emit EmergencyVaultActivationChanged(_isActive);
    }

    function withdrawEmergencyReserve(address _to, uint256 _amount, string calldata _purpose) external onlyOwner nonReentrant {
        require(address(astToken) != address(0) && emergencyVaultActive, "Emergency vault not active");
        require(_to != address(0) && _amount > 0, "Invalid parameters");
        Vault storage v = vaults[STRATEGIC_RESERVE_VAULT];
        require(v.totalAllocated - v.amountWithdrawn >= _amount, "Insufficient emergency reserve");

        v.amountWithdrawn += _amount;
        astToken.safeTransfer(_to, _amount);
        emit EmergencyReserveWithdrawn(_to, _amount, _purpose);
    }

    function proposeVaultScheduleUpdate(uint256 _vaultId, uint256 _newStart, uint256 _newDuration) external onlyOwner returns (uint256 proposalId) {
        Vault memory v = vaults[_vaultId];
        require(v.totalAllocated > 0 && !v.isStrictLocked, "Vault invalid or strict locked");
        proposalId = ++scheduleProposalCount;
        uint256 execTime = block.timestamp + NOTICE_PERIOD;
        scheduleProposals[proposalId] = ScheduleProposal(_vaultId, _newStart, _newDuration, execTime, false);
        emit ScheduleChangeProposed(proposalId, _vaultId, execTime);
    }

    function executeVaultScheduleUpdate(uint256 _proposalId) external onlyOwner {
        ScheduleProposal storage p = scheduleProposals[_proposalId];
        require(p.unlockExecutionTime > 0 && !p.executed && block.timestamp >= p.unlockExecutionTime, "Notice not finished");
        Vault storage v = vaults[p.vaultId];
        require(!v.isStrictLocked, "Vault strict locked");
        p.executed = true;
        v.startReleaseTime = p.newStartReleaseTime;
        v.releaseDuration = p.newReleaseDuration;
        emit ScheduleChangeExecuted(_proposalId, p.vaultId);
    }

    function proposeVaultRebalance(uint256 _fromId, uint256 _toId, uint256 _amount) external onlyOwner returns (uint256 proposalId) {
        require(_fromId != _toId && _amount > 0, "Invalid params");
        Vault memory fromV = vaults[_fromId];
        require(fromV.totalAllocated > 0 && vaults[_toId].totalAllocated > 0 && !fromV.isStrictLocked, "Vault invalid");
        require(fromV.totalAllocated - fromV.amountWithdrawn >= _amount, "Insufficient balance");
        proposalId = ++rebalanceProposalCount;
        uint256 execTime = block.timestamp + NOTICE_PERIOD;
        rebalanceProposals[proposalId] = RebalanceProposal(_fromId, _toId, _amount, execTime, false);
        emit RebalanceProposed(proposalId, _fromId, _toId, _amount, execTime);
    }

    function executeVaultRebalance(uint256 _proposalId) external onlyOwner {
        RebalanceProposal storage p = rebalanceProposals[_proposalId];
        require(p.unlockExecutionTime > 0 && !p.executed && block.timestamp >= p.unlockExecutionTime, "Notice not finished");
        Vault storage fromV = vaults[p.fromVaultId];
        require(!fromV.isStrictLocked && fromV.totalAllocated - fromV.amountWithdrawn >= p.amount, "Cannot rebalance");
        p.executed = true;
        fromV.totalAllocated -= p.amount;
        vaults[p.toVaultId].totalAllocated += p.amount;
        emit RebalanceExecuted(_proposalId, p.fromVaultId, p.toVaultId, p.amount);
    }

    function createCustomVault(string calldata _name, uint256 _allocation, uint256 _start, uint256 _duration, bool _strict) external onlyOwner returns (uint256 newId) {
        require(_allocation > 0, "Allocation > 0");
        newId = ++totalVaultsCount;
        vaults[newId] = Vault(_name, _allocation, 0, _start, _duration, _strict);
        emit CustomVaultCreated(newId, _name, _allocation, _strict);
    }

    function step1_RequestStrictLock(uint256 _vaultId) external onlyOwner {
        require(vaults[_vaultId].totalAllocated > 0, "Vault does not exist");
        pendingLockConfirmation[_vaultId] = true;
    }

    function step2_ConfirmStrictLock(uint256 _vaultId) external onlyOwner {
        require(pendingLockConfirmation[_vaultId], "Call step1 first");
        pendingLockConfirmation[_vaultId] = false;
        vaults[_vaultId].isStrictLocked = true;
        emit VaultStrictLockConfirmed(_vaultId);
    }

    function proposeEmergencyUnlock(uint256 _vaultId) external onlyOwner {
        require(vaults[_vaultId].isStrictLocked, "Already flexible");
        emergencyUnlockNoticeTime[_vaultId] = block.timestamp + NOTICE_PERIOD;
    }

    function executeEmergencyUnlock(uint256 _vaultId) external onlyOwner {
        uint256 t = emergencyUnlockNoticeTime[_vaultId];
        require(t > 0 && block.timestamp >= t, "24h notice not completed");
        emergencyUnlockNoticeTime[_vaultId] = 0;
        vaults[_vaultId].isStrictLocked = false;
        emit VaultEmergencyUnlocked(_vaultId);
    }

    function getGoldGramPriceUsd8() public view returns (uint256 priceUsd8, bool isLiveOracle) {
        if (address(goldUsdFeed) != address(0)) {
            try goldUsdFeed.latestRoundData() returns (uint80, int256 answer, uint256, uint256 updatedAt, uint80) {
                if (answer > 0 && updatedAt > 0 && block.timestamp - updatedAt <= oracleMaxAge) {
                    uint8 dec = goldUsdFeed.decimals();
                    uint256 ounceUsd8 = dec == 8 ? uint256(answer) : (dec < 8 ? uint256(answer) * (10 ** (8 - dec)) : uint256(answer) / (10 ** (dec - 8)));
                    return ((ounceUsd8 * 10_000_000) / 311_034_768, true);
                }
            } catch {}
        }
        return (fallbackGoldUsdPerGram, false);
    }

    function convertAstValue(uint256 _astAmount, string calldata _currencyCode) public view returns (uint256 goldGrams18, uint256 valueUsd8, uint256 valueLocal8, bool isLiveOraclePrice) {
        uint256 rate = fiatRatesPerUsd[_currencyCode];
        require(rate > 0, "Currency not registered");
        (uint256 gramUsd8, bool isLive) = getGoldGramPriceUsd8();
        goldGrams18 = _astAmount / AST_PER_GOLD_GRAM;
        valueUsd8 = (goldGrams18 * gramUsd8) / 1e18;
        valueLocal8 = (valueUsd8 * rate) / 1e8;
        isLiveOraclePrice = isLive;
    }

    function getVaultFullValuation(uint256 _vaultId, string calldata _currencyCode) external view returns (string memory, uint256, uint256, uint256, uint256, uint256, bool, bool) {
        Vault memory v = vaults[_vaultId];
        require(v.totalAllocated > 0, "Vault does not exist");
        uint256 maxAllowed = calculateMaxAllowed(_vaultId);
        uint256 avail = maxAllowed > v.amountWithdrawn ? maxAllowed - v.amountWithdrawn : 0;
        (uint256 grams, uint256 usdVal, uint256 localVal, bool isLive) = convertAstValue(v.totalAllocated, _currencyCode);
        return (v.name, v.totalAllocated, avail, grams, usdVal, localVal, v.isStrictLocked, isLive);
    }

    function _setRate(string memory _code, uint256 _ratePerUsd8) internal {
        require(_ratePerUsd8 > 0, "Rate > 0");
        if (!isCurrencyRegistered[_code]) {
            isCurrencyRegistered[_code] = true;
            supportedCurrencies.push(_code);
        }
        fiatRatesPerUsd[_code] = _ratePerUsd8;
        emit CurrencyRateUpdated(_code, _ratePerUsd8);
    }

    function batchSetCurrencyRates(string[] calldata _codes, uint256[] calldata _rates) external onlyOwner {
        require(_codes.length == _rates.length, "Length mismatch");
        for (uint256 i = 0; i < _codes.length; i++) _setRate(_codes[i], _rates[i]);
    }

    function updateGoldOracleAndFallback(address _newFeed, uint256 _fallbackUsd8, uint256 _maxAge) external onlyOwner {
        require(_fallbackUsd8 > 0 && _maxAge >= 1 hours, "Invalid params");
        goldUsdFeed = AggregatorV3Interface(_newFeed);
        fallbackGoldUsdPerGram = _fallbackUsd8;
        oracleMaxAge = _maxAge;
        emit GoldOracleUpdated(_newFeed, _fallbackUsd8);
    }

    function withdrawFromVault(uint256 _vaultId, address _to, uint256 _amount) external onlyOwner nonReentrant {
        require(address(astToken) != address(0) && _vaultId != STRATEGIC_RESERVE_VAULT, "Invalid call");
        Vault storage vault = vaults[_vaultId];
        require(vault.totalAllocated > 0 && _to != address(0) && _amount > 0, "Invalid params");
        uint256 maxAllowed = calculateMaxAllowed(_vaultId);
        require(vault.amountWithdrawn + _amount <= maxAllowed, "Exceeds unlocked vest");
        vault.amountWithdrawn += _amount;
        astToken.safeTransfer(_to, _amount);
        emit FundWithdrawn(_vaultId, _to, _amount);
    }

    function calculateMaxAllowed(uint256 _vaultId) public view returns (uint256) {
        Vault memory v = vaults[_vaultId];
        if (block.timestamp < v.startReleaseTime) return 0;
        if (v.releaseDuration == 0 || block.timestamp >= v.startReleaseTime + v.releaseDuration) return v.totalAllocated;
        return (v.totalAllocated * (block.timestamp - v.startReleaseTime)) / v.releaseDuration;
    }

    function getAvailableToWithdraw(uint256 _vaultId) external view returns (uint256) {
        if (_vaultId == STRATEGIC_RESERVE_VAULT && !emergencyVaultActive) return 0;
        uint256 maxAllowed = calculateMaxAllowed(_vaultId);
        uint256 withdrawn = vaults[_vaultId].amountWithdrawn;
        return maxAllowed > withdrawn ? maxAllowed - withdrawn : 0;
    }

    function getContractAstBalance() external view returns (uint256) {
        if (address(astToken) == address(0)) return 0;
        return astToken.balanceOf(address(this));
    }
}