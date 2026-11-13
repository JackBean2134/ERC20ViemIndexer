// script/SimTransfer.s.sol
// SPDX-License-Identifier: MIT
/*1. Alice（部署者）普通 transfer 转给 Bob
2. Alice transferWithCallback 转给 TokenBankV2（触发回调存款 */
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "src/BaseERC20.sol";
import "src/TokenBankV2.sol";

contract SimTransferScript is Script {
    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        address alice = vm.addr(pk);
        address bob = makeAddr("bob"); // 虚拟用户bob

        // ========= 这里替换成你刚才部署打印出来的地址 =========
        address tokenAddr = 0x5FbDB2315678afecb367f032d93F642f64180aa3;
        address bankV2Addr = 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512;
        // =====================================================

        BaseERC20 token = BaseERC20(tokenAddr);
        TokenBankV2 bankV2 = TokenBankV2(bankV2Addr);

        vm.startBroadcast(pk);

        // 交易1：普通转账 alice -> bob 100 MT
        token.transfer(bob, 100 ether);
        console.log(" tx1: alice transfer to bob 100 MT");

        // 交易2：transferWithCallback 存入 bankV2，触发tokensReceived回调
        token.transferWithCallback(address(bankV2), 200 ether);
        console.log("tx2: alice transferWithCallback to bankV2 200 MT");

        vm.stopBroadcast();
    }
}
