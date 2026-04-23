// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Test} from "forge-std/Test.sol";
import {InvariantPool} from "../../src/InvariantPool.sol";

contract InvariantPoolHandler is Test {
    InvariantPool public pool;
    address[] public actors;
    uint256 public constant NUM_ACTORS = 5;

    uint256 public depositCalls;
    uint256 public withdrawCalls;
    uint256 public transferCalls;
    uint256 public transferToZeroCalls;

    constructor(InvariantPool _pool) {
        pool = _pool;
        for (uint256 i = 0; i < NUM_ACTORS; i++) {
            address a = makeAddr(string.concat("actor_", vm.toString(i)));
            actors.push(a);
            vm.deal(a, 1_000 ether);
        }
    }

    function deposit(uint256 actorSeed, uint96 amount) external {
        address actor = actors[actorSeed % NUM_ACTORS];
        uint256 value = bound(amount, 1, 100 ether);
        if (actor.balance < value) return;
        vm.prank(actor);
        pool.deposit{value: value}();
        depositCalls++;
    }

    function withdraw(uint256 actorSeed, uint256 sharesAmount) external {
        address actor = actors[actorSeed % NUM_ACTORS];
        uint256 actorShares = pool.shares(actor);
        if (actorShares == 0 || pool.totalShares() == 0) return;
        uint256 value = bound(sharesAmount, 1, actorShares);
        vm.prank(actor);
        pool.withdraw(value);
        withdrawCalls++;
    }

    function transfer(uint256 fromSeed, uint256 toSeed, uint256 amount) external {
        address from = actors[fromSeed % NUM_ACTORS];
        uint256 fromShares = pool.shares(from);
        if (fromShares == 0) return;
        uint256 value = bound(amount, 1, fromShares);

        address to;
        if (toSeed % 7 == 0) {
            to = address(0);
            transferToZeroCalls++;
        } else {
            to = actors[toSeed % NUM_ACTORS];
        }

        vm.prank(from);
        pool.transfer(to, value);
        transferCalls++;
    }

    function getActors() external view returns (address[] memory) {
        return actors;
    }
}
