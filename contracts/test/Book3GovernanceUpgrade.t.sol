// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {TimelockController} from "openzeppelin-contracts/contracts/governance/TimelockController.sol";

import {BookGovernor} from "../src/BookGovernor.sol";
import {BookIPToken} from "../src/BookIPToken.sol";
import {BookProtocolVault} from "../src/BookProtocolVault.sol";
import {BookRegistryV1} from "../src/BookRegistryV1.sol";
import {BookRegistryV2} from "../src/BookRegistryV2.sol";
import {RevenueMath} from "../src/RevenueMath.sol";
import {MockPaymentToken} from "./mocks/MockPaymentToken.sol";

contract Book3GovernanceUpgradeTest is Test {
    address internal admin = address(0xA11CE);
    address internal voter = address(0xB0B);
    address internal outsider = address(0xBAD);

    function testGovernorRunsProposeVoteQueueExecuteLifecycle() public {
        MockPaymentToken payment = new MockPaymentToken();
        BookIPToken voteToken = new BookIPToken("Book Vote", "BVOTE", 1_000 ether, admin, admin);

        vm.startPrank(admin);
        voteToken.mint(voter, 1_000 ether);
        voteToken.enableTransfers();
        vm.stopPrank();

        vm.prank(voter);
        voteToken.delegate(voter);
        vm.roll(block.number + 1);

        address[] memory proposers = new address[](0);
        address[] memory executors = new address[](1);
        executors[0] = address(0);
        TimelockController timelock = new TimelockController(2 days, proposers, executors, admin);
        BookGovernor governor = new BookGovernor(voteToken, timelock, 1, 5, 1 ether, 4);

        vm.startPrank(admin);
        timelock.grantRole(timelock.PROPOSER_ROLE(), address(governor));
        timelock.grantRole(timelock.CANCELLER_ROLE(), address(governor));
        timelock.renounceRole(timelock.DEFAULT_ADMIN_ROLE(), admin);
        vm.stopPrank();

        BookProtocolVault vault = new BookProtocolVault(payment, address(timelock));

        address[] memory targets = new address[](1);
        uint256[] memory values = new uint256[](1);
        bytes[] memory calldatas = new bytes[](1);
        string memory description = "Pause protocol vault";

        targets[0] = address(vault);
        values[0] = 0;
        calldatas[0] = abi.encodeCall(BookProtocolVault.pause, ());

        vm.prank(voter);
        uint256 proposalId = governor.propose(targets, values, calldatas, description);

        vm.roll(block.number + governor.votingDelay() + 1);
        assertEq(uint8(governor.state(proposalId)), 1); // Active

        vm.prank(voter);
        governor.castVote(proposalId, 1);

        vm.roll(block.number + governor.votingPeriod() + 1);
        assertEq(uint8(governor.state(proposalId)), 4); // Succeeded

        bytes32 descriptionHash = keccak256(bytes(description));
        governor.queue(targets, values, calldatas, descriptionHash);
        assertEq(uint8(governor.state(proposalId)), 5); // Queued

        vm.warp(block.timestamp + timelock.getMinDelay() + 1);
        governor.execute(targets, values, calldatas, descriptionHash);

        assertEq(uint8(governor.state(proposalId)), 7); // Executed
        assertTrue(vault.paused());
    }

    function testUUPSRegistryUpgradePreservesStorageAndAddsV2Function() public {
        BookRegistryV1 implementationV1 = new BookRegistryV1();
        bytes memory initData = abi.encodeCall(BookRegistryV1.initialize, (admin));
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementationV1), initData);
        BookRegistryV1 registryV1 = BookRegistryV1(address(proxy));

        vm.prank(admin);
        uint256 firstBookId = registryV1.registerBook(address(0xCAFE));

        assertEq(firstBookId, 1);
        assertEq(registryV1.bookCount(), 1);
        assertEq(registryV1.campaignOf(1), address(0xCAFE));
        assertEq(registryV1.version(), 1);

        BookRegistryV2 implementationV2 = new BookRegistryV2();

        vm.prank(outsider);
        vm.expectRevert(BookRegistryV1.BookRegistry__Unauthorized.selector);
        registryV1.upgradeToAndCall(address(implementationV2), "");

        vm.prank(admin);
        registryV1.upgradeToAndCall(address(implementationV2), "");

        BookRegistryV2 registryV2 = BookRegistryV2(address(proxy));
        assertEq(registryV2.version(), 2);
        assertEq(registryV2.bookCount(), 1);
        assertEq(registryV2.campaignOf(1), address(0xCAFE));

        vm.prank(admin);
        uint256 secondBookId = registryV2.registerBookWithMetadata(address(0xBEEF), keccak256("metadata"));

        assertEq(secondBookId, 2);
        assertEq(registryV2.campaignOf(2), address(0xBEEF));
    }

    function testRevenueMathYulMatchesSolidityAndUsesLessOrEqualGas() public {
        RevenueMath math = new RevenueMath();
        uint256 totalRevenue = 12_345 ether;
        uint256 holderBalance = 321 ether;
        uint256 totalSupply = 1_000 ether;

        uint256 solidityGasBefore = gasleft();
        uint256 solidityShare = math.shareSolidity(totalRevenue, holderBalance, totalSupply);
        uint256 solidityGasUsed = solidityGasBefore - gasleft();

        uint256 yulGasBefore = gasleft();
        uint256 yulShare = math.shareYul(totalRevenue, holderBalance, totalSupply);
        uint256 yulGasUsed = yulGasBefore - gasleft();

        assertEq(yulShare, solidityShare);
        assertLe(yulGasUsed, solidityGasUsed);
    }

    function testRevenueMathYulMatchesSolidityFuzz(uint128 totalRevenue, uint128 holderBalance, uint128 totalSupply)
        public
    {
        vm.assume(totalSupply > 0);
        RevenueMath math = new RevenueMath();

        assertEq(
            math.shareYul(totalRevenue, holderBalance, totalSupply),
            math.shareSolidity(totalRevenue, holderBalance, totalSupply)
        );
    }
}
