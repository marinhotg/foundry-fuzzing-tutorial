// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {InvariantPool} from "../src/InvariantPool.sol";
import {InvariantPoolHandler} from "./handlers/InvariantPoolHandler.sol";

contract InvariantPoolTest is Test {
    InvariantPool internal pool;
    InvariantPoolHandler internal handler;

    function setUp() public {
        pool = new InvariantPool();
        handler = new InvariantPoolHandler(pool);

        bytes4[] memory selectors = new bytes4[](3);
        selectors[0] = InvariantPoolHandler.deposit.selector;
        selectors[1] = InvariantPoolHandler.withdraw.selector;
        selectors[2] = InvariantPoolHandler.transfer.selector;

        targetSelector(FuzzSelector({addr: address(handler), selectors: selectors}));
        targetContract(address(handler));
    }

    // EXPECTED: invariant broken after a transfer to address(0)
    function invariant_sharesAccounting() public view {
        address[] memory actors = handler.getActors();
        uint256 sum;
        for (uint256 i = 0; i < actors.length; i++) {
            sum += pool.shares(actors[i]);
        }
        assertEq(sum, pool.totalShares(), "actor shares do not sum to totalShares");
    }

    function invariant_callSummary() public view {
        assertTrue(
            handler.depositCalls() + handler.withdrawCalls() + handler.transferCalls() >= 0
        );
    }

    // Unit test demonstrando o ETH que fica preso no pool
    function test_transferToZeroLocksEther() public {
        address alice = makeAddr("alice");
        vm.deal(alice, 100 ether);

        vm.prank(alice);
        pool.deposit{value: 10 ether}();
        uint256 aliceShares = pool.shares(alice);

        vm.prank(alice);
        pool.transfer(address(0), aliceShares);

        assertEq(pool.shares(alice), 0);
        assertEq(pool.totalShares(), aliceShares, "totalShares not decremented");
        assertEq(address(pool).balance, 10 ether, "ETH stuck behind zombie shares");
    }
}
