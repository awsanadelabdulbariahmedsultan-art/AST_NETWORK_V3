// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

/**
 * @title AWSAN SULTAN ART (ASA) - Sovereign Multi-Chain Smart Contract (v10)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Features:
 *  - ERC-721A Gas-Optimized Batch Minting + ERC-2981 Dynamic Sliding-Scale Royalties + ERC-4906 Live Metadata Updates
 *  - Instant Zero-Fee Allocation of 2,000 NFTs at Deployment across 12 EVM Networks:
 *      * 1,000 NFTs (#0 to #999) -> 0xB33c8E9024E4C965271248599D1632Fa345E5083
 *      * 1,000 NFTs (#1000 to #1999) -> 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
 *  - Real-Time Cross-Chain Price & Valuation Sync for both Public Supply and Reserved Wallet Holdings (#0 - #1999)
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // --- Official Provenance & Repository Constants ---
    string public constant CREATOR_LEGAL_NAME = "ENG. AWSAN ADEL ABDULBARI AHMED SULTAN";
    string public constant OFFICIAL_REPOSITORY = "https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT";
    uint256 public constant GLOBAL_MAX_SUPPLY = 45000;
    uint256 public constant RESERVED_SUPPLY = 2000;
    uint256 public constant ICONIC_TOKEN_0_USD = 100000; // $100,000 Reference Valuation for Token #0

    // --- Full Unabbreviated Wallet Addresses ---
    address public walletOne = 0xB33c8E9024E4C965271248599D1632Fa345E5083;
    address public walletTwo = 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf;

    // --- Network Supply & Minting Controls ---
    uint256 public maxSupply;
    uint256 public maxPerWallet = 20;
    bool public isMintActive = false;
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0; // Synced across all 12 networks (0 to 4)

    // --- 5-Phase Pricing (Native Wei) & USD Reference Values ---
    uint256 public phase0Price; // $1
    uint256 public phase1Price; // $20
    uint256 public phase2Price; // $60
    uint256 public phase3Price; // $120
    uint256 public phase4Price; // $1,000 (VIP)

    // --- Provenance & Metadata URIs ---
    bytes32 public immutable metadataArchiveHash;
    bytes32 public immutable collectionImageHash;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- ERC-4906 & Real-Time Cross-Chain Sync Events ---
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
    event OfficialProvenanceRegistered(
        string creator,
        string repository,
        bytes32 metadataHash,
        bytes32 imageHash,
        uint256 chainId,
        uint256 timestamp
    );
    event CrossChainSyncPulse(
        uint256 indexed chainId,
        uint256 totalMintedInChain,
        uint256 remainingInChain,
        uint256 activePhase,
        uint256 currentNativePrice,
        uint256 currentUsdValuation,
        uint256 timestamp
    );

    constructor() ERC721A("AWSAN SULTAN ART", "ASA") Ownable(msg.sender) {
        metadataArchiveHash = keccak256(abi.encodePacked("ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/"));
        collectionImageHash = keccak256(abi.encodePacked("ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4"));

        // 1. Instant Zero-Fee Allocation of first 1,000 NFTs (#0 to #999) to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);

        // 2. Instant Zero-Fee Allocation of second 1,000 NFTs (#1000 to #1999) to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);

        // 3. Configure Dynamic Royalties Receiver (Wallet One)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        // 4. Auto-Configure Chain Supply & Native Prices across 12 EVM Networks
        uint256 cid = block.chainid;
        if (cid == 8453) {
            maxSupply = 6000; // Base Mainnet
            _setEthPrices();
        } else if (cid == 56) {
            maxSupply = 6000; // BNB Smart Chain
            phase0Price = 1790670606142000;      // ~$1
            phase1Price = 35813412122839996;     // ~$20
            phase2Price = 107440236368520000;    // ~$60
            phase3Price = 214880472737040000;    // ~$120
            phase4Price = 1790670606142000128;   // ~$1,000
        } else if (cid == 137) {
            maxSupply = 5000; // Polygon Mainnet
            phase0Price = 13315579227696404480;     // ~$1
            phase1Price = 266311584553928065024;    // ~$20
            phase2Price = 798934753661784293376;    // ~$60
            phase3Price = 1597869507323568586752;   // ~$120
            phase4Price = 13315579227696403578880;  // ~$1,000
        } else if (cid == 2026) {
            maxSupply = 5000; // AIDB Sovereign Chain
            phase0Price = 1 ether;     // 1 AIDB ($1)
            phase1Price = 20 ether;    // 20 AIDB ($20)
            phase2Price = 60 ether;    // 60 AIDB ($60)
            phase3Price = 120 ether;   // 120 AIDB ($120)
            phase4Price = 1000 ether;  // 1,000 AIDB ($1,000)
        } else if (cid == 4663) {
            maxSupply = 4000; // Robinhood Chain
            _setEthPrices();
        } else if (cid == 43114) {
            maxSupply = 3000; // Avalanche C-Chain
            phase0Price = 153846153846153856;       // ~$1
            phase1Price = 3076923076923077120;      // ~$20
            phase2Price = 9230769230769229824;      // ~$60
            phase3Price = 18461538461538459648;     // ~$120
            phase4Price = 153846153846153838592;    // ~$1,000
        } else if (cid == 1 || cid == 42161 || cid == 10) {
            maxSupply = 3000; // Ethereum, Arbitrum, Optimism
            _setEthPrices();
        } else if (cid == 59144 || cid == 534352) {
            maxSupply = 2500; // Linea, Scroll
            _setEthPrices();
        } else if (cid == 81457) {
            maxSupply = 2000; // Blast Mainnet (100% Reserved for Both Wallets)
            _setEthPrices();
        } else {
            maxSupply = 3000;
            _setEthPrices();
        }

        emit OfficialProvenanceRegistered(
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            metadataArchiveHash,
            collectionImageHash,
            cid,
            block.timestamp
        );
    }

    function _setEthPrices() internal {
        phase0Price = 600236493178312;     // ~$1
        phase1Price = 12004729863566244;   // ~$20
        phase2Price = 36014189590698736;   // ~$60
        phase3Price = 72028379181397472;   // ~$120
        phase4Price = 600236493178312320;  // ~$1,000
    }

    // --- Dynamic Sliding-Scale Royalties (ERC-2981: 5.0% -> 3.5% -> 2.0% -> 1.0% Minimum) ---
    function royaltyInfo(uint256, uint256 salePrice)
        public
        view
        virtual
        override
        returns (address receiver, uint256 royaltyAmount)
    {
        uint256 bps;
        if (salePrice <= phase1Price * 5) {
            bps = 500; // 5.0% for standard trades
        } else if (salePrice <= phase4Price) {
            bps = 350; // 3.5% for mid-tier trades
        } else if (salePrice <= phase4Price * 10) {
            bps = 200; // 2.0% for high-value trades
        } else {
            bps = 100; // 1.0% minimum floor for ultra-high-value / VIP sales
        }
        return (walletOne, (salePrice * bps) / 10000);
    }

    // --- Proportional 5-Phase Pricing & Real-Time Valuation ---
    function getActivePhase() public view returns (uint256) {
        if (maxSupply <= RESERVED_SUPPLY) return 4;
        uint256 minted = totalSupply();
        uint256 publicSupply = maxSupply - RESERVED_SUPPLY;
        uint256 soldInPublic = minted > RESERVED_SUPPLY ? (minted - RESERVED_SUPPLY) : 0;

        uint256 localPhase;
        if (soldInPublic < (publicSupply * 25) / 100) localPhase = 0;
        else if (soldInPublic < (publicSupply * 60) / 100) localPhase = 1;
        else if (soldInPublic < (publicSupply * 85) / 100) localPhase = 2;
        else if (soldInPublic < (publicSupply * 95) / 100) localPhase = 3;
        else localPhase = 4;

        return globalSyncedPhase > localPhase ? globalSyncedPhase : localPhase;
    }

    function getPriceByPhase(uint256 phase) public view returns (uint256) {
        if (phase == 0) return phase0Price;
        if (phase == 1) return phase1Price;
        if (phase == 2) return phase2Price;
        if (phase == 3) return phase3Price;
        return phase4Price;
    }

    function getUsdByPhase(uint256 phase) public pure returns (uint256) {
        if (phase == 0) return 1;
        if (phase == 1) return 20;
        if (phase == 2) return 60;
        if (phase == 3) return 120;
        return 1000;
    }

    function getPriceForToken(uint256 tokenIndex) public view returns (uint256) {
        if (maxSupply <= RESERVED_SUPPLY) return phase4Price;
        uint256 publicSupply = maxSupply - RESERVED_SUPPLY;
        uint256 soldInPublic = tokenIndex >= RESERVED_SUPPLY ? (tokenIndex - RESERVED_SUPPLY) : 0;

        uint256 tokenPhase;
        if (soldInPublic < (publicSupply * 25) / 100) tokenPhase = 0;
        else if (soldInPublic < (publicSupply * 60) / 100) tokenPhase = 1;
        else if (soldInPublic < (publicSupply * 85) / 100) tokenPhase = 2;
        else if (soldInPublic < (publicSupply * 95) / 100) tokenPhase = 3;
        else tokenPhase = 4;

        uint256 effectivePhase = globalSyncedPhase > tokenPhase ? globalSyncedPhase : tokenPhase;
        return getPriceByPhase(effectivePhase);
    }

    // --- Real-Time Live Valuation for Reserved Wallet Holdings (#0 - #1999) & Any Token ---
    function getTokenLiveValuationUSD(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Token does not exist");
        if (tokenId == 0) return ICONIC_TOKEN_0_USD; // $100,000 Iconic Masterpiece
        return getUsdByPhase(getActivePhase());
    }

    function getWalletsHoldingsValuation()
        external
        view
        returns (
            uint256 walletOneTokensCount,
            uint256 walletOneTotalUsdValue,
            uint256 walletTwoTokensCount,
            uint256 walletTwoTotalUsdValue,
            uint256 activeMarketPhase
        )
    {
        activeMarketPhase = getActivePhase();
        uint256 unitUsd = getUsdByPhase(activeMarketPhase);

        walletOneTokensCount = balanceOf(walletOne);
        walletTwoTokensCount = balanceOf(walletTwo);

        // Wallet One holds Token #0 ($100,000) + 999 tokens at live market phase valuation
        if (ownerOf(0) == walletOne && walletOneTokensCount > 0) {
            walletOneTotalUsdValue = ICONIC_TOKEN_0_USD + ((walletOneTokensCount - 1) * unitUsd);
        } else {
            walletOneTotalUsdValue = walletOneTokensCount * unitUsd;
        }

        walletTwoTotalUsdValue = walletTwoTokensCount * unitUsd;
    }

    function getLiveSyncTelemetry()
        external
        view
        returns (
            uint256 chainId,
            uint256 networkMaxSupply,
            uint256 networkTotalMinted,
            uint256 networkRemaining,
            uint256 activePhase,
            uint256 currentNativePrice,
            uint256 currentUsdPrice,
            uint256 timestamp
        )
    {
        uint256 phase = getActivePhase();
        return (
            block.chainid,
            maxSupply,
            totalSupply(),
            maxSupply - totalSupply(),
            phase,
            getPriceByPhase(phase),
            getUsdByPhase(phase),
            block.timestamp
        );
    }

    // --- Public & Owner Minting ---
    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 startToken = totalSupply();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForToken(startToken + i);
        }
        return totalCost;
    }

    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");

        uint256 prevPhase = getActivePhase();
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 newPhase = getActivePhase();
        if (newPhase > prevPhase) {
            // Instant Metadata & Valuation Refresh for Wallet One & Two Holdings (#0 - #1999)
            emit BatchMetadataUpdate(0, RESERVED_SUPPLY - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            maxSupply - totalSupply(),
            newPhase,
            getPriceByPhase(newPhase),
            getUsdByPhase(newPhase),
            block.timestamp
        );
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner {
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");
        _mint(to, quantity);
        uint256 phase = getActivePhase();
        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            maxSupply - totalSupply(),
            phase,
            getPriceByPhase(phase),
            getUsdByPhase(phase),
            block.timestamp
        );
    }

    // --- Cross-Chain Sync & Admin Functions ---
    function syncGlobalPriceTier(uint256 _newGlobalPhase) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        emit BatchMetadataUpdate(0, totalSupply() - 1);
        emit CrossChainSyncPulse(
            block.chainid,
            totalSupply(),
            maxSupply - totalSupply(),
            _newGlobalPhase,
            getPriceByPhase(_newGlobalPhase),
            getUsdByPhase(_newGlobalPhase),
            block.timestamp
        );
    }

    function verifyAuthenticity()
        external
        view
        returns (
            string memory creator,
            string memory officialRepo,
            address primaryRoyaltyWallet,
            address primaryTreasuryWallet,
            bytes32 verifiedMetadataHash
        )
    {
        return (CREATOR_LEGAL_NAME, OFFICIAL_REPOSITORY, walletOne, walletTwo, metadataArchiveHash);
    }

    function toggleMintActive() external onlyOwner {
        isMintActive = !isMintActive;
    }

    function setMaxSupply(uint256 _newMaxSupply) external onlyOwner {
        require(_newMaxSupply >= totalSupply(), "Cannot be less than minted");
        maxSupply = _newMaxSupply;
    }

    function setWalletOne(address _newWalletOne) external onlyOwner {
        require(_newWalletOne != address(0), "Invalid address");
        walletOne = _newWalletOne;
        _setDefaultRoyalty(_newWalletOne, 500);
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
        emit BatchMetadataUpdate(0, totalSupply() - 1);
    }

    function setBaseURI(string memory _newBaseURI) external onlyOwner {
        baseURI = _newBaseURI;
        emit BatchMetadataUpdate(0, totalSupply() - 1);
    }

    function setContractURI(string memory _newContractURI) external onlyOwner {
        contractMetadataURI = _newContractURI;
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
        return interfaceId == bytes4(0x49064906) || super.supportsInterface(interfaceId);
    }
}
