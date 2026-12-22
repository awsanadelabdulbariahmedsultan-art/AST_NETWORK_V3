// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/**
 * @title Awsan Sultan Token (AST)
 * @author Eng. Awsan Adel Abdulbari Ahmed Sultan
 * @notice Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN
 * @dev Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3
 */

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract ASTToken is ERC20, ERC20Permit, Ownable {
    string public constant CREATOR = "Eng. Awsan Adel Abdulbari Ahmed Sultan";
    string public constant CONTACT = "YEMEN | +967777852433 | +967776633003 | awsan.sultan@gmail.com";
    string public constant IP_REGISTRATION = "Intellectual Property & Software Rights Registered - ID 01010305468 / YEMEN";
    string public constant OFFICIAL_REPO = "https://github.com/awsanadelabdulbariahmedsultan-art/AST_NETWORK_V3";
    string public constant GOLD_BACKING_NOTE = "Gold-Indexed Sovereign Utility Token: 100 AST = 1 Gram Pure Gold (Target: 90,419,930 Grams)";
    
    uint256 public constant AST_SUPPLY = 9041993000 * 10**18;
    uint256 public constant GOLD_GRAMS_TARGET = 90419930;
    uint256 public constant AST_PER_GOLD_GRAM = 100;
    
    bool public paused = false;

    event SystemPauseStateChanged(bool isPaused);

    constructor(
        string memory _name,
        string memory _symbol,
        uint256,
        uint256,
        address _admin
    ) 
        ERC20(bytes(_name).length > 0 ? _name : "Awsan Sultan Token", bytes(_symbol).length > 0 ? _symbol : "AST") 
        ERC20Permit(bytes(_name).length > 0 ? _name : "Awsan Sultan Token") 
        Ownable(_admin != address(0) ? _admin : msg.sender) 
    {
        _mint(_admin != address(0) ? _admin : msg.sender, AST_SUPPLY);
    }

    function setPaused(bool _state) external onlyOwner {
        paused = _state;
        emit SystemPauseStateChanged(_state);
    }

    function _update(address from, address to, uint256 value) internal override(ERC20) {
        require(!paused, "AST: System is paused for security maintenance");
        super._update(from, to, value);
    }

    function contractURI() public pure returns (string memory) {
        return OFFICIAL_REPO;
    }
}
