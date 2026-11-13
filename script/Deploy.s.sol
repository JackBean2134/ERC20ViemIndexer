// script/Deploy.s.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/BaseERC20.sol";
import "../src/TokenBankV2.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // 1. 部署代币，名字MyToken，符号MT，铸造10000个
        BaseERC20 token = new BaseERC20("MyToken", "MT", 10000);
        console.log("BaseERC20 deployed at:", address(token));

        // 2. 部署TokenBankV2，传入代币地址
        TokenBankV2 bankV2 = new TokenBankV2(address(token));
        console.log("TokenBankV2 deployed at:", address(bankV2));

        vm.stopBroadcast();
    }
}
