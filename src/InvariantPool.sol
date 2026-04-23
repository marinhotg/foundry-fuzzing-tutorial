// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

contract InvariantPool {
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        uint256 poolBalanceBefore = address(this).balance - msg.value;
        uint256 minted = totalShares == 0
            ? msg.value
            : (msg.value * totalShares) / poolBalanceBefore;
        require(minted > 0, "zero shares minted");
        shares[msg.sender] += minted;
        totalShares += minted;
    }

    function withdraw(uint256 sharesAmount) external {
        require(shares[msg.sender] >= sharesAmount, "insufficient shares");
        uint256 payout = (sharesAmount * address(this).balance) / totalShares;
        shares[msg.sender] -= sharesAmount;
        totalShares -= sharesAmount;
        (bool ok, ) = msg.sender.call{value: payout}("");
        require(ok, "transfer failed");
    }

    function transfer(address to, uint256 amount) external {
        require(shares[msg.sender] >= amount, "insufficient shares");
        shares[msg.sender] -= amount;
        shares[to] += amount;
    }
}
