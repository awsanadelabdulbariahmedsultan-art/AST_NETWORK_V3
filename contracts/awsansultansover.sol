// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

interface AggregatorV3Interface {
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
    function decimals() external view returns (uint8);
}

/**
 * @title AWSAN SULTAN ART (ASA) - Gold-Indexed Progressive Multi-Chain Sovereign Contract (v13.1)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Features:
 *      - Auto-Activated Public & Marketplace Minting immediately upon deployment (isMintActive = true)
 *      - Real-Time Gold Price (XAU/USD) Indexing & Cross-Chain Synchronized Pricing across all 5 Phases
 *      - Network-Specific Sequential Token ID Ranges (0 to 44,999 across 12 EVM Chains)
 *      - Instant Zero-Fee Allocation of 2,000 NFTs upon deployment on every activated EVM network:
 *          * First 1,000 NFTs in Chain Range  -> 0xB33c8E9024E4C965271248599D1632Fa345E5083
 *          * Second 1,000 NFTs in Chain Range -> 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
 *      - Post-Deploy Range & Single-ID Direct Wallet Allocation + Marketplace Token Designation
 *      - ERC-721A Gas-Optimized Batch Minting + ERC-2981 Dynamic Sliding-Scale Royalties (5.0% -> 1.0%)
 *      - Real-Time Cross-Chain Valuation & Metadata Sync (ERC-4906)
 *
 * @custom:gas-and-currency-guide Remix IDE & MetaMask Preparation per Network:
 *      1. Base Mainnet (8453)       | Currency: ETH  | Gas Limit: 1,550,000 | Range: 0 - 5,999
 *      2. BNB Smart Chain (56)      | Currency: BNB  | Gas Limit: 1,550,000 | Range: 6,000 - 11,999
 *      3. Polygon Mainnet (137)     | Currency: POL  | Gas Limit: 1,550,000 | Range: 12,000 - 16,999
 *      4. AIDB Sovereign (2026)     | Currency: AIDB | Gas Limit: 1,550,000 | Range: 17,000 - 21,999
 *      5. Robinhood Chain (4663)    | Currency: ETH  | Gas Limit: 1,550,000 | Range: 22,000 - 25,999
 *      6. Avalanche C-Chain (43114) | Currency: AVAX | Gas Limit: 1,550,000 | Range: 26,000 - 28,999
 *      7. Ethereum Mainnet (1)      | Currency: ETH  | Gas Limit: 1,550,000 | Range: 29,000 - 31,999
 *      8. Arbitrum One (42161)      | Currency: ETH  | Gas Limit: 2,100,000 | Range: 32,000 - 34,999
 *      9. OP Mainnet (10)           | Currency: ETH  | Gas Limit: 1,550,000 | Range: 35,000 - 37,999
 *     10. Linea Mainnet (59144)     | Currency: ETH  | Gas Limit: 1,550,000 | Range: 38,000 - 40,499
 *     11. Scroll Mainnet (534352)   | Currency: ETH  | Gas Limit: 1,550,000 | Range: 40,500 - 42,999
 *     12. Blast Mainnet (81457)     | Currency: ETH  | Gas Limit: 1,550,000 | Range: 43,000 - 44,999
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

    // --- Network-Specific Range, Gas Metadata & Global State ---
    string public networkName;
    string public nativeGasCurrency;
    uint256 public recommendedDeployGasLimit;
    uint256 public chainStartTokenId;
    uint256 public chainEndTokenId;
    uint256 public maxSupply;
    uint256 public globalOffsetMinted = 0;
    uint256 public maxPerWallet = 20;
    bool public isMintActive = true; // Auto-activated immediately upon deployment for all platforms
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0;

    // --- Gold-Indexed Live Pricing & Chainlink Oracle Integration (8 Decimals USD) ---
    AggregatorV3Interface public goldUsdPriceFeed;
    AggregatorV3Interface public nativeUsdPriceFeed;
    bool public useLiveOracles = true;

    uint256 public constant BASE_GOLD_REFERENCE_USD8 = 377500000000; // $3,775.00 / oz Reference Benchmark
    uint256 public syncedGoldPriceUSD8 = 377500000000;               // Live Synced Gold Price ($3,775.00)
    uint256 public fallbackNativePriceUSD8;

    // Base Phase Prices (Native Wei at Reference Gold Price)
    uint256 public phase0Price; // Base $1
    uint256 public phase1Price; // Base $20
    uint256 public phase2Price; // Base $60
    uint256 public phase3Price; // Base $120
    uint256 public phase4Price; // Base $1,000

    uint256[5] public phaseUSDValues = [1, 20, 60, 120, 1000];

    // --- Marketplace Designation Mapping ---
    mapping(uint256 => bool) public isMarketplaceToken;

    // --- Provenance & IPFS Anchors ---
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- ERC-4906 & Real-Time Cross-Chain Sync Events ---
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
    event MintingStatusChanged(bool isActive, uint256 timestamp);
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
        uint256 currentUSDValuation,
        uint256 liveGoldPriceUSD8,
        uint256 timestamp
    );
    event GoldPriceSynchronized(
        uint256 indexed chainId,
        uint256 newGoldPriceUSD8,
        uint256 timestamp
    );
    event GlobalStateResumed(
        uint256 indexed chainId,
        uint256 previousGlobalMinted,
        uint256 newChainMaxSupply,
        uint256 startingPhase
    );
    event TokensAllocatedToWallet(
        address indexed recipient,
        uint256 fromTokenId,
        uint256 toTokenId,
        uint256 count
    );
    event MarketplaceRangeDesignated(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool isMarketplace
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

        // 1. Configure Network-Specific Token ID Range, Gas Metadata & Chainlink Feeds
        uint256 cid = block.chainid;
        if (cid == 8453) {
            networkName = "Base Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 0;
            chainEndTokenId = 5999;
            maxSupply = 6000;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70);
        } else if (cid == 56) {
            networkName = "BNB Smart Chain";
            nativeGasCurrency = "BNB";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 6000;
            chainEndTokenId = 11999;
            maxSupply = 6000;
            phase0Price = 1790670606142000;
            phase1Price = 35813412122839996;
            phase2Price = 107440236368520000;
            phase3Price = 214880472737040000;
            phase4Price = 1790670606142000128;
            fallbackNativePriceUSD8 = 55844999999; // ~$558.45
            goldUsdPriceFeed = AggregatorV3Interface(0x86896fEB19D8A607c3b11f2aF50A0f239Bd71CD0);
            nativeUsdPriceFeed = AggregatorV3Interface(0x0567F2323251f0Aab15c8dFb1967E4e8A7D42aeE);
        } else if (cid == 137) {
            networkName = "Polygon Mainnet";
            nativeGasCurrency = "POL";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 12000;
            chainEndTokenId = 16999;
            maxSupply = 5000;
            phase0Price = 13315579227696404480;
            phase1Price = 266311584553928065024;
            phase2Price = 798934753661784293376;
            phase3Price = 1597869507323568586752;
            phase4Price = 13315579227696403578880;
            fallbackNativePriceUSD8 = 7510000; // ~$0.0751
            goldUsdPriceFeed = AggregatorV3Interface(0x0C466540B2ee1a31b441671eac0ca886e051E410);
            nativeUsdPriceFeed = AggregatorV3Interface(0xAB594600376Ec9fD91F8e885dADF0CE036862dE0);
        } else if (cid == 2026) {
            networkName = "AIDB Sovereign Chain";
            nativeGasCurrency = "AIDB";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 17000;
            chainEndTokenId = 21999;
            maxSupply = 5000;
            phase0Price = 1 ether;
            phase1Price = 20 ether;
            phase2Price = 60 ether;
            phase3Price = 120 ether;
            phase4Price = 1000 ether;
            fallbackNativePriceUSD8 = 100000000; // $1.00
        } else if (cid == 4663) {
            networkName = "Robinhood Chain";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 22000;
            chainEndTokenId = 25999;
            maxSupply = 4000;
            _setEthPrices();
        } else if (cid == 43114) {
            networkName = "Avalanche C-Chain";
            nativeGasCurrency = "AVAX";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 26000;
            chainEndTokenId = 28999;
            maxSupply = 3000;
            phase0Price = 153846153846153856;
            phase1Price = 3076923076923077120;
            phase2Price = 9230769230769229824;
            phase3Price = 18461538461538459648;
            phase4Price = 153846153846153838592;
            fallbackNativePriceUSD8 = 650000000; // ~$6.50
            goldUsdPriceFeed = AggregatorV3Interface(0x1F41Ef93d913292D32a392526455e187537A2F76);
            nativeUsdPriceFeed = AggregatorV3Interface(0x0A77230d17318075983913bC2145DB16C7366156);
        } else if (cid == 1) {
            networkName = "Ethereum Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 29000;
            chainEndTokenId = 31999;
            maxSupply = 3000;
            _setEthPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x214eD9Da11D2fbe465a6fc601a91E62EbEc1a0D6);
            nativeUsdPriceFeed = AggregatorV3Interface(0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419);
        } else if (cid == 42161) {
            networkName = "Arbitrum One";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 2100000;
            chainStartTokenId = 32000;
            chainEndTokenId = 34999;
            maxSupply = 3000;
            _setEthPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x1F954Dc24a49708C26E0C1777f16750B5C6d5a2c);
            nativeUsdPriceFeed = AggregatorV3Interface(0x639Fe6ab55C921f74e7fac1ee960C0B6293ba612);
        } else if (cid == 10) {
            networkName = "OP Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 35000;
            chainEndTokenId = 37999;
            maxSupply = 3000;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x13e3Ee699D1909E989722E753853AE30b17e08c5);
        } else if (cid == 59144) {
            networkName = "Linea Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 38000;
            chainEndTokenId = 40499;
            maxSupply = 2500;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x3c6Cd9Cc7c7a4c2Cf5a82734CD249D7D593354dA);
        } else if (cid == 534352) {
            networkName = "Scroll Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 40500;
            chainEndTokenId = 42999;
            maxSupply = 2500;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x6bF14CB0A831078629D993FDeBcB182b21A8774C);
        } else if (cid == 81457) {
            networkName = "Blast Mainnet";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 43000;
            chainEndTokenId = 44999;
            maxSupply = 2000;
            _setEthPrices();
        } else {
            networkName = "Custom EVM Network";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 1550000;
            chainStartTokenId = 0;
            chainEndTokenId = 2999;
            maxSupply = 3000;
            _setEthPrices();
        }

        // 2. Instant Zero-Fee Allocation of 1,000 NFTs to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);
        emit TokensAllocatedToWallet(
            0xB33c8E9024E4C965271248599D1632Fa345E5083,
            chainStartTokenId,
            chainStartTokenId + 999,
            1000
        );

        // 3. Instant Zero-Fee Allocation of 1,000 NFTs to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);
        emit TokensAllocatedToWallet(
            0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf,
            chainStartTokenId + 1000,
            chainStartTokenId + 1999,
            1000
        );

        // 4. Configure Default Royalty (5.0% base, dynamically scaled down to 1.0% on high-value sales)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        emit OfficialProvenanceRegistered(
            msg.sender,
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            block.timestamp
        );
        emit MintingStatusChanged(true, block.timestamp);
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
        fallbackNativePriceUSD8 = 166601000000; // ~$1,666.01
    }

    // --- Live Gold Price (XAU/USD) & Native Oracle Readers ---
    function getLatestGoldPriceUSD8() public view returns (uint256) {
        if (useLiveOracles && address(goldUsdPriceFeed) != address(0)) {
            try goldUsdPriceFeed.latestRoundData() returns (
                uint80,
                int256 answer,
                uint256,
                uint256 updatedAt,
                uint80
            ) {
                if (answer > 0 && block.timestamp - updatedAt <= 86400) {
                    uint8 dec = goldUsdPriceFeed.decimals();
                    if (dec == 8) return uint256(answer);
                    if (dec < 8) return uint256(answer) * (10 ** (8 - dec));
                    return uint256(answer) / (10 ** (dec - 8));
                }
            } catch {}
        }
        return syncedGoldPriceUSD8;
    }

    function getLatestNativePriceUSD8() public view returns (uint256) {
        if (useLiveOracles && address(nativeUsdPriceFeed) != address(0)) {
            try nativeUsdPriceFeed.latestRoundData() returns (
                uint80,
                int256 answer,
                uint256,
                uint256 updatedAt,
                uint80
            ) {
                if (answer > 0 && block.timestamp - updatedAt <= 86400) {
                    uint8 dec = nativeUsdPriceFeed.decimals();
                    if (dec == 8) return uint256(answer);
                    if (dec < 8) return uint256(answer) * (10 ** (8 - dec));
                    return uint256(answer) / (10 ** (dec - 8));
                }
            } catch {}
        }
        return fallbackNativePriceUSD8;
    }

    function getGoldAdjustedPhaseUSD8(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 baseUSD8 = phaseUSDValues[phase] * 1e8;
        uint256 currentGoldUSD8 = getLatestGoldPriceUSD8();
        return (baseUSD8 * currentGoldUSD8) / BASE_GOLD_REFERENCE_USD8;
    }

    // --- Post-Deploy Wallet Allocation (Range & Single/List IDs) ---
    function allocateRangeToWallet(
        address toWallet,
        uint256 fromTokenId,
        uint256 toTokenId
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        require(fromTokenId == _nextTokenId(), "Must start at next sequential token ID");
        require(toTokenId >= fromTokenId && toTokenId <= chainEndTokenId, "Range out of network bounds");

        uint256 count = (toTokenId - fromTokenId) + 1;
        require(totalSupply() + count <= maxSupply, "Exceeds network max supply");

        _mint(toWallet, count);
        emit TokensAllocatedToWallet(toWallet, fromTokenId, toTokenId, count);
        emit BatchMetadataUpdate(fromTokenId, toTokenId);
    }

    function allocateSingleOrListToWallet(
        address toWallet,
        uint256[] calldata tokenIds
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        uint256 len = tokenIds.length;
        require(len > 0, "Empty token ID list");
        require(totalSupply() + len <= maxSupply, "Exceeds network max supply");

        uint256 expectedNext = _nextTokenId();
        for (uint256 i = 0; i < len; i++) {
            require(tokenIds[i] == expectedNext + i, "Token IDs must follow sequential next ID");
            require(tokenIds[i] <= chainEndTokenId, "Token ID exceeds network range");
        }

        _mint(toWallet, len);
        emit TokensAllocatedToWallet(toWallet, tokenIds[0], tokenIds[len - 1], len);
        emit BatchMetadataUpdate(tokenIds[0], tokenIds[len - 1]);
    }

    // --- Marketplace Token Designation ---
    function designateMarketplaceRange(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool _isMarketplace
    ) external onlyOwner {
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of network range");
        require(toTokenId >= fromTokenId, "Invalid range");

        for (uint256 id = fromTokenId; id <= toTokenId; id++) {
            isMarketplaceToken[id] = _isMarketplace;
        }
        emit MarketplaceRangeDesignated(fromTokenId, toTokenId, _isMarketplace);
    }

    // --- Resumes Global State When Activating Additional Networks ---
    function initializeFromGlobalState(
        uint256 _globalMintedBeforeThisChain,
        uint256 _newChainMaxSupply
    ) external onlyOwner {
        require(_globalMintedBeforeThisChain + totalSupply() <= GLOBAL_MAX_SUPPLY, "Exceeds 45,000 global cap");
        globalOffsetMinted = _globalMintedBeforeThisChain;

        if (_newChainMaxSupply > 0) {
            require(_newChainMaxSupply >= totalSupply(), "Below already minted on chain");
            require(_globalMintedBeforeThisChain + _newChainMaxSupply <= GLOBAL_MAX_SUPPLY, "Exceeds 45,000 global cap");
            maxSupply = _newChainMaxSupply;
            chainEndTokenId = chainStartTokenId + _newChainMaxSupply - 1;
        }

        uint256 resumedPhase = getEffectiveGlobalPhase(_nextTokenId());
        globalSyncedPhase = resumedPhase;

        emit GlobalStateResumed(block.chainid, _globalMintedBeforeThisChain, maxSupply, resumedPhase);
        emit BatchMetadataUpdate(chainStartTokenId, _nextTokenId() - 1);
    }

    // --- Dynamic Sliding-Scale Royalties (ERC-2981: 5.0% -> 1.0% as price rises) ---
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

    // --- Global-Aware Phase & Gold-Synchronized Price Calculation ---
    function getPhaseForGlobalTokenId(uint256 globalTokenId) public pure returns (uint256) {
        if (globalTokenId < 11250) return 0; // #0 - #11,249 (25% -> Base $1)
        if (globalTokenId < 27000) return 1; // #11,250 - #26,999 (35% -> Base $20)
        if (globalTokenId < 38250) return 2; // #27,000 - #38,249 (25% -> Base $60)
        if (globalTokenId < 42750) return 3; // #38,250 - #42,749 (10% -> Base $120)
        return 4;                            // #42,750 - #44,999 (5% VIP -> Base $1,000)
    }

    function getEffectiveGlobalPhase(uint256 tokenId) public view returns (uint256) {
        uint256 computedPhase = getPhaseForGlobalTokenId(tokenId);
        return computedPhase > globalSyncedPhase ? computedPhase : globalSyncedPhase;
    }

    function getPriceForToken(uint256 tokenId) public view returns (uint256) {
        uint256 activePhase = getEffectiveGlobalPhase(tokenId);
        uint256 goldAdjustedUSD8 = getGoldAdjustedPhaseUSD8(activePhase);

        if (useLiveOracles && address(nativeUsdPriceFeed) != address(0)) {
            uint256 nativeUSD8 = getLatestNativePriceUSD8();
            if (nativeUSD8 > 0) {
                return (goldAdjustedUSD8 * 1e18) / nativeUSD8;
            }
        }

        uint256 baseNativePrice;
        if (activePhase == 0) baseNativePrice = phase0Price;
        else if (activePhase == 1) baseNativePrice = phase1Price;
        else if (activePhase == 2) baseNativePrice = phase2Price;
        else if (activePhase == 3) baseNativePrice = phase3Price;
        else baseNativePrice = phase4Price;

        uint256 currentGoldUSD8 = getLatestGoldPriceUSD8();
        return (baseNativePrice * currentGoldUSD8) / BASE_GOLD_REFERENCE_USD8;
    }

    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 startToken = _nextTokenId();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForToken(startToken + i);
        }
        return totalCost;
    }

    // --- Detailed Per-Token & Chain Phase Schedule Inspection ---
    function getTokenDetailsAndPrice(uint256 tokenId) external view returns (
        bool isMinted,
        bool designatedForMarketplace,
        uint256 phase,
        uint256 baseUSDValue,
        uint256 goldAdjustedUSD8,
        uint256 nativePriceWei
    ) {
        require(tokenId >= chainStartTokenId && tokenId <= chainEndTokenId, "Token ID outside network range");
        isMinted = _exists(tokenId);
        designatedForMarketplace = isMarketplaceToken[tokenId];
        phase = getEffectiveGlobalPhase(tokenId);
        baseUSDValue = phaseUSDValues[phase];
        goldAdjustedUSD8 = getGoldAdjustedPhaseUSD8(phase);
        nativePriceWei = getPriceForToken(tokenId);
    }

    function getChainDeploymentAndGasInfo() external view returns (
        string memory chainName,
        uint256 chainId,
        string memory gasCurrency,
        uint256 deployGasLimit,
        uint256 startTokenId,
        uint256 endTokenId,
        uint256 chainMaxSupply,
        uint256 liveGoldPriceUSD8,
        bool mintOpenNow
    ) {
        return (
            networkName,
            block.chainid,
            nativeGasCurrency,
            recommendedDeployGasLimit,
            chainStartTokenId,
            chainEndTokenId,
            maxSupply,
            getLatestGoldPriceUSD8(),
            isMintActive
        );
    }

    function getChainPhaseSchedule() external view returns (
        uint256 startId,
        uint256 endId,
        uint256 startingPhase,
        uint256 endingPhase,
        uint256 startingGoldAdjustedUSD8,
        uint256 endingGoldAdjustedUSD8,
        uint256 startingNativePriceWei,
        uint256 endingNativePriceWei
    ) {
        startId = chainStartTokenId;
        endId = chainEndTokenId;
        startingPhase = getEffectiveGlobalPhase(startId);
        endingPhase = getEffectiveGlobalPhase(endId);
        startingGoldAdjustedUSD8 = getGoldAdjustedPhaseUSD8(startingPhase);
        endingGoldAdjustedUSD8 = getGoldAdjustedPhaseUSD8(endingPhase);
        startingNativePriceWei = getPriceForToken(startId);
        endingNativePriceWei = getPriceForToken(endId);
    }

    // --- Real-Time Valuation for Reserved Wallet Tokens ---
    function getTokenLiveValuationUSD(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Nonexistent token");
        if (tokenId == 0) {
            return ICONIC_TOKEN_0_USD; // $100,000 Iconic Masterpiece
        }
        uint256 currentPhase = getEffectiveGlobalPhase(_nextTokenId());
        return getGoldAdjustedPhaseUSD8(currentPhase) / 1e8;
    }

    function getWalletsHoldingsValuation() external view returns (
        uint256 walletOneTokensCount,
        uint256 walletOneTotalUSD,
        uint256 walletTwoTokensCount,
        uint256 walletTwoTotalUSD,
        uint256 currentUnitUSD,
        uint256 liveGoldUSD8
    ) {
        uint256 currentPhase = getEffectiveGlobalPhase(_nextTokenId());
        liveGoldUSD8 = getLatestGoldPriceUSD8();
        currentUnitUSD = getGoldAdjustedPhaseUSD8(currentPhase) / 1e8;

        walletOneTokensCount = balanceOf(walletOne);
        walletTwoTokensCount = balanceOf(walletTwo);

        bool holdsIconicZero = (chainStartTokenId == 0 && _exists(0) && ownerOf(0) == walletOne);
        walletOneTotalUSD = holdsIconicZero
            ? ICONIC_TOKEN_0_USD + ((walletOneTokensCount - 1) * currentUnitUSD)
            : walletOneTokensCount * currentUnitUSD;

        walletTwoTotalUSD = walletTwoTokensCount * currentUnitUSD;
    }

    // --- Public & Marketplace Mint with Instant Treasury Forwarding & Live Sync Pulse ---
    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");
        require(_nextTokenId() + quantity - 1 <= chainEndTokenId, "Exceeds network token ID range");

        uint256 prevPhase = getEffectiveGlobalPhase(_nextTokenId());
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 nextId = _nextTokenId();
        uint256 newPhase = getEffectiveGlobalPhase(nextId);
        if (newPhase > globalSyncedPhase) {
            globalSyncedPhase = newPhase;
        }
        if (newPhase > prevPhase) {
            emit BatchMetadataUpdate(chainStartTokenId, nextId - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            globalOffsetMinted + totalSupply(),
            newPhase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(newPhase) / 1e8,
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    // --- Cross-Chain Live Gold & Tier Sync Functions ---
    function syncLiveGoldPrice(uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGoldPriceUSD8 > 0, "Invalid gold price");
        syncedGoldPriceUSD8 = _newGoldPriceUSD8;

        uint256 nextId = _nextTokenId();
        uint256 phase = getEffectiveGlobalPhase(nextId);
        emit GoldPriceSynchronized(block.chainid, _newGoldPriceUSD8, block.timestamp);
        emit BatchMetadataUpdate(chainStartTokenId, nextId - 1);
        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            globalOffsetMinted + totalSupply(),
            phase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(phase) / 1e8,
            _newGoldPriceUSD8,
            block.timestamp
        );
    }

    function syncGlobalPriceTier(uint256 _newGlobalPhase, uint256 _updatedGlobalOffset) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        if (_updatedGlobalOffset > globalOffsetMinted) {
            globalOffsetMinted = _updatedGlobalOffset;
        }

        uint256 nextId = _nextTokenId();
        emit BatchMetadataUpdate(chainStartTokenId, nextId - 1);
        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            globalOffsetMinted + totalSupply(),
            _newGlobalPhase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(_newGlobalPhase) / 1e8,
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    function setOracleConfiguration(
        address _goldFeed,
        address _nativeFeed,
        uint256 _fallbackNativeUSD8,
        bool _useOracles
    ) external onlyOwner {
        goldUsdPriceFeed = AggregatorV3Interface(_goldFeed);
        nativeUsdPriceFeed = AggregatorV3Interface(_nativeFeed);
        if (_fallbackNativeUSD8 > 0) {
            fallbackNativePriceUSD8 = _fallbackNativeUSD8;
        }
        useLiveOracles = _useOracles;
    }

    function forceRefreshAllMetadata() external onlyOwner {
        emit BatchMetadataUpdate(chainStartTokenId, _nextTokenId() - 1);
    }

    function getLiveSyncTelemetry() external view returns (
        uint256 chainId,
        uint256 chainMinted,
        uint256 chainRemaining,
        uint256 nextTokenIdToMint,
        uint256 activePhase,
        uint256 currentNativePrice,
        uint256 currentGoldAdjustedUSD8,
        uint256 liveGoldPriceUSD8,
        uint256 timestamp
    ) {
        uint256 minted = totalSupply();
        uint256 nextId = _nextTokenId();
        uint256 phase = getEffectiveGlobalPhase(nextId);
        return (
            block.chainid,
            minted,
            maxSupply > minted ? maxSupply - minted : 0,
            nextId,
            phase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(phase),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    function verifyAuthenticity() external view returns (
        string memory creator,
        string memory repository,
        bytes32 provenanceHash,
        address royaltyRecipient,
        address treasuryRecipient
    ) {
        return (
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            walletOne,
            walletTwo
        );
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");
        _mint(to, quantity);
    }

    function setMaxSupply(uint256 _newMaxSupply) external onlyOwner {
        require(_newMaxSupply >= totalSupply(), "Cannot be less than minted");
        maxSupply = _newMaxSupply;
        chainEndTokenId = chainStartTokenId + _newMaxSupply - 1;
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

    function updateAllPrices(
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
        emit BatchMetadataUpdate(chainStartTokenId, _nextTokenId() - 1);
    }

    function setContractURI(string memory _newContractURI) external onlyOwner {
        contractMetadataURI = _newContractURI;
    }

    function toggleMintActive() external onlyOwner {
        isMintActive = !isMintActive;
        emit MintingStatusChanged(isMintActive, block.timestamp);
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
