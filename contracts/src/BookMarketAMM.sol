// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";
import {Math} from "openzeppelin-contracts/contracts/utils/math/Math.sol";

contract BookMarketAMM is ERC20, ReentrancyGuard {
    using SafeERC20 for IERC20;

    error BookMarketAMM__InvalidAmount();
    error BookMarketAMM__InsufficientLiquidity();
    error BookMarketAMM__SlippageExceeded();

    uint256 public constant FEE_NUMERATOR = 997;
    uint256 public constant FEE_DENOMINATOR = 1000;
    uint256 public constant MINIMUM_LIQUIDITY = 1000;

    IERC20 public immutable bookToken;
    IERC20 public immutable paymentToken;

    uint256 public reserveBook;
    uint256 public reservePayment;

    event LiquidityAdded(address indexed provider, uint256 bookAmount, uint256 paymentAmount, uint256 lpMinted);
    event LiquidityRemoved(address indexed provider, uint256 bookAmount, uint256 paymentAmount, uint256 lpBurned);
    event Swapped(
        address indexed trader, address indexed tokenIn, uint256 amountIn, address indexed tokenOut, uint256 amountOut
    );

    constructor(IERC20 bookToken_, IERC20 paymentToken_, string memory lpName_, string memory lpSymbol_)
        ERC20(lpName_, lpSymbol_)
    {
        bookToken = bookToken_;
        paymentToken = paymentToken_;
    }

    function addLiquidity(uint256 bookAmount, uint256 paymentAmount, uint256 minLiquidity)
        external
        nonReentrant
        returns (uint256 liquidity)
    {
        if (bookAmount == 0 || paymentAmount == 0) {
            revert BookMarketAMM__InvalidAmount();
        }

        uint256 supply = totalSupply();
        if (supply == 0) {
            liquidity = Math.sqrt(bookAmount * paymentAmount) - MINIMUM_LIQUIDITY;
            _mint(address(0x000000000000000000000000000000000000dEaD), MINIMUM_LIQUIDITY);
        } else {
            liquidity = Math.min((bookAmount * supply) / reserveBook, (paymentAmount * supply) / reservePayment);
        }

        if (liquidity < minLiquidity || liquidity == 0) {
            revert BookMarketAMM__SlippageExceeded();
        }

        bookToken.safeTransferFrom(msg.sender, address(this), bookAmount);
        paymentToken.safeTransferFrom(msg.sender, address(this), paymentAmount);
        _mint(msg.sender, liquidity);
        _updateReserves();

        emit LiquidityAdded(msg.sender, bookAmount, paymentAmount, liquidity);
    }

    function removeLiquidity(uint256 liquidity, uint256 minBookAmount, uint256 minPaymentAmount)
        external
        nonReentrant
        returns (uint256 bookAmount, uint256 paymentAmount)
    {
        if (liquidity == 0) {
            revert BookMarketAMM__InvalidAmount();
        }

        uint256 supply = totalSupply();
        bookAmount = (liquidity * reserveBook) / supply;
        paymentAmount = (liquidity * reservePayment) / supply;
        if (bookAmount < minBookAmount || paymentAmount < minPaymentAmount) {
            revert BookMarketAMM__SlippageExceeded();
        }

        _burn(msg.sender, liquidity);
        bookToken.safeTransfer(msg.sender, bookAmount);
        paymentToken.safeTransfer(msg.sender, paymentAmount);
        _updateReserves();

        emit LiquidityRemoved(msg.sender, bookAmount, paymentAmount, liquidity);
    }

    function swapExactBookForPayment(uint256 bookAmountIn, uint256 minPaymentOut)
        external
        nonReentrant
        returns (uint256 paymentOut)
    {
        paymentOut = getAmountOut(bookAmountIn, reserveBook, reservePayment);
        if (paymentOut < minPaymentOut) {
            revert BookMarketAMM__SlippageExceeded();
        }

        bookToken.safeTransferFrom(msg.sender, address(this), bookAmountIn);
        paymentToken.safeTransfer(msg.sender, paymentOut);
        _updateReserves();

        emit Swapped(msg.sender, address(bookToken), bookAmountIn, address(paymentToken), paymentOut);
    }

    function swapExactPaymentForBook(uint256 paymentAmountIn, uint256 minBookOut)
        external
        nonReentrant
        returns (uint256 bookOut)
    {
        bookOut = getAmountOut(paymentAmountIn, reservePayment, reserveBook);
        if (bookOut < minBookOut) {
            revert BookMarketAMM__SlippageExceeded();
        }

        paymentToken.safeTransferFrom(msg.sender, address(this), paymentAmountIn);
        bookToken.safeTransfer(msg.sender, bookOut);
        _updateReserves();

        emit Swapped(msg.sender, address(paymentToken), paymentAmountIn, address(bookToken), bookOut);
    }

    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut) public pure returns (uint256) {
        if (amountIn == 0) {
            revert BookMarketAMM__InvalidAmount();
        }
        if (reserveIn == 0 || reserveOut == 0) {
            revert BookMarketAMM__InsufficientLiquidity();
        }

        uint256 amountInWithFee = amountIn * FEE_NUMERATOR;
        return (amountInWithFee * reserveOut) / ((reserveIn * FEE_DENOMINATOR) + amountInWithFee);
    }

    function quote(uint256 amountA, uint256 reserveA, uint256 reserveB) external pure returns (uint256) {
        if (amountA == 0) {
            revert BookMarketAMM__InvalidAmount();
        }
        if (reserveA == 0 || reserveB == 0) {
            revert BookMarketAMM__InsufficientLiquidity();
        }
        return (amountA * reserveB) / reserveA;
    }

    function _updateReserves() internal {
        reserveBook = bookToken.balanceOf(address(this));
        reservePayment = paymentToken.balanceOf(address(this));
    }
}
