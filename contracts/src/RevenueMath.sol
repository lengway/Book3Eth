// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract RevenueMath {
    function shareSolidity(uint256 totalRevenue, uint256 holderBalance, uint256 totalSupply)
        external
        pure
        returns (uint256)
    {
        return (totalRevenue * holderBalance) / totalSupply;
    }

    function shareYul(uint256 totalRevenue, uint256 holderBalance, uint256 totalSupply)
        external
        pure
        returns (uint256 result)
    {
        assembly ("memory-safe") {
            if iszero(totalSupply) {
                mstore(0x00, 0x4e487b71)
                mstore(0x20, 0x12)
                revert(0x1c, 0x24)
            }
            result := div(mul(totalRevenue, holderBalance), totalSupply)
        }
    }
}
