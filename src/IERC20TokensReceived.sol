// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20TokensReceived {
    function tokensReceived(address from, uint256 value) external returns (bool);
}
