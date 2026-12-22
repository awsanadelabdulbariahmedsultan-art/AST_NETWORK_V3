// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Awsan Sultan Seed & Strategic Investor Vesting Guard
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN
 * @dev Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3
 */
contract ASTGoldTreasury is Ownable {
    using SafeERC20 for IERC20;

    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant CONTACT = "YEMEN | +967777852433 | +967776633003 | awsan.sultan@gmail.com";
    string public constant IP_REGISTRATION = "Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3";

    IERC20 public astToken;
    address public goldOracle;
    address public immutable multisigAdmin;
    uint256 public constant NOTICE_PERIOD = 24 hours;

    struct InvestorVesting {
        uint256 totalPurchased;
        uint256 totalClaimed;
        uint256 startVestingTime;
        uint256 vestingDuration;
        bool isImmutableLock;
    }

    struct InvestorUpdateProposal {
        address investor;
        uint256 newStartVestingTime;
        uint256 newVestingDuration;
        uint256 unlockExecutionTime;
        bool executed;
    }

    mapping(address => InvestorVesting) public seedInvestors;
    uint256 public totalCommittedTokens;
    mapping(uint256 => InvestorUpdateProposal) public updateProposals;
    uint256 public proposalCount;

    event AstTokenLinked(address indexed tokenAddress);
    event InvestorTokensRegistered(address indexed investor, uint256 amount, uint256 cliff, uint256 duration, bool isImmutable);
    event InvestorLockedForever(address indexed investor);
    event InvestorScheduleProposed(uint256 indexed proposalId, address indexed investor, uint256 executeAfter);
    event InvestorScheduleExecuted(uint256 indexed proposalId, address indexed investor);
    event InvestorTokensClaimed(address indexed investor, uint256 amount);
    event UnallocatedFundsWithdrawn(address indexed to, uint256 amount);

    constructor(address _oracleAddr, address _multisigAdmin) Ownable(_multisigAdmin != address(0) ? _multisigAdmin : msg.sender) {
        goldOracle = _oracleAddr;
        multisigAdmin = _multisigAdmin != address(0) ? _multisigAdmin : msg.sender;
    }

    function setAstToken(address _astToken) external onlyOwner {
        require(_astToken != address(0), "Invalid AST address");
        astToken = IERC20(_astToken);
        emit AstTokenLinked(_astToken);
    }

    function registerInvestorWithOption(address _investor, uint256 _amount, uint256 _cliff, uint256 _duration, bool _immutable) external onlyOwner {
        require(address(astToken) != address(0), "AST token not linked yet");
        require(_investor != address(0) && _amount > 0 && _duration > 0, "Invalid data");
        require(seedInvestors[_investor].totalPurchased == 0, "Already registered");
        require(totalCommittedTokens + _amount <= astToken.balanceOf(address(this)), "Insufficient contract balance");

        totalCommittedTokens += _amount;
        seedInvestors[_investor] = InvestorVesting(_amount, 0, block.timestamp + _cliff, _duration, _immutable);
        emit InvestorTokensRegistered(_investor, _amount, _cliff, _duration, _immutable);
    }

    function lockMyVestingForever() external {
        require(seedInvestors[msg.sender].totalPurchased > 0, "Not registered");
        seedInvestors[msg.sender].isImmutableLock = true;
        emit InvestorLockedForever(msg.sender);
    }

    function proposeInvestorScheduleUpdate(address _investor, uint256 _newStart, uint256 _newDuration) external onlyOwner returns (uint256 proposalId) {
        InvestorVesting memory inv = seedInvestors[_investor];
        require(inv.totalPurchased > 0 && _newDuration > 0 && !inv.isImmutableLock, "Cannot update");
        proposalId = ++proposalCount;
        uint256 execTime = block.timestamp + NOTICE_PERIOD;
        updateProposals[proposalId] = InvestorUpdateProposal(_investor, _newStart, _newDuration, execTime, false);
        emit InvestorScheduleProposed(proposalId, _investor, execTime);
    }

    function executeInvestorScheduleUpdate(uint256 _proposalId) external onlyOwner {
        InvestorUpdateProposal storage p = updateProposals[_proposalId];
        require(p.unlockExecutionTime > 0 && !p.executed && block.timestamp >= p.unlockExecutionTime, "Notice not finished");
        InvestorVesting storage inv = seedInvestors[p.investor];
        require(!inv.isImmutableLock, "Locked forever");
        p.executed = true;
        inv.startVestingTime = p.newStartVestingTime;
        inv.vestingDuration = p.newVestingDuration;
        emit InvestorScheduleExecuted(_proposalId, p.investor);
    }

    function claimInvestorTokens() external {
        require(address(astToken) != address(0), "AST token not linked yet");
        InvestorVesting storage inv = seedInvestors[msg.sender];
        require(inv.totalPurchased > 0 && block.timestamp >= inv.startVestingTime, "Locked or not registered");
        uint256 claimable = calculateClaimable(msg.sender);
        uint256 allowed = claimable - inv.totalClaimed;
        require(allowed > 0, "Nothing to claim");
        inv.totalClaimed += allowed;
        totalCommittedTokens -= allowed;
        astToken.safeTransfer(msg.sender, allowed);
        emit InvestorTokensClaimed(msg.sender, allowed);
    }

    function calculateClaimable(address _investor) public view returns (uint256) {
        InvestorVesting memory inv = seedInvestors[_investor];
        if (block.timestamp < inv.startVestingTime) return 0;
        if (block.timestamp >= inv.startVestingTime + inv.vestingDuration) return inv.totalPurchased;
        return (inv.totalPurchased * (block.timestamp - inv.startVestingTime)) / inv.vestingDuration;
    }

    function getAvailableClaim(address _investor) external view returns (uint256) {
        uint256 claimable = calculateClaimable(_investor);
        uint256 claimed = seedInvestors[_investor].totalClaimed;
        return claimable > claimed ? claimable - claimed : 0;
    }

    function withdrawUnallocatedTokens(address _to, uint256 _amount) external onlyOwner {
        require(address(astToken) != address(0) && _to != address(0), "Invalid params");
        require(_amount <= astToken.balanceOf(address(this)) - totalCommittedTokens, "Committed to investors");
        astToken.safeTransfer(_to, _amount);
        emit UnallocatedFundsWithdrawn(_to, _amount);
    }
}
