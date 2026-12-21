// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "https://github.com/chiru-labs/ERC721A/blob/v4.3.0/contracts/ERC721A.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/access/Ownable.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/token/common/ERC2981.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.1.0/contracts/utils/Strings.sol";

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
 * @title AWSAN SULTAN ART (ASA) - Sovereign Multi-Chain Contract (v14 - Latest Compiler ^0.8.28)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Fully Ready for Remix IDE Direct Compilation (Solidity ^0.8.28 / OpenZeppelin v5.1.0 / ERC721A v4.3.0):
 *      1. Instant Public & Marketplace Sale Active Upon Deployment (`isMintActive = true`).
 *      2. Real-Time Synchronized Gold-Pegged Pricing (Chainlink XAU/USD + Cross-Chain Sync).
 *      3. Dedicated Non-Overlapping Token ID Ranges Across All 12 Networks (#0 to #44,999).
 *      4. Instant 2,000 NFTs Allocation on Deploy + Range & Single-ID Allocation Functions.
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // --- Official Provenance & Global Constants ---
    string public constant CREATOR_LEGAL_NAME = "ENG. AWSAN ADEL ABDULBARI AHMED SULTAN";
    string public constant OFFICIAL_REPOSITORY = "https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT";
    uint256 public constant GLOBAL_MAX_SUPPLY = 45000;
    uint256 public constant RESERVED_SUPPLY_PER_CHAIN = 2000;
    uint256 public constant ICONIC_TOKEN_0_USD = 100000; // $100,000 Reference Valuation for Token #0

    // --- Full Unabbreviated Wallet Addresses ---
    address public walletOne = 0xB33c8E9024E4C965271248599D1632Fa345E5083;
    address public walletTwo = 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf;

    // --- Network-Specific Sequential Token ID Range & Supply ---
    string public networkName;
    string public nativeGasCurrency;
    uint256 public recommendedRemixGasLimit;
    uint256 public chainStartTokenId;
    uint256 public chainEndTokenId;
    uint256 public maxSupply;
    uint256 public maxPerWallet = 20;
    bool public isMintActive = true; // Auto-opened immediately upon deployment for all platforms
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0;

    // --- Marketplace Designation Mapping ---
    mapping(uint256 => bool) public isMarketplaceToken;

    // --- Live Gold Price (XAU/USD) & Native Token Price Feed Integration ---
    address public goldUsdFeed;   // Chainlink XAU/USD (8 decimals)
    address public nativeUsdFeed; // Chainlink Native/USD (8 decimals)
    uint256 public constant BASE_GOLD_PRICE_USD8 = 377500000000; // $3,775.00/oz baseline
    uint256 public syncedGoldPriceUSD8 = 377500000000;           // Live synced gold price
    uint256 public lastGoldSyncTimestamp;

    // --- 5-Phase Base Pricing (Native Wei) & Base USD Reference Values ---
    uint256 public phase0BasePrice; // $1 baseline (adjusted live by Gold XAU/USD)
    uint256 public phase1BasePrice; // $20 baseline
    uint256 public phase2BasePrice; // $60 baseline
    uint256 public phase3BasePrice; // $120 baseline
    uint256 public phase4BasePrice; // $1,000 baseline

    uint256[5] public phaseBaseUSDValues = [1, 20, 60, 120, 1000];

    // --- Provenance & IPFS Anchors ---
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- Events ---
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
    event RangeAllocatedToWallet(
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
    event LiveGoldPriceSynced(
        uint256 indexed chainId,
        uint256 newGoldPriceUSD8,
        uint256 timestamp
    );
    event CrossChainSyncPulse(
        uint256 indexed chainId,
        uint256 currentNextTokenId,
        uint256 activePhase,
        uint256 currentNativePrice,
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

        // Configure Network-Specific Token Range, Gas Currency, Remix Gas Limit & Chainlink Feeds
        uint256 cid = block.chainid;
        if (cid == 8453) {
            networkName = "Base Mainnet";
            nativeGasCurrency = "ETH (Base)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 0;
            chainEndTokenId = 5999;
            maxSupply = 6000;
            goldUsdFeed = 0x4C80E241101219967262A720944625A132F65F8A;
            nativeUsdFeed = 0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70;
            _setEthPrices();
        } else if (cid == 56) {
            networkName = "BNB Smart Chain";
            nativeGasCurrency = "BNB (BEP-20)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 6000;
            chainEndTokenId = 11999;
            maxSupply = 6000;
            goldUsdFeed = 0x86896fEB19D8A607c3b11f2aF50A0f239Bd71CD0;
            nativeUsdFeed = 0x0567F2323251f0Aab15c8dFb1967E4e8A7D42aeE;
            phase0BasePrice = 1790670606142000;
            phase1BasePrice = 35813412122839996;
            phase2BasePrice = 107440236368520000;
            phase3BasePrice = 214880472737040000;
            phase4BasePrice = 1790670606142000128;
        } else if (cid == 137) {
            networkName = "Polygon Mainnet";
            nativeGasCurrency = "POL (MATIC)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 12000;
            chainEndTokenId = 16999;
            maxSupply = 5000;
            goldUsdFeed = 0x0C466540B2ee1a31b441671eac0ca886e051E410;
            nativeUsdFeed = 0xAB594600376Ec9fD91F8e885dADF0CE036862dE0;
            phase0BasePrice = 13315579227696404480;
            phase1BasePrice = 266311584553928065024;
            phase2BasePrice = 798934753661784293376;
            phase3BasePrice = 1597869507323568586752;
            phase4BasePrice = 13315579227696403578880;
        } else if (cid == 2026) {
            networkName = "AIDB Sovereign Chain";
            nativeGasCurrency = "AIDB";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 17000;
            chainEndTokenId = 21999;
            maxSupply = 5000;
            phase0BasePrice = 1 ether;
            phase1BasePrice = 20 ether;
            phase2BasePrice = 60 ether;
            phase3BasePrice = 120 ether;
            phase4BasePrice = 1000 ether;
        } else if (cid == 4663) {
            networkName = "Robinhood Chain";
            nativeGasCurrency = "ETH (Robinhood)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 22000;
            chainEndTokenId = 25999;
            maxSupply = 4000;
            _setEthPrices();
        } else if (cid == 43114) {
            networkName = "Avalanche C-Chain";
            nativeGasCurrency = "AVAX (C-Chain)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 26000;
            chainEndTokenId = 28999;
            maxSupply = 3000;
            goldUsdFeed = 0x1F41Ef93dE8336F23A1C9301297954B02B48453B;
            nativeUsdFeed = 0x0A77230d17318075983913bC2145DB16C7366156;
            phase0BasePrice = 153846153846153856;
            phase1BasePrice = 3076923076923077120;
            phase2BasePrice = 9230769230769229824;
            phase3BasePrice = 18461538461538459648;
            phase4BasePrice = 153846153846153838592;
        } else if (cid == 1) {
            networkName = "Ethereum Mainnet";
            nativeGasCurrency = "ETH (ERC-20)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 29000;
            chainEndTokenId = 31999;
            maxSupply = 3000;
            goldUsdFeed = 0x214eD9Da11D2fbe465a6fc601a91E62EbEc1a0D6;
            nativeUsdFeed = 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419;
            _setEthPrices();
        } else if (cid == 42161) {
            networkName = "Arbitrum One";
            nativeGasCurrency = "ETH (Arbitrum)";
            recommendedRemixGasLimit = 2100000;
            chainStartTokenId = 32000;
            chainEndTokenId = 34999;
            maxSupply = 3000;
            goldUsdFeed = 0x1F954Dc24a49708C26E0C1777f16750B5C6d5a2c;
            nativeUsdFeed = 0x639Fe6ab55C921f74e7fac1ee960C0B6293ba612;
            _setEthPrices();
        } else if (cid == 10) {
            networkName = "OP Mainnet (Optimism)";
            nativeGasCurrency = "ETH (Optimism)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 35000;
            chainEndTokenId = 37999;
            maxSupply = 3000;
            goldUsdFeed = 0xC606651C82797538C3028E4601715064C090C336;
            nativeUsdFeed = 0x13e3Ee699D1909E989722E753853AE30b17e08c5;
            _setEthPrices();
        } else if (cid == 59144) {
            networkName = "Linea Mainnet";
            nativeGasCurrency = "ETH (Linea)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 38000;
            chainEndTokenId = 40499;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 534352) {
            networkName = "Scroll Mainnet";
            nativeGasCurrency = "ETH (Scroll)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 40500;
            chainEndTokenId = 42999;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 81457) {
            networkName = "Blast Mainnet";
            nativeGasCurrency = "ETH (Blast)";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 43000;
            chainEndTokenId = 44999;
            maxSupply = 2000;
            _setEthPrices();
        } else {
            networkName = "Custom EVM Network";
            nativeGasCurrency = "ETH / Native Token";
            recommendedRemixGasLimit = 1550000;
            chainStartTokenId = 0;
            chainEndTokenId = 2999;
            maxSupply = 3000;
            _setEthPrices();
        }

        // Instant Zero-Fee Allocation of 1,000 NFTs to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);

        // Instant Zero-Fee Allocation of 1,000 NFTs to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);

        // Default Royalty (5.0% base, dynamically scaled down to 1.0% on high-value sales)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        globalSyncedPhase = getPhaseForGlobalTokenId(chainStartTokenId + 2000);

        emit OfficialProvenanceRegistered(
            msg.sender,
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            block.timestamp
        );
        emit RangeAllocatedToWallet(
            0xB33c8E9024E4C965271248599D1632Fa345E5083,
            chainStartTokenId,
            chainStartTokenId + 999,
            1000
        );
        emit RangeAllocatedToWallet(
            0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf,
            chainStartTokenId + 1000,
            chainStartTokenId + 1999,
            1000
        );
        emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + 1999);
        emit MintingStatusChanged(true, block.timestamp);
    }

    // --- Start Token ID at the Network's Assigned Block Start ---
    function _startTokenId() internal view virtual override returns (uint256) {
        return chainStartTokenId;
    }

    function _setEthPrices() internal {
        phase0BasePrice = 600236493178312;
        phase1BasePrice = 12004729863566244;
        phase2BasePrice = 36014189590698736;
        phase3BasePrice = 72028379181397472;
        phase4BasePrice = 600236493178312320;
    }

    // --- Real-Time Gold Price Oracle & Synchronized Valuation ---
    function getLatestGoldPriceUSD8() public view returns (uint256) {
        if (goldUsdFeed != address(0)) {
            try AggregatorV3Interface(goldUsdFeed).latestRoundData() returns (
                uint80,
                int256 answer,
                uint256,
                uint256 updatedAt,
                uint80
            ) {
                if (answer > 0 && updatedAt > 0) {
                    return uint256(answer);
                }
            } catch {}
        }
        return syncedGoldPriceUSD8;
    }

    function getLatestNativePriceUSD8() public view returns (uint256) {
        if (nativeUsdFeed != address(0)) {
            try AggregatorV3Interface(nativeUsdFeed).latestRoundData() returns (
                uint80,
                int256 answer,
                uint256,
                uint256 updatedAt,
                uint80
            ) {
                if (answer > 0 && updatedAt > 0) {
                    return uint256(answer);
                }
            } catch {}
        }
        return 0;
    }

    function getGoldAdjustedPhaseUSD8(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 currentGold = getLatestGoldPriceUSD8();
        uint256 baseUSD8 = phaseBaseUSDValues[phase] * 1e8;
        return (baseUSD8 * currentGold) / BASE_GOLD_PRICE_USD8;
    }

    function syncLiveGoldPrice(uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGoldPriceUSD8 > 0, "Invalid gold price");
        syncedGoldPriceUSD8 = _newGoldPriceUSD8;
        lastGoldSyncTimestamp = block.timestamp;

        uint256 minted = totalSupply();
        if (minted > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + minted - 1);
        }
        emit LiveGoldPriceSynced(block.chainid, _newGoldPriceUSD8, block.timestamp);
    }

    function setPriceFeeds(address _goldUsdFeed, address _nativeUsdFeed) external onlyOwner {
        goldUsdFeed = _goldUsdFeed;
        nativeUsdFeed = _nativeUsdFeed;
    }

    // --- Post-Deployment Allocation Functions (Range & Single/List IDs) ---
    function allocateRangeToWallet(
        address toWallet,
        uint256 fromTokenId,
        uint256 toTokenId
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        require(toTokenId >= fromTokenId, "Invalid token range");
        require(fromTokenId == _nextTokenId(), "Must match next sequential tokenId on chain");
        uint256 quantity = (toTokenId - fromTokenId) + 1;
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");

        _mint(toWallet, quantity);
        emit RangeAllocatedToWallet(toWallet, fromTokenId, toTokenId, quantity);
        emit BatchMetadataUpdate(fromTokenId, toTokenId);
    }

    function allocateSingleOrListToWallet(
        address toWallet,
        uint256[] calldata tokenIds
    ) external onlyOwner {
        require(toWallet != address(0), "Invalid wallet address");
        uint256 len = tokenIds.length;
        require(len > 0, "Empty tokenIds list");
        require(totalSupply() + len <= maxSupply, "Exceeds network max supply");

        for (uint256 i = 0; i < len; i++) {
            require(tokenIds[i] == _nextTokenId(), "Token ID must match next sequential ID");
            _mint(toWallet, 1);
        }
        emit BatchMetadataUpdate(tokenIds[0], tokenIds[len - 1]);
    }

    // --- Designate Specific Ranges for Marketplace Buyers ---
    function designateMarketplaceRange(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool _isMarketplace
    ) external onlyOwner {
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Out of network token range");
        require(toTokenId >= fromTokenId, "Invalid range");

        for (uint256 id = fromTokenId; id <= toTokenId; id++) {
            isMarketplaceToken[id] = _isMarketplace;
        }
        emit MarketplaceRangeDesignated(fromTokenId, toTokenId, _isMarketplace);
    }

    // --- Global Phase & Gold-Pegged Price Per Token ID ---
    function getPhaseForGlobalTokenId(uint256 globalTokenId) public view returns (uint256) {
        uint256 computedPhase;
        if (globalTokenId < 11250) {
            computedPhase = 0; // #0 to #11,249 -> $1 Gold-Pegged
        } else if (globalTokenId < 27000) {
            computedPhase = 1; // #11,250 to #26,999 -> $20 Gold-Pegged
        } else if (globalTokenId < 38250) {
            computedPhase = 2; // #27,000 to #38,249 -> $60 Gold-Pegged
        } else if (globalTokenId < 42750) {
            computedPhase = 3; // #38,250 to #42,749 -> $120 Gold-Pegged
        } else {
            computedPhase = 4; // #42,750 to #44,999 -> $1,000 VIP Gold-Pegged
        }
        return computedPhase > globalSyncedPhase ? computedPhase : globalSyncedPhase;
    }

    function getGoldAdjustedNativePhasePrice(uint256 phase) public view returns (uint256) {
        uint256 liveNativeUSD8 = getLatestNativePriceUSD8();
        uint256 targetUSD8 = getGoldAdjustedPhaseUSD8(phase);

        if (liveNativeUSD8 > 0) {
            return (targetUSD8 * 1e18) / liveNativeUSD8;
        }

        uint256 currentGold = getLatestGoldPriceUSD8();
        uint256 baseNative;
        if (phase == 0) baseNative = phase0BasePrice;
        else if (phase == 1) baseNative = phase1BasePrice;
        else if (phase == 2) baseNative = phase2BasePrice;
        else if (phase == 3) baseNative = phase3BasePrice;
        else baseNative = phase4BasePrice;

        return (baseNative * currentGold) / BASE_GOLD_PRICE_USD8;
    }

    function getPriceForTokenId(uint256 tokenId) public view returns (uint256) {
        require(tokenId >= chainStartTokenId && tokenId <= chainEndTokenId, "Token ID not in this network range");
        uint256 phase = getPhaseForGlobalTokenId(tokenId);
        return getGoldAdjustedNativePhasePrice(phase);
    }

    function getTokenDetailsAndPrice(uint256 tokenId) external view returns (
        uint256 id,
        bool isMinted,
        bool designatedForMarketplace,
        uint256 phase,
        uint256 goldAdjustedPriceUSD8,
        uint256 goldAdjustedPriceNativeWei,
        uint256 liveGoldOunceUSD8
    ) {
        require(tokenId >= chainStartTokenId && tokenId <= chainEndTokenId, "Token ID not in this network range");
        uint256 p = getPhaseForGlobalTokenId(tokenId);
        return (
            tokenId,
            _exists(tokenId),
            isMarketplaceToken[tokenId],
            p,
            getGoldAdjustedPhaseUSD8(p),
            getGoldAdjustedNativePhasePrice(p),
            getLatestGoldPriceUSD8()
        );
    }

    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 nextId = _nextTokenId();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForTokenId(nextId + i);
        }
        return totalCost;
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
            bps = 100; // 1.0%
        }
        return (walletOne, (salePrice * bps) / 10000);
    }

    // --- Public Mint with Gold-Pegged Pricing & Instant Treasury Forwarding ---
    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");

        uint256 startMintId = _nextTokenId();
        uint256 prevPhase = getPhaseForGlobalTokenId(startMintId);
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 currentNextId = _nextTokenId();
        uint256 newPhase = currentNextId <= chainEndTokenId
            ? getPhaseForGlobalTokenId(currentNextId)
            : getPhaseForGlobalTokenId(chainEndTokenId);

        if (newPhase > globalSyncedPhase) {
            globalSyncedPhase = newPhase;
        }
        if (newPhase > prevPhase) {
            emit BatchMetadataUpdate(chainStartTokenId, currentNextId - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            currentNextId,
            newPhase,
            currentNextId <= chainEndTokenId ? getPriceForTokenId(currentNextId) : 0,
            getLatestGoldPriceUSD8(),
            block.timestamp
        );
    }

    // --- Deployment Guide & Live Telemetry Helper ---
    function getChainDeploymentAndGasInfo() external view returns (
        string memory chainName,
        uint256 chainId,
        string memory metaMaskGasCurrency,
        uint256 remixGasLimit,
        uint256 startTokenId,
        uint256 endTokenId,
        uint256 networkMaxSupply,
        uint256 liveGoldOunceUSD8,
        bool saleOpenNow
    ) {
        return (
            networkName,
            block.chainid,
            nativeGasCurrency,
            recommendedRemixGasLimit,
            chainStartTokenId,
            chainEndTokenId,
            maxSupply,
            getLatestGoldPriceUSD8(),
            isMintActive
        );
    }

    function syncGlobalPriceTier(uint256 _newGlobalPhase, uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        if (_newGoldPriceUSD8 > 0) {
            syncedGoldPriceUSD8 = _newGoldPriceUSD8;
            lastGoldSyncTimestamp = block.timestamp;
        }

        uint256 minted = totalSupply();
        if (minted > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + minted - 1);
        }
        emit CrossChainSyncPulse(
            block.chainid,
            _nextTokenId(),
            _newGlobalPhase,
            _nextTokenId() <= chainEndTokenId ? getPriceForTokenId(_nextTokenId()) : 0,
            getLatestGoldPriceUSD8(),
            block.timestamp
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
        phase0BasePrice = _p0;
        phase1BasePrice = _p1;
        phase2BasePrice = _p2;
        phase3BasePrice = _p3;
        phase4BasePrice = _p4;
    }

    function setBaseURI(string memory _newBaseURI) external onlyOwner {
        baseURI = _newBaseURI;
        uint256 minted = totalSupply();
        if (minted > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + minted - 1);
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
