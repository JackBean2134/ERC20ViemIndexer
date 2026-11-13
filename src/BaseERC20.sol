// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IERC20TokensReceived.sol";

contract BaseERC20 {
    string public name;
    string public symbol;
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(string memory _name, string memory _symbol, uint256 _mintAmount) {
        name = _name;
        symbol = _symbol;
        totalSupply = _mintAmount * 10 ** uint256(decimals);
        balances[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    function balanceOf(address owner) external view returns (uint256) {
        return balances[owner];
    }

    function transfer(address to, uint256 value) external returns (bool) {
        require(balances[msg.sender] >= value, "balance not enough");
        balances[msg.sender] -= value;
        balances[to] += value;
        emit Transfer(msg.sender, to, value);
        return true;
    }

    function approve(address spender, uint256 value) external returns (bool) {
        allowances[msg.sender][spender] = value;
        emit Approval(msg.sender, spender, value);
        return true;
    }

    function transferFrom(address from, address to, uint256 value) external returns (bool) {
        require(balances[from] >= value, "balance not enough");
        require(allowances[from][msg.sender] >= value, "allowance not enough");
        balances[from] -= value;
        balances[to] += value;
        allowances[from][msg.sender] -= value;
        emit Transfer(from, to, value);
        return true;
    }

    // ====== 核心扩展：带回调转账，给TokenBankV2用 ======
    function transferWithCallback(address to, uint256 value) external returns (bool) {
        require(balances[msg.sender] >= value, "balance not enough");
        balances[msg.sender] -= value;
        balances[to] += value;
        emit Transfer(msg.sender, to, value);

        // 如果接收方实现 IERC20TokensReceived，调用回调
        if (to.code.length > 0) {
            bool success = IERC20TokensReceived(to).tokensReceived(msg.sender, value);
            require(success, "tokensReceived callback failed");
        }
        return true;
    }
}
