// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {BookCampaign} from "../src/BookCampaign.sol";
import {BookFactory} from "../src/BookFactory.sol";
import {BookIPToken} from "../src/BookIPToken.sol";
import {ReadAccessNFT} from "../src/ReadAccessNFT.sol";
import {RevenueVault} from "../src/RevenueVault.sol";
import {MockPaymentToken} from "./mocks/MockPaymentToken.sol";

contract Book3CoreTest is Test {
    MockPaymentToken internal payment;
    BookFactory internal factory;
    ReadAccessNFT internal accessNFT;
    RevenueVault internal revenueVault;

    address internal owner = address(0xA11CE);
    address internal author = address(0xA17A);
    address internal investorA = address(0xB0B);
    address internal investorB = address(0xCA7);
    address internal readerA = address(0xD00D);
    address internal readerB = address(0xD00E);

    uint256 internal constant FUNDING_GOAL = 1_000 ether;
    uint256 internal constant TOKEN_SUPPLY = 1_000 ether;
    uint256 internal constant ACCESS_PRICE = 500 ether;
    uint256 internal constant FUNDING_DURATION = 14 days;

    function setUp() public {
        payment = new MockPaymentToken();
        factory = new BookFactory(payment, owner);
        accessNFT = factory.accessNFT();
        revenueVault = factory.revenueVault();

        payment.mint(investorA, 10_000 ether);
        payment.mint(investorB, 10_000 ether);
        payment.mint(readerA, 10_000 ether);
        payment.mint(readerB, 10_000 ether);

        vm.prank(investorA);
        payment.approve(address(factory), type(uint256).max);
        vm.prank(investorB);
        payment.approve(address(factory), type(uint256).max);
    }

    function testCreateBookRegistersCampaignAndToken() public {
        (uint256 bookId, address campaign, address token) = _createBook();

        (address storedCampaign, address storedToken, address storedAuthor, string memory metadataURI) =
            factory.books(bookId);

        assertEq(bookId, 1);
        assertEq(storedCampaign, campaign);
        assertEq(storedToken, token);
        assertEq(storedAuthor, author);
        assertEq(metadataURI, "ipfs://book-preview");
        assertEq(BookIPToken(token).owner(), campaign);
        assertEq(BookIPToken(token).minter(), campaign);
        assertTrue(accessNFT.minters(campaign));
        assertTrue(revenueVault.authorizedCampaigns(campaign));
    }

    function testSuccessfulFundingLocksHalfAndLetsInvestorsClaimTokens() public {
        (, BookCampaign campaign, BookIPToken token) = _createAndFundBook();

        assertEq(uint256(campaign.state()), uint256(BookCampaign.State.Funded));
        assertEq(campaign.raised(), FUNDING_GOAL);
        assertEq(campaign.lockedAuthorFunds(), FUNDING_GOAL / 2);
        assertEq(payment.balanceOf(author), FUNDING_GOAL / 2);

        vm.prank(investorA);
        campaign.claimIPTokens();
        vm.prank(investorB);
        campaign.claimIPTokens();

        assertEq(token.balanceOf(investorA), 600 ether);
        assertEq(token.balanceOf(investorB), 400 ether);
        assertEq(token.totalSupply(), TOKEN_SUPPLY);
    }

    function testReaderAccessRecordsRevenueAndUnlocksAuthorEscrow() public {
        (uint256 bookId, BookCampaign campaign, BookIPToken token) = _createAndFundBook();

        vm.prank(investorA);
        campaign.claimIPTokens();
        vm.prank(investorB);
        campaign.claimIPTokens();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.prank(readerA);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerA);
        campaign.buyAccess();

        assertTrue(accessNFT.hasAccess(bookId, readerA));
        assertEq(revenueVault.totalRevenue(bookId), ACCESS_PRICE);
        assertEq(revenueVault.claimable(bookId, investorA), 300 ether);
        assertEq(payment.balanceOf(author), FUNDING_GOAL / 2);

        vm.prank(readerB);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerB);
        campaign.buyAccess();

        assertTrue(accessNFT.hasAccess(bookId, readerB));
        assertEq(revenueVault.totalRevenue(bookId), FUNDING_GOAL);
        assertEq(campaign.lockedAuthorFunds(), 0);
        assertTrue(campaign.escrowReleased());
        assertEq(payment.balanceOf(author), FUNDING_GOAL);

        uint256 beforeClaim = payment.balanceOf(investorA);
        vm.prank(investorA);
        revenueVault.claim(bookId);
        assertEq(payment.balanceOf(investorA) - beforeClaim, 600 ether);
        assertEq(token.balanceOf(investorA), 600 ether);
    }

    function testReadAccessNftIsNonTransferable() public {
        (uint256 bookId, BookCampaign campaign,) = _createAndFundBook();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.prank(readerA);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerA);
        campaign.buyAccess();

        assertTrue(accessNFT.hasAccess(bookId, readerA));

        vm.prank(readerA);
        vm.expectRevert(ReadAccessNFT.ReadAccessNFT__Soulbound.selector);
        accessNFT.transferFrom(readerA, readerB, 1);
    }

    function testFundingFailureAllowsRefunds() public {
        (, address campaignAddress,) = _createBook();
        BookCampaign campaign = BookCampaign(campaignAddress);

        vm.prank(investorA);
        payment.approve(address(campaign), 250 ether);
        vm.prank(investorA);
        campaign.contribute(250 ether);

        vm.warp(block.timestamp + FUNDING_DURATION + 1);
        campaign.cancelFailedFunding();

        uint256 beforeRefund = payment.balanceOf(investorA);
        vm.prank(investorA);
        campaign.claimRefund();

        assertEq(payment.balanceOf(investorA) - beforeRefund, 250 ether);
        assertEq(uint256(campaign.state()), uint256(BookCampaign.State.Cancelled));
    }

    function testTradingUnlocksAfterSevenDays() public {
        (, BookCampaign campaign, BookIPToken token) = _createAndFundBook();

        vm.prank(investorA);
        campaign.claimIPTokens();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.expectRevert(BookCampaign.BookCampaign__TradingLocked.selector);
        campaign.enableTrading();

        vm.warp(block.timestamp + campaign.MARKET_LOCK_PERIOD());
        campaign.enableTrading();

        assertEq(uint256(campaign.state()), uint256(BookCampaign.State.TradingEnabled));
        assertTrue(token.transfersEnabled());

        vm.prank(investorA);
        token.transfer(investorB, 100 ether);

        assertEq(token.balanceOf(investorB), 100 ether);
    }

    function testRevenueClaimStaysWithHolderAcrossTokenTransfer() public {
        (uint256 bookId, BookCampaign campaign, BookIPToken token) = _createAndFundBook();

        vm.prank(investorA);
        campaign.claimIPTokens();
        vm.prank(investorB);
        campaign.claimIPTokens();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.prank(readerA);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerA);
        campaign.buyAccess();

        vm.warp(block.timestamp + campaign.MARKET_LOCK_PERIOD());
        campaign.enableTrading();

        vm.prank(investorA);
        token.transfer(investorB, 600 ether);

        assertEq(revenueVault.claimable(bookId, investorA), 300 ether);
        assertEq(revenueVault.claimable(bookId, investorB), 200 ether);

        vm.prank(readerB);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerB);
        campaign.buyAccess();

        assertEq(revenueVault.claimable(bookId, investorA), 300 ether);
        assertEq(revenueVault.claimable(bookId, investorB), 700 ether);
    }

    function testAccessPurchaseBeforeAllInvestorsClaimStillPreservesRevenueEntitlement() public {
        (uint256 bookId, BookCampaign campaign,) = _createAndFundBook();

        vm.prank(investorA);
        campaign.claimIPTokens();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.prank(readerA);
        payment.approve(address(campaign), ACCESS_PRICE);
        vm.prank(readerA);
        campaign.buyAccess();

        assertEq(revenueVault.claimable(bookId, investorA), 300 ether);
        assertEq(revenueVault.claimable(bookId, investorB), 0);

        vm.prank(investorB);
        campaign.claimIPTokens();

        assertEq(revenueVault.claimable(bookId, investorB), 200 ether);
    }

    function testDuplicateAccessPurchaseReverts() public {
        (uint256 bookId, BookCampaign campaign,) = _createAndFundBook();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.prank(readerA);
        payment.approve(address(campaign), ACCESS_PRICE * 2);
        vm.prank(readerA);
        campaign.buyAccess();

        assertTrue(accessNFT.hasAccess(bookId, readerA));

        vm.prank(readerA);
        vm.expectRevert(ReadAccessNFT.ReadAccessNFT__AlreadyHasAccess.selector);
        campaign.buyAccess();
    }

    function testContributionAfterDeadlineReverts() public {
        (, address campaignAddress,) = _createBook();
        BookCampaign campaign = BookCampaign(campaignAddress);

        vm.warp(block.timestamp + FUNDING_DURATION + 1);

        vm.prank(investorA);
        payment.approve(address(campaign), 1 ether);
        vm.prank(investorA);
        vm.expectRevert(BookCampaign.BookCampaign__DeadlinePassed.selector);
        campaign.contribute(1 ether);
    }

    function testDeterministicDeploymentSameSaltUsesDistinctInitCode() public {
        bytes32 salt = keccak256("book3-salt");

        vm.prank(author);
        (, address firstCampaign,) = factory.createBookDeterministic(
            "The Last Archive IP",
            "ARCHIVE",
            "ipfs://book-preview",
            FUNDING_GOAL,
            TOKEN_SUPPLY,
            FUNDING_DURATION,
            ACCESS_PRICE,
            salt
        );

        vm.prank(author);
        (, address secondCampaign,) = factory.createBookDeterministic(
            "The Last Archive IP 2",
            "ARCHIVE2",
            "ipfs://book-preview-2",
            FUNDING_GOAL,
            TOKEN_SUPPLY,
            FUNDING_DURATION,
            ACCESS_PRICE,
            salt
        );

        assertTrue(firstCampaign != secondCampaign);
    }

    function _createAndFundBook() internal returns (uint256 bookId, BookCampaign campaign, BookIPToken token) {
        address campaignAddress;
        address tokenAddress;
        (bookId, campaignAddress, tokenAddress) = _createBook();
        campaign = BookCampaign(campaignAddress);
        token = BookIPToken(tokenAddress);

        vm.prank(investorA);
        payment.approve(address(campaign), 600 ether);
        vm.prank(investorA);
        campaign.contribute(600 ether);

        vm.prank(investorB);
        payment.approve(address(campaign), 400 ether);
        vm.prank(investorB);
        campaign.contribute(400 ether);
    }

    function _createBook() internal returns (uint256 bookId, address campaign, address token) {
        vm.prank(author);
        return factory.createBook(
            "The Last Archive IP",
            "ARCHIVE",
            "ipfs://book-preview",
            FUNDING_GOAL,
            TOKEN_SUPPLY,
            FUNDING_DURATION,
            ACCESS_PRICE
        );
    }
}
