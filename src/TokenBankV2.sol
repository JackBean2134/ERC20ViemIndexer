// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./TokenBank.sol";
import "./IERC20TokensReceived.sol";

contract TokenBankV2 is TokenBank, IERC20TokensReceived {
    constructor(address _tokenAddr) TokenBank(_tokenAddr) {}

    // 屏蔽旧deposit
    function deposit(
        uint256 /*amount*/
    )
        external
        pure
        override
    {
        revert("TokenBankV2: please use transferWithCallback");
    }

    function tokensReceived(address from, uint256 value) external override returns (bool) {
        require(msg.sender == address(token), "TokenBankV2: only token contract can call");
        require(value > 0, "value can not be zero");
        userDeposits[from] += value;
        return true;
    }
}
