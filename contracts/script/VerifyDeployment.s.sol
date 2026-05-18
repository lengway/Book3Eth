// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {TimelockController} from "openzeppelin-contracts/contracts/governance/TimelockController.sol";

import {BookFactory} from "../src/BookFactory.sol";
import {BookGovernor} from "../src/BookGovernor.sol";
import {BookIPToken} from "../src/BookIPToken.sol";
import {BookProtocolVault} from "../src/BookProtocolVault.sol";
import {BookRegistryV1} from "../src/BookRegistryV1.sol";
import {PriceOracleAdapter} from "../src/PriceOracleAdapter.sol";

contract VerifyDeployment is Script {
    function run() external view {
        BookFactory factory = BookFactory(vm.envAddress("BOOK_FACTORY"));
        BookProtocolVault protocolVault = BookProtocolVault(vm.envAddress("PROTOCOL_VAULT"));
        PriceOracleAdapter oracle = PriceOracleAdapter(vm.envAddress("PRICE_ORACLE_ADAPTER"));
        BookRegistryV1 registry = BookRegistryV1(vm.envAddress("REGISTRY_PROXY"));
        BookIPToken governanceToken = BookIPToken(vm.envAddress("GOVERNANCE_TOKEN"));
        TimelockController timelock = TimelockController(payable(vm.envAddress("TIMELOCK")));
        BookGovernor governor = BookGovernor(payable(vm.envAddress("GOVERNOR")));

        require(address(factory.paymentToken()) != address(0), "factory payment token missing");
        require(address(factory.accessNFT()) != address(0), "access nft missing");
        require(address(factory.revenueVault()) != address(0), "revenue vault missing");
        require(protocolVault.owner() == address(timelock), "protocol vault owner is not timelock");
        require(registry.upgradeAuthority() == address(timelock), "registry authority is not timelock");
        require(address(oracle.feed()) != address(0), "oracle feed missing");
        require(governanceToken.totalSupply() > 0, "governance token supply missing");
        require(governor.timelock() == address(timelock), "governor timelock mismatch");
        require(timelock.hasRole(timelock.PROPOSER_ROLE(), address(governor)), "governor proposer role missing");
        require(timelock.hasRole(timelock.CANCELLER_ROLE(), address(governor)), "governor canceller role missing");
        require(timelock.getMinDelay() > 0, "timelock delay missing");

        console2.log("Deployment verification passed.");
        console2.log("Factory:", address(factory));
        console2.log("Governor:", address(governor));
        console2.log("Timelock:", address(timelock));
    }
}
