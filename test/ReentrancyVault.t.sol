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
        vm.deal(victim, 100 ether);
        vm.deal(address(this), 100 ether);
    }

    function test_placeholder() public {
        // TODO: implementar testes de fuzzing seguindo o tutorial
    }
}
