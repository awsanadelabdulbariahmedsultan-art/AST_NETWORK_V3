// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/**
 * @title Awsan Sultan Multi-Sig Vault Wallet (Compatible & Upgradable Signers Edition)
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN
 * @dev Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3
 */
contract ASTMultiSig {

    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant CONTACT = "YEMEN | +967777852433 | +967776633003 | awsan.sultan@gmail.com";
    string public constant IP_REGISTRATION = "Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3";

    address public superAdmin;
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public requiredSignatures;

    struct Transaction {
        address destination;
        uint256 value;
        bytes data;
        bool executed;
        uint256 signatureCount;
    }

    Transaction[] public transactions;
    mapping(uint256 => mapping(address => bool)) public confirmations;
    uint256 private _lock = 1;

    event Deposit(address indexed sender, uint256 amount, uint256 balance);
    event Submission(uint256 indexed transactionId);
    event Confirmation(address indexed sender, uint256 indexed transactionId);
    event Revocation(address indexed sender, uint256 indexed transactionId);
    event Execution(uint256 indexed transactionId);
    event OwnerReplaced(address indexed oldOwner, address indexed newOwner);
    event SuperAdminTransferred(address indexed previousAdmin, address indexed newAdmin);

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Error: Not an authorized sovereign owner");
        _;
    }

    modifier onlySuperAdmin() {
        require(msg.sender == superAdmin, "Error: Only Founder SuperAdmin can modify signers");
        _;
    }

    modifier nonReentrant() {
        require(_lock == 1, "Error: Reentrant call");
        _lock = 2;
        _;
        _lock = 1;
    }

    constructor(address[] memory _owners, uint256 _required) {
        require(_owners.length > 0, "Owners required");
        require(_required > 0 && _required <= _owners.length, "Invalid required confirmations");
        superAdmin = msg.sender;
        requiredSignatures = _required;

        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), "Invalid owner address");
            require(!isOwner[owner], "Owner address must be unique");
            isOwner[owner] = true;
            owners.push(owner);
        }
    }

    receive() external payable {
        if (msg.value > 0) {
            emit Deposit(msg.sender, msg.value, address(this).balance);
        }
    }

    function replaceOwner(address oldOwner, address newOwner) external onlySuperAdmin {
        require(isOwner[oldOwner], "Old address is not a current signer");
        require(newOwner != address(0) && !isOwner[newOwner], "Invalid or duplicate new signer");

        for (uint256 i = 0; i < owners.length; i++) {
            if (owners[i] == oldOwner) {
                owners[i] = newOwner;
                break;
            }
        }
        isOwner[oldOwner] = false;
        isOwner[newOwner] = true;
        emit OwnerReplaced(oldOwner, newOwner);
    }

    function transferSuperAdmin(address newSuperAdmin) external onlySuperAdmin {
        require(newSuperAdmin != address(0), "Invalid address");
        emit SuperAdminTransferred(superAdmin, newSuperAdmin);
        superAdmin = newSuperAdmin;
    }

    function submitTransaction(address destination, uint256 value, bytes calldata data) 
        external onlyOwner returns (uint256 transactionId) 
    {
        require(destination != address(0), "Invalid destination address");
        transactionId = transactions.length;
        transactions.push(Transaction(destination, value, data, false, 0));
        emit Submission(transactionId);
        confirmTransaction(transactionId);
    }

    function confirmTransaction(uint256 transactionId) public onlyOwner {
        require(transactionId < transactions.length, "Transaction does not exist");
        require(!transactions[transactionId].executed, "Transaction already executed");
        require(!confirmations[transactionId][msg.sender], "Already confirmed by this key");
        
        confirmations[transactionId][msg.sender] = true;
        transactions[transactionId].signatureCount++;
        emit Confirmation(msg.sender, transactionId);
        
        if (transactions[transactionId].signatureCount >= requiredSignatures) {
            executeTransaction(transactionId);
        }
    }

    function revokeConfirmation(uint256 transactionId) external onlyOwner {
        require(transactionId < transactions.length, "Transaction does not exist");
        require(!transactions[transactionId].executed, "Transaction already executed");
        require(confirmations[transactionId][msg.sender], "Not confirmed by this key");

        confirmations[transactionId][msg.sender] = false;
        transactions[transactionId].signatureCount--;
        emit Revocation(msg.sender, transactionId);
    }

    function executeTransaction(uint256 transactionId) internal nonReentrant {
        Transaction storage txn = transactions[transactionId];
        require(!txn.executed && txn.signatureCount >= requiredSignatures, "Cannot execute");

        txn.executed = true;
        (bool success, ) = txn.destination.call{value: txn.value}(txn.data);
        require(success, "Transaction execution failed");
        emit Execution(transactionId);
    }

    function getOwners() external view returns (address[] memory) { return owners; }
    function getTransactionCount() external view returns (uint256) { return transactions.length; }
}
