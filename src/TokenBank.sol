// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IERC20TokensReceived.sol";

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function transfer(address to, uint256 value) external returns (bool);
}

contract TokenBank {
    mapping(address => uint256) public userDeposits;
    IERC20 public token;

    constructor(address _tokenAddr) {
        token = IERC20(_tokenAddr);
    }

    function deposit(uint256 amount) external virtual {
        require(amount > 0, "amount can not be zero");
        bool success = token.transferFrom(msg.sender, address(this), amount);
        require(success, "deposit failed");
        userDeposits[msg.sender] += amount;
    }

    function withdraw(uint256 amount) external {
        require(amount > 0, "amount can not be zero");
        require(userDeposits[msg.sender] >= amount, "insufficient deposit");
        userDeposits[msg.sender] -= amount;
        bool success = token.transfer(msg.sender, amount);
        require(success, "withdraw failed");
    }
}
