// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

import {BookMarketAMM} from "./BookMarketAMM.sol";

contract BookMarketFactory {
    error BookMarketFactory__InvalidToken();
    error BookMarketFactory__PoolExists();

    IERC20 public immutable paymentToken;

    address[] public allPools;
    mapping(address bookToken => address pool) public poolFor;

    event PoolCreated(address indexed bookToken, address indexed paymentToken, address indexed pool);

    constructor(IERC20 paymentToken_) {
        paymentToken = paymentToken_;
    }

    function createPool(address bookToken, string calldata lpName, string calldata lpSymbol)
        external
        returns (address pool)
    {
        if (bookToken == address(0) || bookToken == address(paymentToken)) {
            revert BookMarketFactory__InvalidToken();
        }
        if (poolFor[bookToken] != address(0)) {
            revert BookMarketFactory__PoolExists();
        }

        pool = address(new BookMarketAMM(IERC20(bookToken), paymentToken, lpName, lpSymbol));
        poolFor[bookToken] = pool;
        allPools.push(pool);

        emit PoolCreated(bookToken, address(paymentToken), pool);
    }

    function allPoolsLength() external view returns (uint256) {
        return allPools.length;
    }
}
