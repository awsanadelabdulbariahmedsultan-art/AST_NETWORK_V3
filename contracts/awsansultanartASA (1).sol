// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "https://github.com/chiru-labs/ERC721A/blob/v4.3.0/contracts/ERC721A.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/access/Ownable.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/token/common/ERC2981.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/utils/Strings.sol";

/**
 * @title Chainlink AggregatorV3 Interface for Real-Time Gold (XAU/USD) & Native/USD Feeds
 */
interface IAggregatorV3 {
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
 * @title AWSAN SULTAN ART (ASA) - Sovereign Multi-Chain Gold-Synced Contract (v14)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Features:
 *      - Strict EIP-55 Checksummed Addresses (100% Compatible with Solidity 0.8.28 - 0.8.34+ in Remix)
 *      - Immediate Public & Marketplace Sale Activation Upon Deployment (isMintActive = true)
 *      - Live Synchronized Gold-Pegged Pricing (XAU/USD) Across All 5 Phases
 *      - Dedicated Sequential Token ID Ranges Per Network (#0 to #44,999 across 12 Chains)
 *      - Instant Zero-Fee Allocation of 2,000 NFTs Upon Deployment + Range & Single ID Allocation Functions
 *      - ERC-721A Gas-Optimized Batch Minting + ERC-2981 Dynamic Sliding-Scale Royalties (5.0% -> 1.0%)
 *      - ERC-4906 Real-Time Cross-Chain Metadata & Price Refresh Events
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // --- Official Provenance & Global Constants ---
    string public constant CREATOR_LEGAL_NAME = "ENG. AWSAN ADEL ABDULBARI AHMED SULTAN";
    string public constant OFFICIAL_REPOSITORY = "https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT";
    uint256 public constant GLOBAL_MAX_SUPPLY = 45000;
    uint256 public constant RESERVED_SUPPLY_PER_CHAIN = 2000;
    uint256 public constant ICONIC_TOKEN_0_USD = 100000; // $100,000 Reference Valuation for Token #0

    // --- Full Unabbreviated EIP-55 Checksummed Wallet Addresses ---
    address public walletOne = 0xB33c8E9024E4C965271248599D1632Fa345E5083;
    address public walletTwo = 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf;

    // --- Network-Specific Token ID Range & Supply ---
    uint256 public chainStartTokenId;
    uint256 public chainEndTokenId;
    uint256 public maxSupply;
    uint256 public globalOffsetMinted = 0;
    uint256 public maxPerWallet = 20;

    // --- Immediate Sale Activation Upon Deployment ---
    bool public isMintActive = true;
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0;

    // --- Real-Time Gold (XAU/USD) & Native/USD Oracle Sync ---
    address public goldUsdFeed;
    address public nativeUsdFeed;
    bool public useLiveGoldOracle = true;
    uint256 public constant BASELINE_GOLD_USD8 = 377500000000; // $3,775.00 / oz (8 decimals)
    uint256 public liveGoldPriceUSD8 = 377500000000;
    uint256 public lastGoldSyncTimestamp;

    // --- 5-Phase Base Pricing (Native Wei & Base USD) ---
    uint256 public phase0Price; // Base $1
    uint256 public phase1Price; // Base $20
    uint256 public phase2Price; // Base $60
    uint256 public phase3Price; // Base $120
    uint256 public phase4Price; // Base $1,000

    uint256[5] public phaseBaseUSDValues = [1, 20, 60, 120, 1000];

    // --- Marketplace Designation & Allocation Tracking ---
    mapping(uint256 => bool) public isMarketplaceDesignated;
    uint256 public marketplaceDesignatedCount;

    // --- Provenance & IPFS Anchors ---
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- ERC-4906 & Real-Time Sync Events ---
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
    event MintingStatusChanged(bool isActive, uint256 timestamp);
    event GoldPriceSynced(uint256 newGoldPriceUSD8, uint256 baselineGoldUSD8, uint256 timestamp);
    event RangeAllocatedToWallet(address indexed wallet, uint256 fromTokenId, uint256 toTokenId, uint256 count);
    event SingleTokenAllocated(address indexed wallet, uint256 indexed tokenId);
    event MarketplaceRangeDesignated(uint256 fromTokenId, uint256 toTokenId, bool designated);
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
        uint256 goldPriceUSD8,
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

        // Configure Network-Specific Token Range, Max Supply, Oracles & Pricing
        uint256 cid = block.chainid;
        if (cid == 8453) {
            // Base Mainnet (#0 to #5,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 0;
            chainEndTokenId = 5999;
            maxSupply = 6000;
            goldUsdFeed = 0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70;
            nativeUsdFeed = 0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70;
            useLiveGoldOracle = false;
            _setEthPrices();
        } else if (cid == 56) {
            // BNB Smart Chain (#6,000 to #11,999) | Gas Currency: BNB | Remix Gas Limit: 1,600,000
            chainStartTokenId = 6000;
            chainEndTokenId = 11999;
            maxSupply = 6000;
            goldUsdFeed = 0x86896fEB19D8A607c3b11f2aF50A0f239Bd71CD0;
            nativeUsdFeed = 0x0567F2323251f0Aab15c8dFb1967E4e8A7D42aeE;
            phase0Price = 1790670606142000;
            phase1Price = 35813412122839996;
            phase2Price = 107440236368520000;
            phase3Price = 214880472737040000;
            phase4Price = 1790670606142000128;
        } else if (cid == 137) {
            // Polygon Mainnet (#12,000 to #16,999) | Gas Currency: POL | Remix Gas Limit: 1,600,000
            chainStartTokenId = 12000;
            chainEndTokenId = 16999;
            maxSupply = 5000;
            goldUsdFeed = 0x0C466540B2ee1a31b441671eac0ca886e051E410;
            nativeUsdFeed = 0xAB594600376Ec9fD91F8e885dADF0CE036862dE0;
            phase0Price = 13315579227696404480;
            phase1Price = 266311584553928065024;
            phase2Price = 798934753661784293376;
            phase3Price = 1597869507323568586752;
            phase4Price = 13315579227696403578880;
        } else if (cid == 2026) {
            // AIDB Sovereign Chain (#17,000 to #21,999) | Gas Currency: AIDB | Remix Gas Limit: 1,600,000
            chainStartTokenId = 17000;
            chainEndTokenId = 21999;
            maxSupply = 5000;
            useLiveGoldOracle = false;
            phase0Price = 1 ether;
            phase1Price = 20 ether;
            phase2Price = 60 ether;
            phase3Price = 120 ether;
            phase4Price = 1000 ether;
        } else if (cid == 4663) {
            // Robinhood Chain (#22,000 to #25,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 22000;
            chainEndTokenId = 25999;
            maxSupply = 4000;
            useLiveGoldOracle = false;
            _setEthPrices();
        } else if (cid == 43114) {
            // Avalanche C-Chain (#26,000 to #28,999) | Gas Currency: AVAX | Remix Gas Limit: 1,600,000
            chainStartTokenId = 26000;
            chainEndTokenId = 28999;
            maxSupply = 3000;
            goldUsdFeed = 0x1F41EF93deCe88957502f28a28f1854C61b2F5e2;
            nativeUsdFeed = 0x0A77230d17318075983913bC2145DB16C7366156;
            phase0Price = 153846153846153856;
            phase1Price = 3076923076923077120;
            phase2Price = 9230769230769229824;
            phase3Price = 18461538461538459648;
            phase4Price = 153846153846153838592;
        } else if (cid == 1) {
            // Ethereum Mainnet (#29,000 to #31,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 29000;
            chainEndTokenId = 31999;
            maxSupply = 3000;
            goldUsdFeed = 0x214eD9Da11D2fbe465a6fc601a91E62EbEc1a0D6;
            nativeUsdFeed = 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419;
            _setEthPrices();
        } else if (cid == 42161) {
            // Arbitrum One (#32,000 to #34,999) | Gas Currency: ETH | Remix Gas Limit: 2,200,000
            chainStartTokenId = 32000;
            chainEndTokenId = 34999;
            maxSupply = 3000;
            goldUsdFeed = 0x1F954Dc24a49708C26E0C1777f16750B5C6d5a2c;
            nativeUsdFeed = 0x639Fe6ab55C921f74e7fac1ee960C0B6293ba612;
            _setEthPrices();
        } else if (cid == 10) {
            // OP Mainnet (#35,000 to #37,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 35000;
            chainEndTokenId = 37999;
            maxSupply = 3000;
            goldUsdFeed = 0x4509F5C6F50261209500b13954325067847e4d3a;
            nativeUsdFeed = 0x13e3Ee699D1909E989722E753853AE30b17e08c5;
            _setEthPrices();
        } else if (cid == 59144) {
            // Linea Mainnet (#38,000 to #40,499) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 38000;
            chainEndTokenId = 40499;
            maxSupply = 2500;
            useLiveGoldOracle = false;
            _setEthPrices();
        } else if (cid == 534352) {
            // Scroll Mainnet (#40,500 to #42,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 40500;
            chainEndTokenId = 42999;
            maxSupply = 2500;
            useLiveGoldOracle = false;
            _setEthPrices();
        } else if (cid == 81457) {
            // Blast Mainnet (#43,000 to #44,999) | Gas Currency: ETH | Remix Gas Limit: 1,600,000
            chainStartTokenId = 43000;
            chainEndTokenId = 44999;
            maxSupply = 2000;
            useLiveGoldOracle = false;
            _setEthPrices();
        } else {
            // Default Fallback Network
            chainStartTokenId = 0;
            chainEndTokenId = 2999;
            maxSupply = 3000;
            useLiveGoldOracle = false;
            _setEthPrices();
        }

        globalOffsetMinted = chainStartTokenId;

        // 1. Instant Zero-Fee Allocation of 1,000 NFTs to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);

        // 2. Instant Zero-Fee Allocation of 1,000 NFTs to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);

        // 3. Configure Default Royalty (5.0% base, dynamically scaled down to 1.0% on high-value sales)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        // 4. Emit Provenance, Immediate Sale Activation & Initial Metadata Refresh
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
    }

    // --- Real-Time Gold (XAU/USD) Oracle & Synchronized Price Calculation ---
    function getLatestGoldPriceUSD8() public view returns (uint256) {
        if (useLiveGoldOracle && goldUsdFeed != address(0)) {
            try IAggregatorV3(goldUsdFeed).latestRoundData() returns (
                uint80,
                int256 answer,
                uint256,
                uint256,
                uint80
            ) {
                if (answer > 0) {
                    return uint256(answer);
                }
            } catch {}
        }
        return liveGoldPriceUSD8;
    }

    function getGoldAdjustedPhaseUSD8(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 currentGold = getLatestGoldPriceUSD8();
        uint256 baseUSD8 = phaseBaseUSDValues[phase] * 1e8;
        return (baseUSD8 * currentGold) / BASELINE_GOLD_USD8;
    }

    function getPhaseForGlobalTokenId(uint256 globalTokenId) public view returns (uint256) {
        uint256 computedPhase;
        if (globalTokenId < 11250) {
            computedPhase = 0; // #0 to #11,249 -> Base $1 (Gold-Synced)
        } else if (globalTokenId < 27000) {
            computedPhase = 1; // #11,250 to #26,999 -> Base $20 (Gold-Synced)
        } else if (globalTokenId < 38250) {
            computedPhase = 2; // #27,000 to #38,249 -> Base $60 (Gold-Synced)
        } else if (globalTokenId < 42750) {
            computedPhase = 3; // #38,250 to #42,749 -> Base $120 (Gold-Synced)
        } else {
            computedPhase = 4; // #42,750 to #44,999 -> Base $1,000 VIP (Gold-Synced)
        }
        return computedPhase > globalSyncedPhase ? computedPhase : globalSyncedPhase;
    }

    function getBaseNativePriceForPhase(uint256 phase) public view returns (uint256) {
        if (phase == 0) return phase0Price;
        if (phase == 1) return phase1Price;
        if (phase == 2) return phase2Price;
        if (phase == 3) return phase3Price;
        return phase4Price;
    }

    function getPriceForToken(uint256 globalTokenId) public view returns (uint256) {
        uint256 activePhase = getPhaseForGlobalTokenId(globalTokenId);
        uint256 baseNative = getBaseNativePriceForPhase(activePhase);
        uint256 currentGold = getLatestGoldPriceUSD8();
        return (baseNative * currentGold) / BASELINE_GOLD_USD8;
    }

    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 nextTokenId = _nextTokenId();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForToken(nextTokenId + i);
        }
        return totalCost;
    }

    // --- Direct Allocation Functions (Range & Single/List IDs After Deployment) ---
    function allocateRangeToWallet(
        address toWallet,
        uint256 fromTokenId,
        uint256 toTokenId
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of network range");
        require(toTokenId >= fromTokenId, "Invalid range");
        require(fromTokenId == _nextTokenId(), "Must start at next sequential token ID");

        uint256 count = (toTokenId - fromTokenId) + 1;
        require(totalSupply() + count <= maxSupply, "Exceeds network max supply");

        _mint(toWallet, count);
        emit RangeAllocatedToWallet(toWallet, fromTokenId, toTokenId, count);
        emit BatchMetadataUpdate(fromTokenId, toTokenId);
    }

    function allocateSingleOrListToWallet(
        address toWallet,
        uint256[] calldata tokenIds
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        require(tokenIds.length > 0, "Empty token ID list");

        for (uint256 i = 0; i < tokenIds.length; i++) {
            uint256 tid = tokenIds[i];
            require(tid >= chainStartTokenId && tid <= chainEndTokenId, "Token ID out of network range");
            require(tid == _nextTokenId(), "Token ID must match next sequential ID");
            require(totalSupply() + 1 <= maxSupply, "Exceeds network max supply");

            _mint(toWallet, 1);
            emit SingleTokenAllocated(toWallet, tid);
        }
    }

    // --- Marketplace Designation & Per-Token Details ---
    function designateMarketplaceRange(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool designated
    ) external onlyOwner {
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of network range");
        require(toTokenId >= fromTokenId, "Invalid range");

        for (uint256 tid = fromTokenId; tid <= toTokenId; tid++) {
            if (isMarketplaceDesignated[tid] != designated) {
                isMarketplaceDesignated[tid] = designated;
                if (designated) {
                    marketplaceDesignatedCount++;
                } else {
                    marketplaceDesignatedCount--;
                }
            }
        }
        emit MarketplaceRangeDesignated(fromTokenId, toTokenId, designated);
    }

    function getTokenDetailsAndPrice(uint256 tokenId) external view returns (
        bool isMinted,
        bool isForMarketplace,
        uint256 phase,
        uint256 goldAdjustedUSD8,
        uint256 nativePriceWei
    ) {
        require(tokenId >= chainStartTokenId && tokenId <= chainEndTokenId, "Token ID not on this network");
        isMinted = _exists(tokenId);
        isForMarketplace = isMarketplaceDesignated[tokenId];
        phase = getPhaseForGlobalTokenId(tokenId);
        goldAdjustedUSD8 = getGoldAdjustedPhaseUSD8(phase);
        nativePriceWei = getPriceForToken(tokenId);
    }

    // --- Public & Marketplace Mint (Open Immediately Upon Deployment) ---
    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");

        uint256 startId = _nextTokenId();
        uint256 prevPhase = getPhaseForGlobalTokenId(startId);
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 nextId = _nextTokenId();
        uint256 newPhase = getPhaseForGlobalTokenId(nextId);
        if (newPhase > globalSyncedPhase) {
            globalSyncedPhase = newPhase;
        }
        if (newPhase > prevPhase) {
            emit BatchMetadataUpdate(chainStartTokenId, nextId - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            nextId,
            newPhase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(newPhase),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    // --- Cross-Chain Gold Price & Phase Synchronization ---
    function syncLiveGoldPrice(uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGoldPriceUSD8 > 0, "Invalid gold price");
        liveGoldPriceUSD8 = _newGoldPriceUSD8;
        lastGoldSyncTimestamp = block.timestamp;

        emit GoldPriceSynced(_newGoldPriceUSD8, BASELINE_GOLD_USD8, block.timestamp);
        if (totalSupply() > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, _nextTokenId() - 1);
        }
    }

    function syncGlobalPriceTier(
        uint256 _newGlobalPhase,
        uint256 _updatedGoldPriceUSD8
    ) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        if (_updatedGoldPriceUSD8 > 0) {
            liveGoldPriceUSD8 = _updatedGoldPriceUSD8;
            lastGoldSyncTimestamp = block.timestamp;
        }

        uint256 nextId = _nextTokenId();
        if (totalSupply() > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, nextId - 1);
        }
        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            nextId,
            _newGlobalPhase,
            getPriceForToken(nextId),
            getGoldAdjustedPhaseUSD8(_newGlobalPhase),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    function setOracleFeeds(
        address _goldUsdFeed,
        address _nativeUsdFeed,
        bool _useLiveOracle
    ) external onlyOwner {
        goldUsdFeed = _goldUsdFeed;
        nativeUsdFeed = _nativeUsdFeed;
        useLiveGoldOracle = _useLiveOracle;
    }

    // --- Dynamic Sliding-Scale Royalties (ERC-2981: 5.0% -> 1.0%) ---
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

    // --- Telemetry & Network Info Views ---
    function getChainDeploymentAndGasInfo() external view returns (
        uint256 chainId,
        uint256 startTokenId,
        uint256 endTokenId,
        uint256 networkMaxSupply,
        uint256 mintedOnChain,
        uint256 remainingOnChain,
        uint256 nextAvailableTokenId,
        uint256 currentGoldUSD8,
        bool saleOpen
    ) {
        uint256 minted = totalSupply();
        return (
            block.chainid,
            chainStartTokenId,
            chainEndTokenId,
            maxSupply,
            minted,
            maxSupply > minted ? maxSupply - minted : 0,
            _nextTokenId(),
            getLatestGoldPriceUSD8(),
            isMintActive
        );
    }

    function getChainPhaseSchedule() external view returns (
        uint256 startTokenId,
        uint256 endTokenId,
        uint256 startPhase,
        uint256 endPhase,
        uint256 startTokenNativePrice,
        uint256 endTokenNativePrice
    ) {
        return (
            chainStartTokenId,
            chainEndTokenId,
            getPhaseForGlobalTokenId(chainStartTokenId),
            getPhaseForGlobalTokenId(chainEndTokenId),
            getPriceForToken(chainStartTokenId),
            getPriceForToken(chainEndTokenId)
        );
    }

    function getTokenLiveValuationUSD8(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Nonexistent token");
        if (tokenId == 0) {
            return ICONIC_TOKEN_0_USD * 1e8;
        }
        uint256 phase = getPhaseForGlobalTokenId(tokenId);
        return getGoldAdjustedPhaseUSD8(phase);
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

    // --- Standard Admin Controls ---
    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");
        _mint(to, quantity);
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
        if (totalSupply() > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, _nextTokenId() - 1);
        }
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
