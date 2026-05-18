// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";

import {BookMarketFactory} from "../src/BookMarketFactory.sol";
import {MockPaymentToken} from "../test/mocks/MockPaymentToken.sol";

contract DeployMarketFactory is Script {
    function run() external returns (address marketFactory) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address paymentToken = vm.envOr("PAYMENT_TOKEN", address(0));

        vm.startBroadcast(deployerKey);

        if (paymentToken == address(0)) {
            MockPaymentToken mockPayment = new MockPaymentToken();
            mockPayment.mint(vm.addr(deployerKey), 10_000_000 ether);
            paymentToken = address(mockPayment);
        }

        marketFactory = address(new BookMarketFactory(MockPaymentToken(paymentToken)));

        vm.stopBroadcast();

        console2.log("BookMarketFactory:", marketFactory);
    }
}
