// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";

contract PriceOracleAdapter {
    error PriceOracleAdapter__InvalidPrice();
    error PriceOracleAdapter__StalePrice();
    error PriceOracleAdapter__IncompleteRound();

    AggregatorV3Interface public immutable feed;
    uint256 public immutable maxStaleness;

    constructor(AggregatorV3Interface feed_, uint256 maxStaleness_) {
        feed = feed_;
        maxStaleness = maxStaleness_;
    }

    function latestPrice() external view returns (uint256 price, uint8 decimals, uint256 updatedAt) {
        (uint80 roundId, int256 answer,, uint256 feedUpdatedAt, uint80 answeredInRound) = feed.latestRoundData();
        if (answer <= 0) {
            revert PriceOracleAdapter__InvalidPrice();
        }
        if (answeredInRound < roundId) {
            revert PriceOracleAdapter__IncompleteRound();
        }
        if (block.timestamp - feedUpdatedAt > maxStaleness) {
            revert PriceOracleAdapter__StalePrice();
        }

        return (uint256(answer), feed.decimals(), feedUpdatedAt);
    }

    function latestPriceWad() external view returns (uint256) {
        (uint256 price, uint8 decimals,) = this.latestPrice();
        if (decimals == 18) {
            return price;
        }
        if (decimals < 18) {
            return price * (10 ** (18 - decimals));
        }
        return price / (10 ** (decimals - 18));
    }
}
