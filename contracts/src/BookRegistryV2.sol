// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BookRegistryV1} from "./BookRegistryV1.sol";

contract BookRegistryV2 is BookRegistryV1 {
    event BookRegisteredWithMetadata(uint256 indexed bookId, address indexed campaign, bytes32 metadataHash);

    function version() external pure override returns (uint256) {
        return 2;
    }

    function registerBookWithMetadata(address campaign, bytes32 metadataHash) external returns (uint256 bookId) {
        bookId = registerBook(campaign);
        emit BookRegisteredWithMetadata(bookId, campaign, metadataHash);
    }
}
