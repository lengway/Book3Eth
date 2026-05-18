// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console2} from "forge-std/Script.sol";
import {ERC1967Proxy} from "openzeppelin-contracts/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {TimelockController} from "openzeppelin-contracts/contracts/governance/TimelockController.sol";

import {BookFactory} from "../src/BookFactory.sol";
import {BookGovernor} from "../src/BookGovernor.sol";
import {BookIPToken} from "../src/BookIPToken.sol";
import {BookProtocolVault} from "../src/BookProtocolVault.sol";
import {BookRegistryV1} from "../src/BookRegistryV1.sol";
import {PriceOracleAdapter} from "../src/PriceOracleAdapter.sol";
import {RevenueMath} from "../src/RevenueMath.sol";
import {AggregatorV3Interface} from "../src/interfaces/AggregatorV3Interface.sol";
import {MockPaymentToken} from "../test/mocks/MockPaymentToken.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract DeployBook3 is Script {
    uint48 internal constant DEFAULT_VOTING_DELAY = 1 days;
    uint32 internal constant DEFAULT_VOTING_PERIOD = 1 weeks;
    uint256 internal constant DEFAULT_TIMELOCK_DELAY = 2 days;
    uint256 internal constant DEFAULT_QUORUM_NUMERATOR = 4;
    uint256 internal constant DEFAULT_PROPOSAL_THRESHOLD = 1 ether;
    uint256 internal constant DEFAULT_ORACLE_MAX_STALENESS = 1 days;
    uint256 internal constant DEFAULT_GOVERNANCE_SUPPLY = 1_000_000 ether;

    struct DeployConfig {
        uint256 deployerKey;
        address deployer;
        address paymentToken;
        address priceFeed;
        uint256 timelockDelay;
        uint48 votingDelay;
        uint32 votingPeriod;
        uint256 proposalThreshold;
        uint256 quorumNumerator;
        uint256 oracleMaxStaleness;
        bool renounceAdmin;
    }

    struct DeployedContracts {
        address factory;
        address accessNFT;
        address revenueVault;
        address protocolVault;
        address oracle;
        address revenueMath;
        address registryImplementation;
        address registryProxy;
        address governanceToken;
        address timelock;
        address governor;
    }

    function run() external returns (string memory deploymentJson) {
        DeployConfig memory config = _loadConfig();

        vm.startBroadcast(config.deployerKey);

        if (config.paymentToken == address(0)) {
            MockPaymentToken mockPayment = new MockPaymentToken();
            mockPayment.mint(config.deployer, 10_000_000 ether);
            config.paymentToken = address(mockPayment);
        }

        if (config.priceFeed == address(0)) {
            config.priceFeed = address(new MockV3Aggregator(8, 2_000e8));
        }

        DeployedContracts memory deployed = _deploy(config);

        vm.stopBroadcast();

        deploymentJson = _writeDeployment(config, deployed);

        console2.log("Book3 deployed. Deployment file:");
        console2.log(deploymentJson);
    }

    function _loadConfig() internal view returns (DeployConfig memory config) {
        config.deployerKey = vm.envUint("PRIVATE_KEY");
        config.deployer = vm.addr(config.deployerKey);
        config.paymentToken = vm.envOr("PAYMENT_TOKEN", address(0));
        config.priceFeed = vm.envOr("CHAINLINK_FEED", address(0));
        config.timelockDelay = vm.envOr("TIMELOCK_DELAY", DEFAULT_TIMELOCK_DELAY);
        config.votingDelay = uint48(vm.envOr("VOTING_DELAY", uint256(DEFAULT_VOTING_DELAY)));
        config.votingPeriod = uint32(vm.envOr("VOTING_PERIOD", uint256(DEFAULT_VOTING_PERIOD)));
        config.proposalThreshold = vm.envOr("PROPOSAL_THRESHOLD", DEFAULT_PROPOSAL_THRESHOLD);
        config.quorumNumerator = vm.envOr("QUORUM_NUMERATOR", DEFAULT_QUORUM_NUMERATOR);
        config.oracleMaxStaleness = vm.envOr("ORACLE_MAX_STALENESS", DEFAULT_ORACLE_MAX_STALENESS);
        config.renounceAdmin = vm.envOr("RENOUNCE_TIMELOCK_ADMIN", false);
    }

    function _deploy(DeployConfig memory config) internal returns (DeployedContracts memory deployed) {
        BookFactory factory = new BookFactory(MockPaymentToken(config.paymentToken), config.deployer);
        deployed.factory = address(factory);
        deployed.accessNFT = address(factory.accessNFT());
        deployed.revenueVault = address(factory.revenueVault());
        deployed.protocolVault = address(new BookProtocolVault(MockPaymentToken(config.paymentToken), config.deployer));
        deployed.oracle =
            address(new PriceOracleAdapter(AggregatorV3Interface(config.priceFeed), config.oracleMaxStaleness));
        deployed.revenueMath = address(new RevenueMath());

        BookRegistryV1 registryImplementation = new BookRegistryV1();
        bytes memory registryInit = abi.encodeCall(BookRegistryV1.initialize, (config.deployer));
        deployed.registryImplementation = address(registryImplementation);
        deployed.registryProxy = address(new ERC1967Proxy(deployed.registryImplementation, registryInit));

        deployed.governanceToken = _deployGovernanceToken(config.deployer);
        (deployed.timelock, deployed.governor) = _deployGovernor(config, deployed.governanceToken);
        _wireGovernance(config, deployed);
    }

    function _deployGovernanceToken(address deployer) internal returns (address) {
        BookIPToken governanceToken =
            new BookIPToken("Book3 Course Governance", "B3GOV", DEFAULT_GOVERNANCE_SUPPLY, deployer, deployer);
        governanceToken.mint(deployer, DEFAULT_GOVERNANCE_SUPPLY);
        governanceToken.enableTransfers();
        return address(governanceToken);
    }

    function _deployGovernor(DeployConfig memory config, address governanceToken)
        internal
        returns (address timelockAddress, address governorAddress)
    {
        address[] memory proposers = new address[](0);
        address[] memory executors = new address[](1);
        executors[0] = address(0);

        TimelockController timelock =
            new TimelockController(config.timelockDelay, proposers, executors, config.deployer);
        BookGovernor governor = new BookGovernor(
            BookIPToken(governanceToken),
            timelock,
            config.votingDelay,
            config.votingPeriod,
            config.proposalThreshold,
            config.quorumNumerator
        );

        return (address(timelock), address(governor));
    }

    function _wireGovernance(DeployConfig memory config, DeployedContracts memory deployed) internal {
        TimelockController timelock = TimelockController(payable(deployed.timelock));
        timelock.grantRole(timelock.PROPOSER_ROLE(), deployed.governor);
        timelock.grantRole(timelock.CANCELLER_ROLE(), deployed.governor);
        BookProtocolVault(deployed.protocolVault).transferOwnership(deployed.timelock);
        BookRegistryV1(deployed.registryProxy).setUpgradeAuthority(deployed.timelock);

        if (config.renounceAdmin) {
            timelock.renounceRole(timelock.DEFAULT_ADMIN_ROLE(), config.deployer);
        }
    }

    function _writeDeployment(DeployConfig memory config, DeployedContracts memory deployed)
        internal
        returns (string memory path)
    {
        string memory root = "book3";
        vm.serializeUint(root, "chainId", block.chainid);
        vm.serializeAddress(root, "paymentToken", config.paymentToken);
        vm.serializeAddress(root, "priceFeed", config.priceFeed);
        vm.serializeAddress(root, "bookFactory", deployed.factory);
        vm.serializeAddress(root, "readAccessNFT", deployed.accessNFT);
        vm.serializeAddress(root, "revenueVault", deployed.revenueVault);
        vm.serializeAddress(root, "protocolVault", deployed.protocolVault);
        vm.serializeAddress(root, "priceOracleAdapter", deployed.oracle);
        vm.serializeAddress(root, "revenueMath", deployed.revenueMath);
        vm.serializeAddress(root, "registryImplementation", deployed.registryImplementation);
        vm.serializeAddress(root, "registryProxy", deployed.registryProxy);
        vm.serializeAddress(root, "governanceToken", deployed.governanceToken);
        vm.serializeAddress(root, "timelock", deployed.timelock);
        string memory json = vm.serializeAddress(root, "governor", deployed.governor);

        path = string.concat(vm.projectRoot(), "/deployments/", vm.toString(block.chainid), ".json");
        vm.writeJson(json, path);
    }
}
