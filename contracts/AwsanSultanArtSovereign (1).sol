// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "erc721a/contracts/ERC721A.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

/**
 * @title AWSAN SULTAN ART (ASA) - Progressive Multi-Chain Sovereign Contract (v11)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @dev Features:
 *      - Progressive Deployment by Available Wallet Gas Balance
 *      - Global Cross-Chain State Continuation (Auto-Resumes Phases from Previous Chains)
 *      - ERC-721A Gas-Optimized Batch Minting + ERC-2981 Dynamic Sliding-Scale Royalties (5.0% -> 1.0%)
 *      - Instant Zero-Fee Allocation upon deployment on every activated EVM network:
 *          * 1,000 NFTs (#0 to #999) -> 0xB33c8E9024E4C965271248599D1632Fa345E5083
 *          * 1,000 NFTs (#1000 to #1999) -> 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
 *      - Real-Time Cross-Chain Valuation & Metadata Sync (ERC-4906)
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

    // --- Progressive Network Supply & Global State Continuation ---
    uint256 public maxSupply;
    uint256 public globalOffsetMinted = 0; // Tracks total NFTs minted on previously activated chains
    uint256 public maxPerWallet = 20;
    bool public isMintActive = false;
    bool public autoForwardMintFunds = true;
    uint256 public globalSyncedPhase = 0; // Synced across all active networks (0 to 4)

    // --- 5-Phase Pricing (Native Wei) & USD Reference Values ---
    uint256 public phase0Price; // $1
    uint256 public phase1Price; // $20
    uint256 public phase2Price; // $60
    uint256 public phase3Price; // $120
    uint256 public phase4Price; // $1,000

    uint256[5] public phaseUSDValues = [1, 20, 60, 120, 1000];

    // --- Provenance & IPFS Anchors ---
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;
    string private baseURI = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    // --- ERC-4906 & Real-Time Cross-Chain Sync Events ---
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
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
        uint256 timestamp
    );
    event GlobalStateResumed(
        uint256 indexed chainId,
        uint256 previousGlobalMinted,
        uint256 newChainMaxSupply,
        uint256 startingPhase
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

        // 1. Instant Zero-Fee Allocation of 1,000 NFTs (#0 to #999) to Wallet One
        _mint(0xB33c8E9024E4C965271248599D1632Fa345E5083, 1000);

        // 2. Instant Zero-Fee Allocation of 1,000 NFTs (#1000 to #1999) to Wallet Two
        _mint(0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf, 1000);

        // 3. Configure Default Royalty (5.0% base, dynamically scaled down to 1.0% on high-value sales)
        _setDefaultRoyalty(0xB33c8E9024E4C965271248599D1632Fa345E5083, 500);

        // 4. Configure Default Network Supply & Native Currency Pricing
        uint256 cid = block.chainid;
        if (cid == 8453) {
            maxSupply = 6000; // Base Mainnet
            _setEthPrices();
        } else if (cid == 56) {
            maxSupply = 6000; // BNB Smart Chain
            phase0Price = 1790670606142000;
            phase1Price = 35813412122839996;
            phase2Price = 107440236368520000;
            phase3Price = 214880472737040000;
            phase4Price = 1790670606142000128;
        } else if (cid == 137) {
            maxSupply = 5000; // Polygon Mainnet
            phase0Price = 13315579227696404480;
            phase1Price = 266311584553928065024;
            phase2Price = 798934753661784293376;
            phase3Price = 1597869507323568586752;
            phase4Price = 13315579227696403578880;
        } else if (cid == 2026) {
            maxSupply = 5000; // AIDB Sovereign Chain
            phase0Price = 1 ether;
            phase1Price = 20 ether;
            phase2Price = 60 ether;
            phase3Price = 120 ether;
            phase4Price = 1000 ether;
        } else if (cid == 4663) {
            maxSupply = 4000; // Robinhood Chain
            _setEthPrices();
        } else if (cid == 43114) {
            maxSupply = 3000; // Avalanche C-Chain
            phase0Price = 153846153846153856;
            phase1Price = 3076923076923077120;
            phase2Price = 9230769230769229824;
            phase3Price = 18461538461538459648;
            phase4Price = 153846153846153838592;
        } else if (cid == 1 || cid == 42161 || cid == 10) {
            maxSupply = 3000; // Ethereum, Arbitrum, Optimism
            _setEthPrices();
        } else if (cid == 59144 || cid == 534352) {
            maxSupply = 2500; // Linea, Scroll
            _setEthPrices();
        } else if (cid == 81457) {
            maxSupply = 2000; // Blast
            _setEthPrices();
        } else {
            maxSupply = 3000;
            _setEthPrices();
        }

        emit OfficialProvenanceRegistered(
            msg.sender,
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            block.timestamp
        );
        emit BatchMetadataUpdate(0, 1999);
    }

    function _setEthPrices() internal {
        phase0Price = 600236493178312;
        phase1Price = 12004729863566244;
        phase2Price = 36014189590698736;
        phase3Price = 72028379181397472;
        phase4Price = 600236493178312320;
    }

    /**
     * @notice Resumes global phases & remaining supply when activating a new network later
     * @param _globalMintedBeforeThisChain Total NFTs already minted on previously activated chains
     * @param _newChainMaxSupply Optional custom max supply for this network (pass 0 to keep default)
     */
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
        }

        uint256 resumedPhase = getEffectiveGlobalPhase(totalSupply());
        globalSyncedPhase = resumedPhase;

        emit GlobalStateResumed(block.chainid, _globalMintedBeforeThisChain, maxSupply, resumedPhase);
        emit BatchMetadataUpdate(0, totalSupply() - 1);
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

    // --- Global-Aware Phase & Price Calculation ---
    function getEffectiveGlobalPhase(uint256 localTokenIndex) public view returns (uint256) {
        uint256 effectiveGlobalIndex = globalOffsetMinted + localTokenIndex;
        uint256 computedPhase;

        if (effectiveGlobalIndex < 11250) {
            computedPhase = 0; // First 25% of 45,000 -> $1
        } else if (effectiveGlobalIndex < 27000) {
            computedPhase = 1; // Next 35% -> $20
        } else if (effectiveGlobalIndex < 38250) {
            computedPhase = 2; // Next 25% -> $60
        } else if (effectiveGlobalIndex < 42750) {
            computedPhase = 3; // Next 10% -> $120
        } else {
            computedPhase = 4; // Final 5% VIP -> $1,000
        }

        return computedPhase > globalSyncedPhase ? computedPhase : globalSyncedPhase;
    }

    function getPriceForToken(uint256 localTokenIndex) public view returns (uint256) {
        uint256 activePhase = getEffectiveGlobalPhase(localTokenIndex);
        if (activePhase == 0) return phase0Price;
        if (activePhase == 1) return phase1Price;
        if (activePhase == 2) return phase2Price;
        if (activePhase == 3) return phase3Price;
        return phase4Price;
    }

    function calculateTotalCost(uint256 quantity) public view returns (uint256) {
        uint256 startToken = totalSupply();
        uint256 totalCost = 0;
        for (uint256 i = 0; i < quantity; i++) {
            totalCost += getPriceForToken(startToken + i);
        }
        return totalCost;
    }

    // --- Real-Time Valuation for Reserved Wallet Tokens (#0 to #1999) ---
    function getTokenLiveValuationUSD(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Nonexistent token");
        if (tokenId == 0) {
            return ICONIC_TOKEN_0_USD; // $100,000 Iconic Masterpiece
        }
        uint256 currentPhase = getEffectiveGlobalPhase(totalSupply());
        return phaseUSDValues[currentPhase];
    }

    function getWalletsHoldingsValuation() external view returns (
        uint256 walletOneTokensCount,
        uint256 walletOneTotalUSD,
        uint256 walletTwoTokensCount,
        uint256 walletTwoTotalUSD,
        uint256 currentUnitUSD
    ) {
        uint256 currentPhase = getEffectiveGlobalPhase(totalSupply());
        currentUnitUSD = phaseUSDValues[currentPhase];

        walletOneTokensCount = balanceOf(walletOne);
        walletTwoTokensCount = balanceOf(walletTwo);

        walletOneTotalUSD = ownerOf(0) == walletOne
            ? ICONIC_TOKEN_0_USD + ((walletOneTokensCount - 1) * currentUnitUSD)
            : walletOneTokensCount * currentUnitUSD;

        walletTwoTotalUSD = walletTwoTokensCount * currentUnitUSD;
    }

    // --- Public Mint with Instant Treasury Forwarding & Live Sync Pulse ---
    function mint(uint256 quantity) external payable {
        require(isMintActive, "Minting is paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(totalSupply() + quantity <= maxSupply, "Exceeds network max supply");
        require(globalOffsetMinted + totalSupply() + quantity <= GLOBAL_MAX_SUPPLY, "Exceeds 45,000 global supply");

        uint256 prevPhase = getEffectiveGlobalPhase(totalSupply());
        uint256 requiredPayment = calculateTotalCost(quantity);
        require(msg.value >= requiredPayment, "Insufficient payment");

        _mint(msg.sender, quantity);

        if (autoForwardMintFunds && msg.value > 0) {
            (bool sent, ) = payable(walletTwo).call{value: msg.value}("");
            require(sent, "Payment forwarding failed");
        }

        uint256 newMinted = totalSupply();
        uint256 newPhase = getEffectiveGlobalPhase(newMinted);
        if (newPhase > globalSyncedPhase) {
            globalSyncedPhase = newPhase;
        }
        if (newPhase > prevPhase) {
            emit BatchMetadataUpdate(0, newMinted - 1);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            newMinted,
            globalOffsetMinted + newMinted,
            newPhase,
            getPriceForToken(newMinted),
            phaseUSDValues[newPhase],
            block.timestamp
        );
    }

    // --- Cross-Chain Live Sync & Admin Functions ---
    function syncGlobalPriceTier(uint256 _newGlobalPhase, uint256 _updatedGlobalOffset) external onlyOwner {
        require(_newGlobalPhase <= 4, "Invalid phase");
        globalSyncedPhase = _newGlobalPhase;
        if (_updatedGlobalOffset > globalOffsetMinted) {
            globalOffsetMinted = _updatedGlobalOffset;
        }

        uint256 minted = totalSupply();
        emit BatchMetadataUpdate(0, minted - 1);
        emit CrossChainSyncPulse(
            block.chainid,
            minted,
            globalOffsetMinted + minted,
            _newGlobalPhase,
            getPriceForToken(minted),
            phaseUSDValues[_newGlobalPhase],
            block.timestamp
        );
    }

    function forceRefreshAllMetadata() external onlyOwner {
        emit BatchMetadataUpdate(0, totalSupply() - 1);
    }

    function getLiveSyncTelemetry() external view returns (
        uint256 chainId,
        uint256 chainMinted,
        uint256 chainRemaining,
        uint256 globalEffectiveMinted,
        uint256 globalRemaining,
        uint256 activePhase,
        uint256 currentNativePrice,
        uint256 currentUSDValue,
        uint256 timestamp
    ) {
        uint256 minted = totalSupply();
        uint256 phase = getEffectiveGlobalPhase(minted);
        uint256 effectiveGlobal = globalOffsetMinted + minted;
        return (
            block.chainid,
            minted,
            maxSupply > minted ? maxSupply - minted : 0,
            effectiveGlobal,
            GLOBAL_MAX_SUPPLY > effectiveGlobal ? GLOBAL_MAX_SUPPLY - effectiveGlobal : 0,
            phase,
            getPriceForToken(minted),
            phaseUSDValues[phase],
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
        emit BatchMetadataUpdate(0, totalSupply() - 1);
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
