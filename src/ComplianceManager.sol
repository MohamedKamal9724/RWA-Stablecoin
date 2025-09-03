// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title ComplianceManager
/// @author Mohamed Kamal
/// @notice Manages an address whitelist for compliance purposes, controlled by a single owner.
contract ComplianceManager is Ownable {
    // --- State Variables ---
    mapping(address => bool) private _whitelist;

    // --- Events ---
    event WhitelistUpdated(address indexed user, bool allowed);
    event BatchWhitelistUpdated(address[] users, bool allowed);

    /// @dev The deployer is set as the initial owner.
    constructor() Ownable(msg.sender) {}

    // --- External Functions ---

    /// @notice Adds or removes a single address from the whitelist.
    /// @dev Can only be called by the owner.
    /// @param user The address to update.
    /// @param allowed True to add to whitelist, false to remove.
    function setWhitelist(address user, bool allowed) external onlyOwner {
        _whitelist[user] = allowed;
        emit WhitelistUpdated(user, allowed);
    }

    /// @notice Adds or removes multiple addresses from the whitelist in a single transaction.
    /// @dev Can only be called by the owner. Emits a single event for gas efficiency.
    /// @param users An array of addresses to update.
    /// @param allowed True to add all to whitelist, false to remove all.
    function batchSetWhitelist(address[] calldata users, bool allowed) external onlyOwner {
        for (uint256 i = 0; i < users.length; i++) {
            _whitelist[users[i]] = allowed;
        }
        emit BatchWhitelistUpdated(users, allowed);
    }

    // --- View Functions ---

    /// @notice Checks if an address is currently on the whitelist.
    /// @param user The address to check.
    /// @return bool True if the user is whitelisted, false otherwise.
    function isWhitelisted(address user) external view returns (bool) {
        return _whitelist[user];
    }
}
