// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {BookCampaign} from "../src/BookCampaign.sol";
import {BookFactory} from "../src/BookFactory.sol";
import {BookIPToken} from "../src/BookIPToken.sol";
import {BookMarketAMM} from "../src/BookMarketAMM.sol";
import {BookMarketFactory} from "../src/BookMarketFactory.sol";
import {BookProtocolVault} from "../src/BookProtocolVault.sol";
import {PriceOracleAdapter} from "../src/PriceOracleAdapter.sol";
import {MockPaymentToken} from "./mocks/MockPaymentToken.sol";
import {MockV3Aggregator} from "./mocks/MockV3Aggregator.sol";

contract Book3ModulesTest is Test {
    MockPaymentToken internal payment;
    BookFactory internal factory;

    address internal owner = address(0xA11CE);
    address internal author = address(0xA17A);
    address internal investorA = address(0xB0B);
    address internal investorB = address(0xCA7);
    address internal trader = address(0xDAD);

    uint256 internal constant FUNDING_GOAL = 1_000 ether;
    uint256 internal constant TOKEN_SUPPLY = 1_000 ether;
    uint256 internal constant ACCESS_PRICE = 500 ether;
    uint256 internal constant FUNDING_DURATION = 14 days;

    function setUp() public {
        payment = new MockPaymentToken();
        factory = new BookFactory(payment, owner);

        payment.mint(investorA, 20_000 ether);
        payment.mint(investorB, 20_000 ether);
        payment.mint(trader, 20_000 ether);
    }

    function testProtocolVaultDepositsWithdrawsAndPauses() public {
        BookProtocolVault vault = new BookProtocolVault(payment, owner);

        payment.mint(investorA, 1_000 ether);
        vm.prank(investorA);
        payment.approve(address(vault), 1_000 ether);

        vm.prank(investorA);
        uint256 shares = vault.deposit(1_000 ether, investorA);

        assertEq(shares, 1_000 ether);
        assertEq(vault.totalAssets(), 1_000 ether);
        assertEq(vault.balanceOf(investorA), 1_000 ether);

        vm.prank(owner);
        vault.pause();

        vm.prank(investorA);
        vm.expectRevert();
        vault.withdraw(100 ether, investorA, investorA);

        vm.prank(owner);
        vault.unpause();

        vm.prank(investorA);
        vault.withdraw(100 ether, investorA, investorA);

        assertEq(vault.totalAssets(), 900 ether);
        assertEq(vault.balanceOf(investorA), 900 ether);
    }

    function testOracleAdapterScalesPriceAndRejectsStaleData() public {
        vm.warp(10 hours);
        MockV3Aggregator feed = new MockV3Aggregator(8, 2_000e8);
        PriceOracleAdapter adapter = new PriceOracleAdapter(feed, 1 hours);

        (uint256 price, uint8 decimals, uint256 updatedAt) = adapter.latestPrice();
        assertEq(price, 2_000e8);
        assertEq(decimals, 8);
        assertEq(updatedAt, block.timestamp);
        assertEq(adapter.latestPriceWad(), 2_000 ether);

        feed.setStaleTimestamp(block.timestamp - 2 hours);
        vm.expectRevert(PriceOracleAdapter.PriceOracleAdapter__StalePrice.selector);
        adapter.latestPrice();
    }

    function testOracleAdapterRejectsInvalidAndIncompleteRounds() public {
        MockV3Aggregator feed = new MockV3Aggregator(8, 2_000e8);
        PriceOracleAdapter adapter = new PriceOracleAdapter(feed, 1 hours);

        feed.updateAnswer(0);
        vm.expectRevert(PriceOracleAdapter.PriceOracleAdapter__InvalidPrice.selector);
        adapter.latestPrice();

        feed.updateAnswer(2_000e8);
        feed.setAnsweredInRound(0);
        vm.expectRevert(PriceOracleAdapter.PriceOracleAdapter__IncompleteRound.selector);
        adapter.latestPrice();
    }

    function testAmmAddsLiquiditySwapsAndRemovesLiquidity() public {
        (, BookCampaign campaign, BookIPToken token) = _createFundPublishAndUnlockTrading();

        BookMarketAMM amm = new BookMarketAMM(token, payment, "ARCHIVE LP", "aLP");

        vm.startPrank(investorA);
        token.approve(address(amm), 500 ether);
        payment.approve(address(amm), 5_000 ether);
        uint256 liquidity = amm.addLiquidity(500 ether, 5_000 ether, 1);
        vm.stopPrank();

        assertGt(liquidity, 0);
        assertEq(amm.reserveBook(), 500 ether);
        assertEq(amm.reservePayment(), 5_000 ether);

        uint256 kBefore = amm.reserveBook() * amm.reservePayment();
        payment.mint(trader, 1_000 ether);
        vm.startPrank(trader);
        payment.approve(address(amm), 1_000 ether);
        uint256 bookOut = amm.swapExactPaymentForBook(1_000 ether, 1);
        vm.stopPrank();

        assertGt(bookOut, 0);
        assertGt(amm.reserveBook() * amm.reservePayment(), kBefore);
        assertEq(token.balanceOf(trader), bookOut);

        uint256 lpBalance = amm.balanceOf(investorA);
        vm.prank(investorA);
        amm.removeLiquidity(lpBalance / 2, 1, 1);

        assertLt(amm.balanceOf(investorA), lpBalance);
        campaign;
    }

    function testAmmRespectsSlippageProtection() public {
        (, BookCampaign campaign, BookIPToken token) = _createFundPublishAndUnlockTrading();

        BookMarketAMM amm = new BookMarketAMM(token, payment, "ARCHIVE LP", "aLP");

        vm.startPrank(investorA);
        token.approve(address(amm), 500 ether);
        payment.approve(address(amm), 5_000 ether);
        amm.addLiquidity(500 ether, 5_000 ether, 1);
        vm.stopPrank();

        payment.mint(trader, 1_000 ether);
        vm.startPrank(trader);
        payment.approve(address(amm), 1_000 ether);
        vm.expectRevert(BookMarketAMM.BookMarketAMM__SlippageExceeded.selector);
        amm.swapExactPaymentForBook(1_000 ether, 500 ether);
        vm.stopPrank();

        campaign;
    }

    function testAmmRemoveLiquidityRejectsZeroAmount() public {
        (,, BookIPToken token) = _createFundPublishAndUnlockTrading();
        BookMarketAMM amm = new BookMarketAMM(token, payment, "ARCHIVE LP", "aLP");

        vm.prank(investorA);
        vm.expectRevert(BookMarketAMM.BookMarketAMM__InvalidAmount.selector);
        amm.removeLiquidity(0, 1, 1);
    }

    function testAmmRemoveLiquidityRespectsSlippageProtection() public {
        (,, BookIPToken token) = _createFundPublishAndUnlockTrading();
        BookMarketAMM amm = new BookMarketAMM(token, payment, "ARCHIVE LP", "aLP");

        vm.startPrank(investorA);
        token.approve(address(amm), 500 ether);
        payment.approve(address(amm), 5_000 ether);
        uint256 liquidity = amm.addLiquidity(500 ether, 5_000 ether, 1);
        vm.expectRevert(BookMarketAMM.BookMarketAMM__SlippageExceeded.selector);
        amm.removeLiquidity(liquidity / 2, 500 ether, 5_000 ether);
        vm.stopPrank();
    }

    function testMarketFactoryCreatesOnePoolPerBookToken() public {
        (,, BookIPToken token) = _createFundPublishAndUnlockTrading();
        BookMarketFactory marketFactory = new BookMarketFactory(payment);

        address pool = marketFactory.createPool(address(token), "ARCHIVE LP", "aLP");

        assertEq(marketFactory.poolFor(address(token)), pool);
        assertEq(marketFactory.allPoolsLength(), 1);
        assertEq(marketFactory.allPools(0), pool);
        assertEq(address(BookMarketAMM(pool).bookToken()), address(token));
        assertEq(address(BookMarketAMM(pool).paymentToken()), address(payment));

        vm.expectRevert(BookMarketFactory.BookMarketFactory__PoolExists.selector);
        marketFactory.createPool(address(token), "ARCHIVE LP", "aLP");
    }

    function _createFundPublishAndUnlockTrading()
        internal
        returns (uint256 bookId, BookCampaign campaign, BookIPToken token)
    {
        address campaignAddress;
        address tokenAddress;

        vm.prank(author);
        (bookId, campaignAddress, tokenAddress) = factory.createBook(
            "The Last Archive IP",
            "ARCHIVE",
            "ipfs://book-preview",
            FUNDING_GOAL,
            TOKEN_SUPPLY,
            FUNDING_DURATION,
            ACCESS_PRICE
        );

        campaign = BookCampaign(campaignAddress);
        token = BookIPToken(tokenAddress);

        vm.startPrank(investorA);
        payment.approve(address(campaign), 600 ether);
        campaign.contribute(600 ether);
        vm.stopPrank();

        vm.startPrank(investorB);
        payment.approve(address(campaign), 400 ether);
        campaign.contribute(400 ether);
        vm.stopPrank();

        vm.prank(investorA);
        campaign.claimIPTokens();
        vm.prank(investorB);
        campaign.claimIPTokens();

        vm.prank(author);
        campaign.publish("ipfs://full-book");

        vm.warp(block.timestamp + campaign.MARKET_LOCK_PERIOD());
        campaign.enableTrading();
    }
}
