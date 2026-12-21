// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

interface AggregatorV3Interface {
    function decimals() external view returns (uint8);
    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
}

/**
 * @title AWSAN SULTAN ART (ASA) - Gold-Pegged Multi-Chain Sovereign Contract (v13)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Features:
 *      - Real-Time Gold (XAU/USD) Oracle Pegging via Chainlink + Native Token Oracle Conversion
 *      - Synchronized Gold-Indexed Phase Pricing across all active EVM Networks
 *      - Per-Chain Dedicated Token ID Ranges (#0 to #44,999 across 12 Networks)
 *      - Instant Zero-Fee Allocation upon deployment on every activated EVM network:
 *          * 1,000 NFTs -> 0xB33c8E9024E4C965271248599D1632Fa345E5083
 *          * 1,000 NFTs -> 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
 *      - Single Token ID or Range Direct Allocation & Marketplace Batch Designation
 *      - ERC-721A Gas-Optimized Batch Minting + ERC-2981 Dynamic Sliding-Scale Royalties (5.0% -> 1.0%)
 *      - Real-Time Cross-Chain Valuation & Metadata Sync (ERC-4906)
 *
 * =================================================================================================
 * METAMASK GAS CURRENCY & DEPLOYMENT CHECKLIST (PREPARE IN METAMASK BEFORE DEPLOYING IN REMIX)
 * =================================================================================================
 *  1. Base Mainnet (Chain ID: 8453)       | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #0 - #5,999
 *  2. BNB Smart Chain (Chain ID: 56)      | Gas Currency: BNB  | Est. Gas: ~1,550,000 | Range: #6,000 - #11,999
 *  3. Polygon Mainnet (Chain ID: 137)     | Gas Currency: POL  | Est. Gas: ~1,550,000 | Range: #12,000 - #16,999
 *  4. AIDB Sovereign (Chain ID: 2026)     | Gas Currency: AIDB | Est. Gas: ~1,550,000 | Range: #17,000 - #21,999
 *  5. Robinhood Chain (Chain ID: 4663)    | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #22,000 - #25,999
 *  6. Avalanche C-Chain (Chain ID: 43114) | Gas Currency: AVAX | Est. Gas: ~1,550,000 | Range: #26,000 - #28,999
 *  7. Ethereum Mainnet (Chain ID: 1)      | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #29,000 - #31,999
 *  8. Arbitrum One (Chain ID: 42161)      | Gas Currency: ETH  | Est. Gas: ~2,100,000 | Range: #32,000 - #34,999
 *  9. OP Mainnet (Chain ID: 10)           | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #35,000 - #37,999
 * 10. Linea Mainnet (Chain ID: 59144)     | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #38,000 - #40,499
 * 11. Scroll Mainnet (Chain ID: 534352)   | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #40,500 - #42,999
 * 12. Blast Mainnet (Chain ID: 81457)     | Gas Currency: ETH  | Est. Gas: ~1,550,000 | Range: #43,000 - #44,999
 * =================================================================================================
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // --- Official Provenance & Global Constants ---
    string public constant CREATOR_LEGAL_NAME = "ENG. AWSAN ADEL ABDULBARI AHMED SULTAN";
    string public constant OFFICIAL_REPOSITORY = "https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT";
    uint256 public constant GLOBAL_MAX_SUPPLY = 45000;
    uint256 public constant RESERVED_SUPPLY = 2000;
    uint256 public constant ICONIC_TOKEN_0_USD = 100000; // $100,000 Reference Valuation for Token #0

    // --- Full Unabbreviated Wallet Addresses ---
    address public walletOne = 0xB33c8E9024E4C965271248599D1632Fa345E5083;
    address public walletTwo = 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf;

    // --- Per-Chain Dedicated Numbering & Supply ---
    string public networkName;
    string public gasCurrencySymbol;
    uint256 public chainStartTokenId;
    uint256 public chainEndTokenId;
    uint256 public maxSupply;
    uint256 public globalOffsetMinted = 0;
    uint256 public maxPerWallet = 20;
    bool public isMintActive = false;
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0; // Synced across all active networks (0 to 4)

    // --- Real-Time Gold (XAU/USD) Oracle Pegging & Synchronization ---
    AggregatorV3Interface public goldUsdOracle;   // Chainlink XAU/USD Feed (8 decimals)
    AggregatorV3Interface public nativeUsdOracle; // Chainlink Native Token / USD Feed (8 decimals)
    bool public isGoldPegActive = true;
    uint256 public referenceGoldPriceUSD8 = 377500000000; // Baseline $3,775.00/oz (8 decimals)
    uint256 public liveSyncedGoldPriceUSD8 = 377500000000; // Updated live via Oracle or Cross-Chain Sync
    uint256 public lastGoldSyncTimestamp;

    // --- 5-Phase Base Pricing (Native Wei) & Base USD Values ---
    uint256 public phase0Price; // Base $1
    uint256 public phase1Price; // Base $20
    uint256 public phase2Price; // Base $60
    uint256 public phase3Price; // Base $120
    uint256 public phase4Price; // Base $1,000

    uint256[5] public basePhaseUSDValues = [1, 20, 60, 120, 1000];

    // --- Marketplace Allocation Tracking ---
    struct MarketplaceRange {
        uint256 fromId;
        uint256 toId;
        bool active;
    }
    MarketplaceRange[] public marketplaceRanges;
    mapping(uint256 => bool) public explicitMarketplaceToken;

    // --- Provenance & IPFS Anchors ---
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- ERC-4906, Gold Sync & Allocation Events ---
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
    event GoldPriceSynchronized(
        uint256 indexed chainId,
        uint256 goldPriceUSD8,
        uint256 referenceBaselineUSD8,
        uint256 timestamp
    );
    event TokensAllocatedToWallet(
        address indexed recipient,
        uint256 fromTokenId,
        uint256 toTokenId,
        uint256 quantity
    );
    event MarketplaceRangeConfigured(
        uint256 indexed fromTokenId,
        uint256 indexed toTokenId,
        bool isMarketplace
    );
    event OfficialProvenanceRegistered(
        address indexed creator,
        string legalName,
        string officialRepository,
        bytes32 provenanceHash,
        uint256 timestamp
    );
    event CrossChainSyncPulse(
        uint256 indexed chainId,
        uint256 chainMinted,
        uint256 globalEffectiveMinted,
        uint256 activePhase,
        uint256 currentNativePrice,
        uint256 currentGoldAdjustedUSD,
        uint256 liveGoldPriceUSD8,
        uint256 timestamp
    );

    constructor() ERC721A("AWSAN SULTAN ART", "ASA") Ownable(msg.sender) {
        PROVENANCE_CIPHER_HASH = keccak256(
            abi.encodePacked(
                CREATOR_LEGAL_NAME,
                OFFICIAL_REPOSITORY,
                baseURI,
                contractMetadataURI,
                0xB33c8E9024E4C965271248599D1632Fa345E5083,
                0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
            )
        );
        REPOSITORY_ANCHOR_HASH = keccak256(abi.encodePacked(OFFICIAL_REPOSITORY));
        lastGoldSyncTimestamp = block.timestamp;

        uint256 cid = block.chainid;

        if (cid == 8453) {
            networkName = "Base Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 0;
            chainEndTokenId = 5999;
            maxSupply = 6000;
            _setEthPrices();
        } else if (cid == 56) {
            networkName = "BNB Smart Chain";
            gasCurrencySymbol = "BNB";
            chainStartTokenId = 6000;
            chainEndTokenId = 11999;
            maxSupply = 6000;
            phase0Price = 1790670606142000;
            phase1Price = 35813412122839996;
            phase2Price = 107440236368520000;
            phase3Price = 214880472737040000;
            phase4Price = 1790670606142000128;
        } else if (cid == 137) {
            networkName = "Polygon Mainnet";
            gasCurrencySymbol = "POL";
            chainStartTokenId = 12000;
            chainEndTokenId = 16999;
            maxSupply = 5000;
            phase0Price = 13315579227696404480;
            phase1Price = 266311584553928065024;
            phase2Price = 798934753661784293376;
            phase3Price = 1597869507323568586752;
            phase4Price = 13315579227696403578880;
        } else if (cid == 2026) {
            networkName = "AIDB Sovereign Chain";
            gasCurrencySymbol = "AIDB";
            chainStartTokenId = 17000;
            chainEndTokenId = 21999;
            maxSupply = 5000;
            phase0Price = 1 ether;
            phase1Price = 20 ether;
            phase2Price = 60 ether;
            phase3Price = 120 ether;
            phase4Price = 1000 ether;
        } else if (cid == 4663) {
            networkName = "Robinhood Chain";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 22000;
            chainEndTokenId = 25999;
            maxSupply = 4000;
            _setEthPrices();
        } else if (cid == 43114) {
            networkName = "Avalanche C-Chain";
            gasCurrencySymbol = "AVAX";
            chainStartTokenId = 26000;
            chainEndTokenId = 28999;
            maxSupply = 3000;
            phase0Price = 153846153846153856;
            phase1Price = 3076923076923077120;
            phase2Price = 9230769230769229824;
            phase3Price = 18461538461538459648;
            phase4Price = 153846153846153838592;
        } else if (cid == 1) {
            networkName = "Ethereum Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 29000;
            chainEndTokenId = 31999;
            maxSupply = 3000;
            goldUsdOracle = AggregatorV3Interface(0x214eD9Da11D2fbe465a6fc601a91E62EbEc1a0D6);
            nativeUsdOracle = AggregatorV3Interface(0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419);
            _setEthPrices();
        } else if (cid == 42161) {
            networkName = "Arbitrum One";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 32000;
            chainEndTokenId = 34999;
            maxSupply = 3000;
            _setEthPrices();
        } else if (cid == 10) {
            networkName = "OP Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 35000;
            chainEndTokenId = 37999;
            maxSupply = 3000;
            _setEthPrices();
        } else if (cid == 59144) {
            networkName = "Linea Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 38000;
            chainEndTokenId = 40499;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 534352) {
            networkName = "Scroll Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 40500;
            chainEndTokenId = 42999;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 81457) {
            networkName = "Blast Mainnet";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 43000;
            chainEndTokenId = 44999;
            maxSupply = 2000;
            _setEthPrices();
        } else {
            networkName = "Custom EVM Network";
            gasCurrencySymbol = "ETH";
            chainStartTokenId = 0;
            chainEndTokenId = 2999;
            maxSupply = 3000;
            _setEthPrices();
        }

        // 1. Instant Zero-Fee Allocation of First 1,000 NFTs on this network to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);
        emit TokensAllocatedToWallet(
            0xB33c8E9024E4C965271248599D1632Fa345E5083,
            chainStartTokenId,
            chainStartTokenId + 999,
            1000
        );

        // 2. Instant Zero-Fee Allocation of Next 1,000 NFTs on this network to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);
        emit TokensAllocatedToWallet(
            0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf,
            chainStartTokenId + 1000,
            chainStartTokenId + 1999,
            1000
        );

        // 3. Configure Default Royalty (5.0% base, dynamically scaled down to 1.0% on high-value sales)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        emit OfficialProvenanceRegistered(
            msg.sender,
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            block.timestamp
        );
        emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + 1999);
    }

    function _startTokenId() internal view virtual override returns (uint256) {
        return chainStartTokenId;
    }

    function _setEthPrices() internal {
        phase0Price = 600236493178312;
        phase1Price = 12004729863566244;
        phase2Price = 36014189590698736;
        phase3Price = 72028379181397472;
        phase4Price = 600236493178312320;
    }

    // =========================================================================
    // REAL-TIME GOLD (XAU/USD) ORACLE & SYNCHRONIZED PRICING ENGINE
    // =========================================================================

    /**
     * @notice Reads the latest live XAU/USD gold price (8 decimals) from Chainlink if configured,
     *         or returns the latest cross-chain synchronized gold price.
     */
    function getLatestGoldPriceUSD8() public view returns (uint256) {
        if (address(goldUsdOracle) != address(0)) {
            (, int256 price, , uint256 updatedAt, ) = goldUsdOracle.latestRoundData();
            if (price > 0 && updatedAt > 0) {
                return uint256(price);
            }
        }
        return liveSyncedGoldPriceUSD8;
    }

    /**
     * @notice Returns the Gold-Adjusted USD price (in 8 decimals, e.g. 100000000 = $1.00)
     *         for any phase (0 to 4), dynamically scaled to real-time XAU/USD price.
     */
    function getGoldAdjustedPhaseUSD8(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 baseUSD8 = basePhaseUSDValues[phase] * 1e8;
        if (!isGoldPegActive) {
            return baseUSD8;
        }
        uint256 currentGold = getLatestGoldPriceUSD8();
        return (baseUSD8 * currentGold) / referenceGoldPriceUSD8;
    }

    /**
     * @notice Synchronizes the live Gold (XAU/USD) price across networks and refreshes metadata.
     * @param _newGoldPriceUSD8 Live XAU/USD price with 8 decimals (e.g., 378130000000 for $3,781.30)
     */
    function syncLiveGoldPrice(uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGoldPriceUSD8 > 0, "Invalid gold price");
        liveSyncedGoldPriceUSD8 = _newGoldPriceUSD8;
        lastGoldSyncTimestamp = block.timestamp;

        uint256 minted = totalSupply();
        if (minted > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + minted - 1);
        }
        emit GoldPriceSynchronized(block.chainid, _newGoldPriceUSD8, referenceGoldPriceUSD8, block.timestamp);
    }

    function setGoldOracles(
        address _goldUsdOracle,
        address _nativeUsdOracle,
        uint256 _referenceBaselineUSD8,
        bool _enableGoldPeg
    ) external onlyOwner {
        goldUsdOracle = AggregatorV3Interface(_goldUsdOracle);
        nativeUsdOracle = AggregatorV3Interface(_nativeUsdOracle);
        if (_referenceBaselineUSD8 > 0) {
            referenceGoldPriceUSD8 = _referenceBaselineUSD8;
        }
        isGoldPegActive = _enableGoldPeg;
    }

    // =========================================================================
    // DIRECT WALLET ALLOCATION (BY RANGE OR BY SINGLE/LIST TOKEN IDs)
    // =========================================================================

    function allocateRangeToWallet(
        address toWallet,
        uint256 fromTokenId,
        uint256 toTokenId
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid recipient");
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of chain range");
        require(toTokenId >= fromTokenId, "Invalid range order");

        uint256 nextExpectedId = chainStartTokenId + totalSupply();
        require(fromTokenId == nextExpectedId, "Must allocate sequentially from next unminted ID");

        uint256 quantity = (toTokenId - fromTokenId) + 1;
        require(totalSupply() + quantity <= maxSupply, "Exceeds chain max supply");

        _mint(toWallet, quantity);

        emit TokensAllocatedToWallet(toWallet, fromTokenId, toTokenId, quantity);
        emit BatchMetadataUpdate(fromTokenId, toTokenId);
    }

    function allocateSingleOrListToWallet(
        address toWallet,
        uint256[] calldata tokenIds
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid recipient");
        require(tokenIds.length > 0, "Empty token ID list");

        for (uint256 i = 0; i < tokenIds.length; i++) {
            uint256 targetId = tokenIds[i];
            uint256 nextExpectedId = chainStartTokenId + totalSupply();
            require(targetId == nextExpectedId, "Token ID must match next sequential unminted ID");
            require(totalSupply() + 1 <= maxSupply, "Exceeds chain max supply");

            _mint(toWallet, 1);
            emit TokensAllocatedToWallet(toWallet, targetId, targetId, 1);
            emit MetadataUpdate(targetId);
        }
    }

    // =========================================================================
    // MARKETPLACE BUYERS ALLOCATION & PER-TOKEN STAGE/PRICE LOOKUP
    // =========================================================================

    function designateMarketplaceRange(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool isMarketplace
    ) external onlyOwner {
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of chain range");
        require(toTokenId >= fromTokenId, "Invalid range");

        marketplaceRanges.push(MarketplaceRange({
            fromId: fromTokenId,
            toId: toTokenId,
            active: isMarketplace
        }));

        emit MarketplaceRangeConfigured(fromTokenId, toTokenId, isMarketplace);
    }

    function designateMarketplaceSingleTokens(
        uint256[] calldata tokenIds,
        bool isMarketplace
    ) external onlyOwner {
        for (uint256 i = 0; i < tokenIds.length; i++) {
            uint256 tid = tokenIds[i];
            require(tid >= chainStartTokenId && tid <= chainEndTokenId, "Out of chain range");
            explicitMarketplaceToken[tid] = isMarketplace;
            emit MarketplaceRangeConfigured(tid, tid, isMarketplace);
        }
    }

    function isMarketplaceToken(uint256 tokenId) public view returns (bool) {
        if (explicitMarketplaceToken[tokenId]) {
            return true;
        }
        for (uint256 i = marketplaceRanges.length; i > 0; i--) {
            MarketplaceRange memory r = marketplaceRanges[i - 1];
            if (tokenId >= r.fromId && tokenId <= r.toId) {
                return r.active;
            }
        }
        return tokenId >= (chainStartTokenId + RESERVED_SUPPLY) && tokenId <= chainEndTokenId;
    }

    // =========================================================================
    // GLOBAL & PER-TOKEN PHASE AND GOLD-ADJUSTED PRICE ENGINE
    // =========================================================================

    function getPhaseForGlobalTokenId(uint256 globalTokenId) public view returns (uint256) {
        uint256 computedPhase;
        if (globalTokenId < 11250) {
            computedPhase = 0; // #0 to #11,249 (25%) -> Base $1 * Gold Factor
        } else if (globalTokenId < 27000) {
            computedPhase = 1; // #11,250 to #26,999 (35%) -> Base $20 * Gold Factor
        } else if (globalTokenId < 38250) {
            computedPhase = 2; // #27,000 to #38,249 (25%) -> Base $60 * Gold Factor
        } else if (globalTokenId < 42750) {
            computedPhase = 3; // #38,250 to #42,749 (10%) -> Base $120 * Gold Factor
        } else {
            computedPhase = 4; // #42,750 to #44,999 (5% VIP) -> Base $1,000 * Gold Factor
        }
        return computedPhase > globalSyncedPhase ? computedPhase : globalSyncedPhase;
    }

    function getPriceForTokenId(uint256 globalTokenId) public view returns (uint256) {
        uint256 activePhase = getPhaseForGlobalTokenId(globalTokenId);

        // If both XAU/USD and Native/USD Chainlink feeds are active, compute exact real-time Native Wei
        if (isGoldPegActive && address(goldUsdOracle) != address(0) && address(nativeUsdOracle) != address(0)) {
            (, int256 nativePrice, , uint256 nativeUpdatedAt, ) = nativeUsdOracle.latestRoundData();
            if (nativePrice > 0 && nativeUpdatedAt > 0) {
                uint256 targetUsd8 = getGoldAdjustedPhaseUSD8(activePhase);
                return (targetUsd8 * 1e18) / uint256(nativePrice);
            }
        }

        // Otherwise scale the configured native phase price proportionally to the live Gold price
        uint256 baseNativePrice;
        if (activePhase == 0) baseNativePrice = phase0Price;
        else if (activePhase == 1) baseNativePrice = phase1Price;
        else if (activePhase == 2) baseNativePrice = phase2Price;
        else if (activePhase == 3) baseNativePrice = phase3Price;
        else baseNativePrice = phase4Price;

        if (!isGoldPegActive) {
            return baseNativePrice;
        }
        uint256 currentGold = getLatestGoldPriceUSD8();
        return (baseNativePrice * currentGold) / referenceGoldPriceUSD8;
    }

    function getTokenDetailsAndPrice(uint256 tokenId) external view returns (
        uint256 id,
        bool isMinted,
        bool isForMarketplaceBuyers,
        uint256 phaseNumber,
        uint256 goldAdjustedUSD8,
        uint256 nativePriceWei,
        uint256 liveGoldPriceUSD8
    ) {
        require(tokenId >= chainStartTokenId && tokenId <= chainEndTokenId, "Token ID not on this chain");
        uint256 phase = getPhaseForGlobalTokenId(tokenId);
        return (
            tokenId,
            _exists(tokenId),
            isMarketplaceToken(tokenId),
            phase,
            getGoldAdjustedPhaseUSD8(phase),
            getPriceForTokenId(tokenId),
            getLatestGoldPriceUSD8()
        );
    }

    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 nextTokenId = chainStartTokenId + totalSupply();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForTokenId(nextTokenId + i);
        }
        return totalCost;
    }

    // --- Real-Time Gold-Adjusted Valuation for Reserved Wallet Tokens ---
    function getTokenLiveValuationUSD8(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Nonexistent token");
        uint256 currentGold = getLatestGoldPriceUSD8();
        if (tokenId == 0) {
            uint256 baseIconic8 = ICONIC_TOKEN_0_USD * 1e8;
            return isGoldPegActive ? (baseIconic8 * currentGold) / referenceGoldPriceUSD8 : baseIconic8;
        }
        uint256 nextTokenId = chainStartTokenId + totalSupply();
        uint256 currentPhase = getPhaseForGlobalTokenId(nextTokenId > chainEndTokenId ? chainEndTokenId : nextTokenId);
        return getGoldAdjustedPhaseUSD8(currentPhase);
    }

    // --- Public Mint with Instant Treasury Forwarding & Live Sync Pulse ---
    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");

        uint256 nextTokenId = chainStartTokenId + totalSupply();
        uint256 prevPhase = getPhaseForGlobalTokenId(nextTokenId);
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 newMinted = totalSupply();
        uint256 currentPointerId = chainStartTokenId + newMinted;
        uint256 checkId = currentPointerId > chainEndTokenId ? chainEndTokenId : currentPointerId;
        uint256 newPhase = getPhaseForGlobalTokenId(checkId);

        if (newPhase > globalSyncedPhase) {
            globalSyncedPhase = newPhase;
        }
        if (newPhase > prevPhase) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + newMinted - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            newMinted,
            globalOffsetMinted + newMinted,
            newPhase,
            getPriceForTokenId(checkId),
            getGoldAdjustedPhaseUSD8(newPhase),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    // --- Cross-Chain Live Sync & Admin Functions ---
    function syncGlobalPriceTier(
        uint256 _newGlobalPhase,
        uint256 _updatedGlobalOffset,
        uint256 _latestGoldPriceUSD8
    ) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        if (_updatedGlobalOffset > globalOffsetMinted) {
            globalOffsetMinted = _updatedGlobalOffset;
        }
        if (_latestGoldPriceUSD8 > 0) {
            liveSyncedGoldPriceUSD8 = _latestGoldPriceUSD8;
            lastGoldSyncTimestamp = block.timestamp;
        }

        uint256 minted = totalSupply();
        uint256 checkId = chainStartTokenId + minted;
        if (checkId > chainEndTokenId) checkId = chainEndTokenId;

        emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + minted - 1);
        emit CrossChainSyncPulse(
            block.chainid,
            minted,
            globalOffsetMinted + minted,
            _newGlobalPhase,
            getPriceForTokenId(checkId),
            getGoldAdjustedPhaseUSD8(_newGlobalPhase),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    function royaltyInfo(uint256, uint256 salePrice)
        public
        view
        virtual
        override
        returns (address receiver, uint256 royaltyAmount)
    {
        uint96 bps;
        if (salePrice < 0.06 ether) {
            bps = 500; // 5.0%
        } else if (salePrice < 0.6 ether) {
            bps = 350; // 3.5%
        } else if (salePrice < 6 ether) {
            bps = 200; // 2.0%
        } else {
            bps = 100; // 1.0% minimum royalty for high-value sales
        }
        return (walletOne, (salePrice * bps) / 10000);
    }

    function getChainDeploymentAndGasInfo() external view returns (
        string memory chainName,
        uint256 chainId,
        string memory nativeGasCurrency,
        uint256 startId,
        uint256 endId,
        uint256 totalChainSupply,
        uint256 mintedSoFar,
        uint256 remainingOnChain,
        uint256 currentGoldUSD8
    ) {
        return (
            networkName,
            block.chainid,
            gasCurrencySymbol,
            chainStartTokenId,
            chainEndTokenId,
            maxSupply,
            totalSupply(),
            maxSupply > totalSupply() ? maxSupply - totalSupply() : 0,
            getLatestGoldPriceUSD8()
        );
    }

    function setWalletOne(address _newWalletOne, uint96 _feeBasisPoints) external onlyOwner {
        require(_newWalletOne != address(0), "Invalid address");
        walletOne = _newWalletOne;
        _setDefaultRoyalty(_newWalletOne, _feeBasisPoints);
    }

    function setWalletTwo(address _newWalletTwo) external onlyOwner {
        require(_newWalletTwo != address(0), "Invalid address");
        walletTwo = _newWalletTwo;
    }

    function updateAllBasePrices(
        uint256 _p0,
        uint256 _p1,
        uint256 _p2,
        uint256 _p3,
        uint256 _p4
    ) external onlyOwner {
        phase0Price = _p0;
        phase1Price = _p1;
        phase2Price = _p2;
        phase3Price = _p3;
        phase4Price = _p4;
    }

    function setBaseURI(string memory _newBaseURI) external onlyOwner {
        baseURI = _newBaseURI;
        emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + totalSupply() - 1);
    }

    function setContractURI(string memory _newContractURI) external onlyOwner {
        contractMetadataURI = _newContractURI;
    }

    function toggleMintActive() external onlyOwner {
        isMintActive = !isMintActive;
    }

    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No balance");
        (bool success, ) = payable(walletTwo).call{value: balance}("");
        require(success, "Transfer failed");
    }

    function _baseURI() internal view virtual override returns (string memory) {
        return baseURI;
    }

    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "Nonexistent token");
        return string(abi.encodePacked(baseURI, tokenId.toString(), ".json"));
    }

    function contractURI() public view returns (string memory) {
        return contractMetadataURI;
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override(ERC721A, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
