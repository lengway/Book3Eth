// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

import {BookCampaign} from "./BookCampaign.sol";
import {BookIPToken} from "./BookIPToken.sol";
import {ReadAccessNFT} from "./ReadAccessNFT.sol";
import {RevenueVault} from "./RevenueVault.sol";

contract BookFactory is Ownable {
    error BookFactory__InvalidInput();

    struct BookRecord {
        address campaign;
        address ipToken;
        address author;
        string metadataURI;
    }

    IERC20 public immutable paymentToken;
    ReadAccessNFT public immutable accessNFT;
    RevenueVault public immutable revenueVault;
    uint256 public nextBookId = 1;

    mapping(uint256 bookId => BookRecord record) public books;

    event BookCreated(
        uint256 indexed bookId, address indexed author, address indexed campaign, address ipToken, string metadataURI
    );

    constructor(IERC20 paymentToken_, address owner_) Ownable(owner_) {
        paymentToken = paymentToken_;
        accessNFT = new ReadAccessNFT(address(this));
        revenueVault = new RevenueVault(paymentToken_, address(this));
    }

    function createBook(
        string calldata tokenName,
        string calldata tokenSymbol,
        string calldata metadataURI,
        uint256 fundingGoal,
        uint256 ipTokenSupply,
        uint256 fundingDuration,
        uint256 accessPrice
    ) external returns (uint256 bookId, address campaign, address ipToken) {
        return _createBook(
            tokenName,
            tokenSymbol,
            metadataURI,
            fundingGoal,
            ipTokenSupply,
            fundingDuration,
            accessPrice,
            bytes32(0),
            false
        );
    }

    function createBookDeterministic(
        string calldata tokenName,
        string calldata tokenSymbol,
        string calldata metadataURI,
        uint256 fundingGoal,
        uint256 ipTokenSupply,
        uint256 fundingDuration,
        uint256 accessPrice,
        bytes32 salt
    ) external returns (uint256 bookId, address campaign, address ipToken) {
        return _createBook(
            tokenName, tokenSymbol, metadataURI, fundingGoal, ipTokenSupply, fundingDuration, accessPrice, salt, true
        );
    }

    function _createBook(
        string calldata tokenName,
        string calldata tokenSymbol,
        string calldata metadataURI,
        uint256 fundingGoal,
        uint256 ipTokenSupply,
        uint256 fundingDuration,
        uint256 accessPrice,
        bytes32 salt,
        bool deterministic
    ) internal returns (uint256 bookId, address campaign, address ipToken) {
        if (fundingGoal == 0 || ipTokenSupply == 0 || fundingDuration == 0 || accessPrice == 0) {
            revert BookFactory__InvalidInput();
        }

        bookId = nextBookId++;
        BookIPToken token = new BookIPToken(tokenName, tokenSymbol, ipTokenSupply, address(this), address(this));
        ipToken = address(token);

        if (deterministic) {
            campaign = address(
                new BookCampaign{salt: salt}(
                    bookId,
                    msg.sender,
                    paymentToken,
                    token,
                    accessNFT,
                    revenueVault,
                    fundingGoal,
                    ipTokenSupply,
                    block.timestamp + fundingDuration,
                    accessPrice,
                    metadataURI,
                    address(this)
                )
            );
        } else {
            campaign = address(
                new BookCampaign(
                    bookId,
                    msg.sender,
                    paymentToken,
                    token,
                    accessNFT,
                    revenueVault,
                    fundingGoal,
                    ipTokenSupply,
                    block.timestamp + fundingDuration,
                    accessPrice,
                    metadataURI,
                    address(this)
                )
            );
        }

        token.setMinter(campaign);
        token.configureRevenueSync(address(revenueVault), bookId);
        token.transferOwnership(campaign);
        accessNFT.setMinter(campaign, true);
        revenueVault.registerBookToken(bookId, ipToken, ipTokenSupply);
        revenueVault.setCampaignAuthorization(campaign, true);

        books[bookId] = BookRecord({campaign: campaign, ipToken: ipToken, author: msg.sender, metadataURI: metadataURI});

        emit BookCreated(bookId, msg.sender, campaign, ipToken, metadataURI);
    }
}
