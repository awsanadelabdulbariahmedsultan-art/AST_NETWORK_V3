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
 * @title Awsan Sultan Gold Oracle, Trade Credit & Corporate Payroll Engine
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN
 * @dev Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3
 */
contract GoldPriceOracle is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant CONTACT = "YEMEN | +967777852433 | +967776633003 | awsan.sultan@gmail.com";
    string public constant IP_REGISTRATION = "Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3";

    IERC20 public astToken;
    AggregatorV3Interface public goldPriceFeed;
    uint256 public maxStaleness;
    uint256 public fallbackGoldOunceUsd8 = 377500000000;
    uint256 public constant GOLD_GRAMS_TARGET = 90419930;

    struct TradeCredit {
        address buyer;
        address seller;
        uint256 amountInAst;
        uint256 createdAt;
        bool shippingConfirmed;
        bool released;
        bool refunded;
    }

    struct Employee {
        uint256 salaryInAst;
        bool isActive;
    }

    mapping(uint256 => TradeCredit) public bankCredits;
    uint256 public nextCreditId = 1;
    mapping(address => mapping(address => Employee)) public companyEmployees;
    mapping(address => address[]) public companyEmployeeList;

    event AstTokenLinked(address indexed tokenAddress);
    event GoldFeedUpdated(address indexed newFeed, uint256 fallbackOunceUsd8);
    event TradeCreditOpened(uint256 indexed creditId, address indexed buyer, address indexed seller, uint256 amount);
    event ShippingConfirmed(uint256 indexed creditId, address indexed confirmedBy);
    event TradeCreditReleased(uint256 indexed creditId, address indexed seller, uint256 amount);
    event TradeCreditRefunded(uint256 indexed creditId, address indexed buyer, uint256 amount);
    event EmployeeUpdated(address indexed company, address indexed employee, uint256 newSalary, bool isActive);
    event CorporatePayrollExecuted(address indexed company, uint256 employeesCount, uint256 totalPaid);

    constructor(address _goldPriceFeed, uint256 _maxStaleness, address _admin) Ownable(_admin != address(0) ? _admin : msg.sender) {
        goldPriceFeed = AggregatorV3Interface(_goldPriceFeed);
        maxStaleness = _maxStaleness > 0 ? _maxStaleness : 24 hours;
    }

    function setAstToken(address _astToken) external onlyOwner {
        require(_astToken != address(0), "Invalid AST address");
        astToken = IERC20(_astToken);
        emit AstTokenLinked(_astToken);
    }

    function getLatestGoldPrice() public view returns (uint256) {
        if (address(goldPriceFeed) != address(0)) {
            try goldPriceFeed.latestRoundData() returns (uint80, int256 price, uint256, uint256 updatedAt, uint80) {
                if (price > 0 && updatedAt > 0 && block.timestamp - updatedAt <= maxStaleness) {
                    return uint256(price);
                }
            } catch {}
        }
        return fallbackGoldOunceUsd8;
    }

    function updateGoldFeed(address _newFeed, uint256 _fallbackUsd8, uint256 _newStaleness) external onlyOwner {
        require(_fallbackUsd8 > 0, "Invalid price");
        goldPriceFeed = AggregatorV3Interface(_newFeed);
        fallbackGoldOunceUsd8 = _fallbackUsd8;
        if (_newStaleness > 0) maxStaleness = _newStaleness;
        emit GoldFeedUpdated(_newFeed, _fallbackUsd8);
    }

    function openTradeCredit(address _seller, uint256 _amount) external nonReentrant returns (uint256 creditId) {
        require(address(astToken) != address(0), "AST token not linked yet");
        require(_seller != address(0) && _seller != msg.sender && _amount > 0, "Invalid credit params");
        astToken.safeTransferFrom(msg.sender, address(this), _amount);
        creditId = nextCreditId++;
        bankCredits[creditId] = TradeCredit(msg.sender, _seller, _amount, block.timestamp, false, false, false);
        emit TradeCreditOpened(creditId, msg.sender, _seller, _amount);
    }

    function confirmShippingAndRelease(uint256 _creditId) external nonReentrant {
        TradeCredit storage c = bankCredits[_creditId];
        require(c.amountInAst > 0 && !c.released && !c.refunded, "Credit closed or invalid");
        require(msg.sender == c.buyer || msg.sender == owner(), "Not authorized");
        c.shippingConfirmed = true;
        c.released = true;
        astToken.safeTransfer(c.seller, c.amountInAst);
        emit ShippingConfirmed(_creditId, msg.sender);
        emit TradeCreditReleased(_creditId, c.seller, c.amountInAst);
    }

    function refundTradeCredit(uint256 _creditId) external onlyOwner nonReentrant {
        TradeCredit storage c = bankCredits[_creditId];
        require(c.amountInAst > 0 && !c.released && !c.refunded, "Credit closed or invalid");
        c.refunded = true;
        astToken.safeTransfer(c.buyer, c.amountInAst);
        emit TradeCreditRefunded(_creditId, c.buyer, c.amountInAst);
    }

    function addOrUpdateEmployee(address _employee, uint256 _salary) external {
        require(_employee != address(0) && _salary > 0, "Invalid employee");
        if (!companyEmployees[msg.sender][_employee].isActive && companyEmployees[msg.sender][_employee].salaryInAst == 0) {
            companyEmployeeList[msg.sender].push(_employee);
        }
        companyEmployees[msg.sender][_employee] = Employee(_salary, true);
        emit EmployeeUpdated(msg.sender, _employee, _salary, true);
    }

    function batchAddOrUpdateEmployees(address[] calldata _employees, uint256[] calldata _salaries) external {
        require(_employees.length > 0 && _employees.length == _salaries.length, "Mismatch");
        for (uint256 i = 0; i < _employees.length; i++) {
            require(_employees[i] != address(0) && _salaries[i] > 0, "Invalid entry");
            if (!companyEmployees[msg.sender][_employees[i]].isActive && companyEmployees[msg.sender][_employees[i]].salaryInAst == 0) {
                companyEmployeeList[msg.sender].push(_employees[i]);
            }
            companyEmployees[msg.sender][_employees[i]] = Employee(_salaries[i], true);
            emit EmployeeUpdated(msg.sender, _employees[i], _salaries[i], true);
        }
    }

    function deactivateEmployee(address _employee) external {
        require(companyEmployees[msg.sender][_employee].isActive, "Not active");
        companyEmployees[msg.sender][_employee].isActive = false;
        emit EmployeeUpdated(msg.sender, _employee, 0, false);
    }

    function payAllRegisteredEmployees() external nonReentrant {
        require(address(astToken) != address(0), "AST token not linked yet");
        address[] memory list = companyEmployeeList[msg.sender];
        require(list.length > 0, "No employees");
        uint256 totalPaid = 0;
        uint256 paidCount = 0;
        for (uint256 i = 0; i < list.length; i++) {
            Employee memory emp = companyEmployees[msg.sender][list[i]];
            if (emp.isActive && emp.salaryInAst > 0) {
                astToken.safeTransferFrom(msg.sender, list[i], emp.salaryInAst);
                totalPaid += emp.salaryInAst;
                paidCount++;
            }
        }
        require(paidCount > 0, "No active employees");
        emit CorporatePayrollExecuted(msg.sender, paidCount, totalPaid);
    }

    function executeInstantPayroll(address[] calldata employees, uint256[] calldata amounts) external nonReentrant {
        require(address(astToken) != address(0), "AST token not linked yet");
        uint256 len = employees.length;
        require(len > 0 && len == amounts.length, "Mismatch");
        uint256 totalPaid = 0;
        for (uint256 i = 0; i < len; i++) {
            require(employees[i] != address(0) && amounts[i] > 0, "Invalid entry");
            astToken.safeTransferFrom(msg.sender, employees[i], amounts[i]);
            totalPaid += amounts[i];
        }
        emit CorporatePayrollExecuted(msg.sender, len, totalPaid);
    }

    function getCompanyEmployeesCount(address _company) external view returns (uint256) {
        return companyEmployeeList[_company].length;
    }
}
