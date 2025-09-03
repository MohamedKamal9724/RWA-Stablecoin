// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";

import {WhitelistToken} from "../src/WhitelistToken.sol";

import {ComplianceManager} from "../src/ComplianceManager.sol";

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";

contract WhitelistTokenTest is Test {
    WhitelistToken t;

    ComplianceManager cm;

    address public deployer;

    address public alice = makeAddr("alice");

    address public bob = makeAddr("bob");

    address public feeRecipient = makeAddr("feeRecipient");

    function setUp() public {
        deployer = makeAddr("deployer");

        vm.startPrank(deployer);

        cm = new ComplianceManager();

        cm.setWhitelist(deployer, true);

        cm.setWhitelist(alice, true);

        cm.setWhitelist(bob, true);

        cm.setWhitelist(feeRecipient, true);

        uint256 cap = 1_000_000 * 1e18;

        uint256 transferFeeBps = 10; // 0.10% in bps

        t = new WhitelistToken("RWA Mini", "RWAM", cap, address(cm), transferFeeBps, feeRecipient);

        vm.stopPrank();
    }

    // --- Core Functionality Tests ---

    function testMintAndTransferWhitelisted_WithFee() public {
        vm.prank(deployer);

        t.mint(alice, 10 ether);

        uint256 transferAmount = 5 ether;

        uint256 feeAmount = (transferAmount * t.transferFee()) / t.FEE_DENOMINATOR();

        uint256 amountBobReceives = transferAmount - feeAmount;

        vm.prank(alice);

        t.transfer(bob, transferAmount);

        assertEq(t.balanceOf(bob), amountBobReceives);

        assertEq(t.balanceOf(feeRecipient), feeAmount);

        assertEq(t.balanceOf(alice), 10 ether - transferAmount);
    }

    function testRevert_NotWhitelistedOnMint() public {
        address evil = makeAddr("evil");

        vm.prank(deployer);

        vm.expectRevert(abi.encodeWithSelector(WhitelistToken.NotWhitelisted.selector, evil));

        t.mint(evil, 1);
    }

    function testRevert_NotWhitelistedOnTransfer_Recipient() public {
        vm.prank(deployer);

        t.mint(alice, 1 ether);

        address evil2 = makeAddr("evil2");

        vm.prank(deployer);

        cm.batchSetWhitelist(_asArray(evil2), false);

        vm.prank(alice);

        vm.expectRevert(abi.encodeWithSelector(WhitelistToken.NotWhitelisted.selector, evil2));

        t.transfer(evil2, 1);
    }

    function testRevert_NotWhitelistedOnTransfer_Sender() public {
        vm.prank(deployer);

        t.mint(alice, 1 ether);

        vm.prank(deployer);

        cm.setWhitelist(alice, false);

        vm.prank(alice);

        vm.expectRevert(abi.encodeWithSelector(WhitelistToken.NotWhitelisted.selector, alice));

        t.transfer(bob, 1);
    }

    // --- Pause Policy Tests ---

    function testRevert_TransferWhilePaused() public {
        vm.prank(deployer);

        t.mint(alice, 1 ether);

        vm.prank(deployer);

        t.pause();

        vm.prank(alice);

        vm.expectRevert(Pausable.EnforcedPause.selector);

        t.transfer(bob, 1);
    }

    function testRevert_MintWhilePaused() public {
        vm.prank(deployer);

        t.pause();

        vm.prank(deployer);

        vm.expectRevert(Pausable.EnforcedPause.selector);

        t.mint(alice, 1);
    }

    function testBurn_SucceedsWhilePaused() public {
        vm.prank(deployer);

        t.mint(alice, 10 ether);

        vm.prank(deployer);

        t.pause();

        vm.prank(alice);

        t.burn(2 ether);

        assertEq(t.balanceOf(alice), 8 ether);
    }

    // --- Access Control Tests ---

    function testBatchSetWhitelist() public {
        address[] memory users = new address[](3);

        users[0] = makeAddr("user1");

        users[1] = makeAddr("user2");

        users[2] = makeAddr("user3");

        vm.prank(deployer);

        cm.batchSetWhitelist(users, true);

        assertTrue(cm.isWhitelisted(users[0]));

        assertTrue(cm.isWhitelisted(users[1]));

        assertTrue(cm.isWhitelisted(users[2]));
    }

    function testRevert_BatchSetWhitelistNotOwner() public {
        address[] memory users = new address[](1);

        users[0] = makeAddr("userA");

        address notOwner = makeAddr("nonOwner");

        vm.prank(notOwner);

        vm.expectRevert(abi.encodeWithSelector(bytes4(keccak256("OwnableUnauthorizedAccount(address)")), notOwner));

        cm.batchSetWhitelist(users, true);
    }

    // --- Constructor & Cap Tests ---

    function testConstructorWhitelistsOwner() public {
        assertTrue(cm.isWhitelisted(deployer));
    }

    function testMintUpToCap() public {
        uint256 cap = t.cap();

        vm.prank(deployer);

        t.mint(deployer, cap);

        assertEq(t.totalSupply(), cap);
    }

    function testRevert_MintOverCap() public {
        uint256 cap = t.cap();

        vm.prank(deployer);

        t.mint(deployer, cap);

        vm.prank(deployer);

        vm.expectRevert(abi.encodeWithSelector(WhitelistToken.MintCapExceeded.selector, cap, cap, 1));

        t.mint(deployer, 1);
    }

    function testRevert_NonPauserCannotPause() public {
        address nonPauser = makeAddr("nonPauser");

        vm.prank(nonPauser);

        vm.expectRevert();

        t.pause();
    }

    function testRevert_ZeroCapInConstructor() public {
        vm.prank(deployer);

        vm.expectRevert(abi.encodeWithSelector(WhitelistToken.InitialSupplyCapCannotBeZero.selector));

        new WhitelistToken("Bad Token", "BAD", 0, address(cm), 10, feeRecipient);
    }

    // --- Helpers ---

    function _asArray(address a) internal pure returns (address[] memory arr) {
        arr = new address[](1);

        arr[0] = a;
    }
}
