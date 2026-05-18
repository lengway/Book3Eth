// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {ERC20Permit} from "openzeppelin-contracts/contracts/token/ERC20/extensions/ERC20Permit.sol";
import {ERC20Votes} from "openzeppelin-contracts/contracts/token/ERC20/extensions/ERC20Votes.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";
import {Nonces} from "openzeppelin-contracts/contracts/utils/Nonces.sol";

interface IRevenueVaultSync {
    function syncHolder(uint256 bookId, address holder) external;
    function updateHolderDebt(uint256 bookId, address holder) external;
}

contract BookIPToken is ERC20, ERC20Permit, ERC20Votes, Ownable {
    error BookIPToken__CapExceeded();
    error BookIPToken__OnlyMinter();
    error BookIPToken__TransfersLocked();
    error BookIPToken__ZeroAddress();
    error BookIPToken__RevenueSyncAlreadySet();

    uint256 public immutable cap;
    address public minter;
    address public revenueVault;
    uint256 public revenueBookId;
    bool public transfersEnabled;

    event MinterUpdated(address indexed minter);
    event RevenueSyncConfigured(address indexed revenueVault, uint256 indexed bookId);
    event TransfersEnabled();

    constructor(string memory name_, string memory symbol_, uint256 cap_, address owner_, address minter_)
        ERC20(name_, symbol_)
        ERC20Permit(name_)
        Ownable(owner_)
    {
        if (owner_ == address(0) || minter_ == address(0)) {
            revert BookIPToken__ZeroAddress();
        }
        cap = cap_;
        minter = minter_;
    }

    function setMinter(address newMinter) external onlyOwner {
        if (newMinter == address(0)) {
            revert BookIPToken__ZeroAddress();
        }
        minter = newMinter;
        emit MinterUpdated(newMinter);
    }

    function configureRevenueSync(address revenueVault_, uint256 bookId_) external onlyOwner {
        if (revenueVault_ == address(0)) {
            revert BookIPToken__ZeroAddress();
        }
        if (revenueVault != address(0)) {
            revert BookIPToken__RevenueSyncAlreadySet();
        }

        revenueVault = revenueVault_;
        revenueBookId = bookId_;
        emit RevenueSyncConfigured(revenueVault_, bookId_);
    }

    function enableTransfers() external onlyOwner {
        transfersEnabled = true;
        emit TransfersEnabled();
    }

    function mint(address to, uint256 amount) external {
        if (msg.sender != minter) {
            revert BookIPToken__OnlyMinter();
        }
        if (totalSupply() + amount > cap) {
            revert BookIPToken__CapExceeded();
        }
        _mint(to, amount);
    }

    function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Votes) {
        if (!transfersEnabled && from != address(0) && to != address(0)) {
            revert BookIPToken__TransfersLocked();
        }
        if (revenueVault != address(0) && value != 0) {
            IRevenueVaultSync(revenueVault).syncHolder(revenueBookId, from);
            IRevenueVaultSync(revenueVault).syncHolder(revenueBookId, to);
        }
        super._update(from, to, value);
        if (revenueVault != address(0) && value != 0) {
            IRevenueVaultSync(revenueVault).updateHolderDebt(revenueBookId, from);
            if (from == address(0)) {
                IRevenueVaultSync(revenueVault).syncHolder(revenueBookId, to);
            } else {
                IRevenueVaultSync(revenueVault).updateHolderDebt(revenueBookId, to);
            }
        }
    }

    function nonces(address owner) public view override(ERC20Permit, Nonces) returns (uint256) {
        return super.nonces(owner);
    }
}
