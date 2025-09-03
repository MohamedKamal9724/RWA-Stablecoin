// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title IComplianceManager
/// @notice Interface for the ComplianceManager contract.
interface IComplianceManager {
    /// @notice Checks if an address is whitelisted.
    /// @param user The address to check.
    /// @return bool True if the user is whitelisted, false otherwise.
    function isWhitelisted(address user) external view returns (bool);
}
