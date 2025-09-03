// SPDX-License-Identifier: MIT

pragma solidity 0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

import {IComplianceManager} from "./Interfaces.sol";

/// @title WhitelistToken - ERC20 Token with Whitelist, Transfer Fee, Mint Cap, and Pause

contract WhitelistToken is ERC20, AccessControl, Pausable {
    // Custom errors

    error NotWhitelisted(address user);

    error InitialSupplyCapCannotBeZero();

    error MintCapExceeded(uint256 cap, uint256 currentSupply, uint256 attemptedAmount);

    error FeeTooHigh(uint256 feePercentage);

    error FeeRecipientIsZero();

    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    bytes32 public constant WHITELIST_ADMIN_ROLE = keccak256("WHITELIST_ADMIN_ROLE");

    uint256 public constant FEE_DENOMINATOR = 10_000;

    uint256 private constant MAX_TRANSFER_FEE = 100; // 1%

    uint256 private immutable _cap;

    address private immutable _complianceManager;

    uint256 private immutable _transferFee;

    address private immutable _feeRecipient;

    constructor(
        string memory name,
        string memory symbol,
        uint256 initialCap,
        address complianceManagerAddress,
        uint256 initialTransferFee,
        address initialFeeRecipient
    ) ERC20(name, symbol) {
        if (initialCap == 0) revert InitialSupplyCapCannotBeZero();

        if (initialTransferFee > MAX_TRANSFER_FEE) revert FeeTooHigh(initialTransferFee);

        if (initialFeeRecipient == address(0)) revert FeeRecipientIsZero();

        _cap = initialCap;

        _complianceManager = complianceManagerAddress;

        _transferFee = initialTransferFee;

        _feeRecipient = initialFeeRecipient;

        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);

        _grantRole(MINTER_ROLE, msg.sender);

        _grantRole(PAUSER_ROLE, msg.sender);

        _grantRole(WHITELIST_ADMIN_ROLE, msg.sender);
    }

    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        if (paused()) revert EnforcedPause();

        if (totalSupply() + amount > _cap) {
            revert MintCapExceeded(_cap, totalSupply(), amount);
        }

        _checkWhitelisted(to);

        _mint(to, amount);
    }

    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    function _checkWhitelisted(address user) internal view {
        if (!IComplianceManager(_complianceManager).isWhitelisted(user)) {
            revert NotWhitelisted(user);
        }
    }

    function transfer(address to, uint256 amount) public override returns (bool) {
        if (paused()) revert EnforcedPause();

        _checkWhitelisted(msg.sender);

        _checkWhitelisted(to);

        uint256 feeAmount = (amount * _transferFee) / FEE_DENOMINATOR;

        if (feeAmount > 0) {
            super._transfer(msg.sender, _feeRecipient, feeAmount);
        }

        super._transfer(msg.sender, to, amount - feeAmount);

        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        if (paused()) revert EnforcedPause();

        _checkWhitelisted(from);

        _checkWhitelisted(to);

        uint256 feeAmount = (amount * _transferFee) / FEE_DENOMINATOR;

        if (feeAmount > 0) {
            super._transfer(from, _feeRecipient, feeAmount);
        }

        super._transfer(from, to, amount - feeAmount);

        uint256 currentAllowance = allowance(from, msg.sender);

        require(currentAllowance >= amount, "ERC20: transfer amount exceeds allowance");

        _approve(from, msg.sender, currentAllowance - amount);

        return true;
    }

    // --- View getters ---

    function cap() public view returns (uint256) {
        return _cap;
    }

    function complianceManager() public view returns (address) {
        return _complianceManager;
    }

    function transferFee() public view returns (uint256) {
        return _transferFee;
    }

    function feeRecipient() public view returns (address) {
        return _feeRecipient;
    }
}
