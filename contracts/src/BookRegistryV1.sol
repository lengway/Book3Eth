// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Initializable} from "openzeppelin-contracts/contracts/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "openzeppelin-contracts/contracts/proxy/utils/UUPSUpgradeable.sol";

contract BookRegistryV1 is Initializable, UUPSUpgradeable {
    error BookRegistry__Unauthorized();
    error BookRegistry__ZeroAddress();

    struct RegistryStorage {
        address upgradeAuthority;
        uint256 bookCount;
        mapping(uint256 bookId => address campaign) campaignOf;
    }

    // keccak256(abi.encode(uint256(keccak256("book3.storage.BookRegistry")) - 1)) & ~bytes32(uint256(0xff))
    bytes32 private constant REGISTRY_STORAGE = 0x914c86c7bb888386b09192e698f1cc863101eb465729ac0ec1ad9da093408b00;

    event BookRegistered(uint256 indexed bookId, address indexed campaign);
    event UpgradeAuthorityChanged(address indexed oldAuthority, address indexed newAuthority);

    function initialize(address upgradeAuthority_) external initializer {
        if (upgradeAuthority_ == address(0)) {
            revert BookRegistry__ZeroAddress();
        }
        _registryStorage().upgradeAuthority = upgradeAuthority_;
    }

    function version() external pure virtual returns (uint256) {
        return 1;
    }

    function upgradeAuthority() public view returns (address) {
        return _registryStorage().upgradeAuthority;
    }

    function bookCount() external view returns (uint256) {
        return _registryStorage().bookCount;
    }

    function campaignOf(uint256 bookId) external view returns (address) {
        return _registryStorage().campaignOf[bookId];
    }

    function setUpgradeAuthority(address newAuthority) external {
        if (msg.sender != _registryStorage().upgradeAuthority) {
            revert BookRegistry__Unauthorized();
        }
        if (newAuthority == address(0)) {
            revert BookRegistry__ZeroAddress();
        }

        address oldAuthority = _registryStorage().upgradeAuthority;
        _registryStorage().upgradeAuthority = newAuthority;
        emit UpgradeAuthorityChanged(oldAuthority, newAuthority);
    }

    function registerBook(address campaign) public virtual returns (uint256 bookId) {
        if (msg.sender != _registryStorage().upgradeAuthority) {
            revert BookRegistry__Unauthorized();
        }
        if (campaign == address(0)) {
            revert BookRegistry__ZeroAddress();
        }

        RegistryStorage storage $ = _registryStorage();
        bookId = ++$.bookCount;
        $.campaignOf[bookId] = campaign;
        emit BookRegistered(bookId, campaign);
    }

    function _authorizeUpgrade(address) internal view override {
        if (msg.sender != _registryStorage().upgradeAuthority) {
            revert BookRegistry__Unauthorized();
        }
    }

    function _registryStorage() internal pure returns (RegistryStorage storage $) {
        bytes32 slot = REGISTRY_STORAGE;
        assembly {
            $.slot := slot
        }
    }
}
