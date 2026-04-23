// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {InvariantPool} from "../src/InvariantPool.sol";

contract InvariantPoolTest is Test {
    InvariantPool internal pool;

    function setUp() public {
        pool = new InvariantPool();
        // TODO: implementar handler e invariantes seguindo o tutorial
    }

    function test_placeholder() public view {
        assertEq(pool.totalShares(), 0);
    }
}
