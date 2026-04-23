// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";

contract VulnerableVaultTest is Test {
    VulnerableVault internal vault;
    address internal alice = makeAddr("alice");

    function setUp() public {
        vault = new VulnerableVault();
        vm.deal(alice, 1000 ether);
    }

    function test_depositSingleUser() public {
        vm.prank(alice);
        vault.deposit{value: 1 ether}();
        assertEq(vault.getBalance(alice), 1 ether);
    }

    function test_withdrawReducesBalance() public {
        vm.prank(alice);
        vault.deposit{value: 5 ether}();

        vm.prank(alice);
        vault.withdraw(2 ether);

        assertEq(vault.getBalance(alice), 3 ether);
    }

    // EXPECTED: fuzzer finds counterexample — second deposit overwrites the first
    function testFuzz_depositAccumulates(uint96 firstAmount, uint96 secondAmount) public {
        vm.assume(firstAmount > 0);
        vm.assume(secondAmount > 0);

        vm.deal(alice, uint256(firstAmount) + uint256(secondAmount));

        vm.prank(alice);
        vault.deposit{value: firstAmount}();

        vm.prank(alice);
        vault.deposit{value: secondAmount}();

        assertEq(
            vault.getBalance(alice),
            uint256(firstAmount) + uint256(secondAmount),
            "deposit did not accumulate"
        );
    }

    function testFuzz_withdrawRespectsSingleDeposit(uint96 depositAmount, uint96 withdrawAmount) public {
        vm.assume(depositAmount > 0);
        uint256 bounded = bound(withdrawAmount, 0, depositAmount);

        vm.deal(alice, depositAmount);
        vm.prank(alice);
        vault.deposit{value: depositAmount}();

        vm.prank(alice);
        vault.withdraw(bounded);

        assertEq(vault.getBalance(alice), uint256(depositAmount) - bounded);
    }
}
