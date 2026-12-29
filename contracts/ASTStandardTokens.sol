// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract ASTLaunchedERC20 is ERC20, ERC20Burnable {
    uint8 private immutable _customDecimals;

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply_,
        uint8 decimals_,
        address recipient_
    ) ERC20(name_, symbol_) {
        require(recipient_ != address(0), "Invalid recipient");
        _customDecimals = decimals_;
        _mint(recipient_, initialSupply_);
    }

    function decimals() public view override returns (uint8) {
        return _customDecimals;
    }
}

contract ASTLaunchedMintableERC20 is ERC20, ERC20Burnable, ERC20Pausable, Ownable {
    uint8 private immutable _customDecimals;
    uint256 public immutable maxCap;

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply_,
        uint256 maxCap_,
        uint8 decimals_,
        address initialOwner_
    ) ERC20(name_, symbol_) Ownable(initialOwner_) {
        require(maxCap_ == 0 || initialSupply_ <= maxCap_, "Supply > cap");
        _customDecimals = decimals_;
        maxCap = maxCap_;
        if (initialSupply_ > 0) {
            _mint(initialOwner_, initialSupply_);
        }
    }

    function decimals() public view override returns (uint8) {
        return _customDecimals;
    }

    function mint(address to, uint256 amount) external onlyOwner {
        require(maxCap == 0 || totalSupply() + amount <= maxCap, "Exceeds cap");
        _mint(to, amount);
    }

    function pause() external onlyOwner { _pause(); }
    function unpause() external onlyOwner { _unpause(); }

    function _update(address from, address to, uint256 value)
        internal
        override(ERC20, ERC20Pausable)
    {
        super._update(from, to, value);
    }
}
