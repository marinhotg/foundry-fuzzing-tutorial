// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {ReentrancyVault, Attacker} from "../src/ReentrancyVault.sol";

contract ReentrancyVaultTest is Test {
    ReentrancyVault internal vault;
    Attacker internal attacker;
    address internal victim = makeAddr("victim");

    function setUp() public {
        vault = new ReentrancyVault();
        attacker = new Attacker(vault);
        vm.deal(victim, 1000 ether);
        vm.deal(address(this), 1000 ether);
    }

    function test_attackDrainsVault() public {
        vm.prank(victim);
        vault.deposit{value: 10 ether}();

        uint256 vaultBefore = address(vault).balance;
        attacker.attack{value: 1 ether}();

        assertGt(address(attacker).balance, 1 ether, "attacker should profit");
        assertLt(address(vault).balance, vaultBefore, "vault should be drained");
    }

    // EXPECTED: fuzzer finds counterexample — reentrancy breaks accounting
    function testFuzz_balanceConsistency(uint96 victimDeposit, uint96 attackerDeposit) public {
        uint256 vDep = bound(victimDeposit, 10 ether, 500 ether);
        uint256 aDep = bound(attackerDeposit, 1 ether, 50 ether);

        vm.deal(victim, vDep);
        vm.prank(victim);
        vault.deposit{value: vDep}();

        attacker.attack{value: aDep}();

        uint256 internalSum = vault.balances(victim) + vault.balances(address(attacker));
        assertEq(internalSum, address(vault).balance, "vault accounting diverges from ETH balance");
    }
}
