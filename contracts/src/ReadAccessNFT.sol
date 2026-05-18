// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

contract ReadAccessNFT is ERC721, Ownable {
    error ReadAccessNFT__OnlyMinter();
    error ReadAccessNFT__AlreadyHasAccess();
    error ReadAccessNFT__Soulbound();
    error ReadAccessNFT__ZeroAddress();

    uint256 public nextTokenId = 1;

    mapping(address minter => bool allowed) public minters;
    mapping(uint256 tokenId => uint256 bookId) public bookOf;
    mapping(uint256 bookId => mapping(address reader => bool hasAccess)) public hasAccess;

    event MinterUpdated(address indexed minter, bool allowed);
    event AccessMinted(uint256 indexed bookId, address indexed reader, uint256 indexed tokenId);

    constructor(address owner_) ERC721("Book3 Read Access", "B3READ") Ownable(owner_) {}

    function setMinter(address minter, bool allowed) external onlyOwner {
        if (minter == address(0)) {
            revert ReadAccessNFT__ZeroAddress();
        }
        minters[minter] = allowed;
        emit MinterUpdated(minter, allowed);
    }

    function mintAccess(address reader, uint256 bookId) external returns (uint256 tokenId) {
        if (!minters[msg.sender]) {
            revert ReadAccessNFT__OnlyMinter();
        }
        if (hasAccess[bookId][reader]) {
            revert ReadAccessNFT__AlreadyHasAccess();
        }

        tokenId = nextTokenId++;
        bookOf[tokenId] = bookId;
        hasAccess[bookId][reader] = true;
        _safeMint(reader, tokenId);

        emit AccessMinted(bookId, reader, tokenId);
    }

    function _update(address to, uint256 tokenId, address auth) internal override returns (address previousOwner) {
        previousOwner = _ownerOf(tokenId);
        if (previousOwner != address(0) && to != address(0)) {
            revert ReadAccessNFT__Soulbound();
        }
        return super._update(to, tokenId, auth);
    }
}
