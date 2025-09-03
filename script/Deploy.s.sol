// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {WhitelistToken} from "../src/WhitelistToken.sol";
import {ComplianceManager} from "../src/ComplianceManager.sol";

contract Deploy is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        string memory name = "RWA Mini";
        string memory symbol = "RWAM";
        uint256 cap = 1_000_000 * 1e18; // 1,000,000 tokens (18 decimals)

        // set your intended fee in bps (e.g. 10 = 0.10%)
        uint256 transferFeeBps = 10;

        vm.startBroadcast(deployerPrivateKey);

        ComplianceManager complianceManager = new ComplianceManager();
        // whitelist deployer so it can receive/mint/transfer
        complianceManager.setWhitelist(deployer, true);

        WhitelistToken token = new WhitelistToken(
            name,
            symbol,
            cap,
            address(complianceManager),
            transferFeeBps, // bps
            deployer
        );

        vm.stopBroadcast();

        console.log("ComplianceManager deployed at:", address(complianceManager));
        console.log("WhitelistToken deployed at:", address(token));
    }
}
