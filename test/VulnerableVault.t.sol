// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {VulnerableVault} from "../src/VulnerableVault.sol";

contract VulnerableVaultTest is Test {
    VulnerableVault internal vault;
    address internal alice = makeAddr("alice");

    function setUp() public {
        vault = new VulnerableVault();
        vm.deal(alice, 100 ether);
    }

    function test_placeholder() public {
        // TODO: implementar testes de fuzzing seguindo o tutorial
    }
}
