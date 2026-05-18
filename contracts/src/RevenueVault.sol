// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";

contract RevenueVault is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    error RevenueVault__OnlyCampaign();
    error RevenueVault__OnlyBookToken();
    error RevenueVault__BookTokenAlreadySet();
    error RevenueVault__BookTokenMismatch();
    error RevenueVault__InvalidShareSupply();
    error RevenueVault__NothingToClaim();

    uint256 public constant ACC_REVENUE_PRECISION = 1e18;

    IERC20 public immutable paymentToken;

    mapping(address campaign => bool authorized) public authorizedCampaigns;
    mapping(uint256 bookId => address ipToken) public bookToken;
    mapping(uint256 bookId => uint256 shareSupply) public revenueShareSupply;
    mapping(uint256 bookId => uint256 revenue) public totalRevenue;
    mapping(uint256 bookId => uint256 accRevenuePerShare) public accRevenuePerShare;
    mapping(uint256 bookId => mapping(address holder => uint256 claimed)) public claimedRevenue;
    mapping(uint256 bookId => mapping(address holder => uint256 pending)) public pendingRevenue;
    mapping(uint256 bookId => mapping(address holder => uint256 debt)) public rewardDebt;

    event CampaignAuthorizationUpdated(address indexed campaign, bool authorized);
    event BookTokenRegistered(uint256 indexed bookId, address indexed ipToken);
    event RevenueRecorded(uint256 indexed bookId, address indexed ipToken, uint256 amount);
    event RevenueClaimed(uint256 indexed bookId, address indexed holder, uint256 amount);

    constructor(IERC20 paymentToken_, address owner_) Ownable(owner_) {
        paymentToken = paymentToken_;
    }

    function setCampaignAuthorization(address campaign, bool authorized) external onlyOwner {
        authorizedCampaigns[campaign] = authorized;
        emit CampaignAuthorizationUpdated(campaign, authorized);
    }

    function registerBookToken(uint256 bookId, address ipToken, uint256 shareSupply) external onlyOwner {
        if (bookToken[bookId] != address(0)) {
            revert RevenueVault__BookTokenAlreadySet();
        }
        if (shareSupply == 0) {
            revert RevenueVault__InvalidShareSupply();
        }

        bookToken[bookId] = ipToken;
        revenueShareSupply[bookId] = shareSupply;
        emit BookTokenRegistered(bookId, ipToken);
    }

    function recordRevenue(uint256 bookId, address ipToken, uint256 amount) external {
        if (!authorizedCampaigns[msg.sender]) {
            revert RevenueVault__OnlyCampaign();
        }
        if (bookToken[bookId] != ipToken) {
            revert RevenueVault__BookTokenMismatch();
        }

        totalRevenue[bookId] += amount;
        accRevenuePerShare[bookId] += (amount * ACC_REVENUE_PRECISION) / revenueShareSupply[bookId];
        emit RevenueRecorded(bookId, ipToken, amount);
    }

    function syncHolder(uint256 bookId, address holder) external {
        if (msg.sender != bookToken[bookId]) {
            revert RevenueVault__OnlyBookToken();
        }
        _syncHolder(bookId, holder);
    }

    function updateHolderDebt(uint256 bookId, address holder) external {
        if (msg.sender != bookToken[bookId]) {
            revert RevenueVault__OnlyBookToken();
        }
        _updateHolderDebt(bookId, holder);
    }

    function claimable(uint256 bookId, address holder) public view returns (uint256) {
        address token = bookToken[bookId];
        if (token == address(0)) {
            return 0;
        }

        uint256 accumulated = (IERC20(token).balanceOf(holder) * accRevenuePerShare[bookId]) / ACC_REVENUE_PRECISION;
        return pendingRevenue[bookId][holder] + accumulated - rewardDebt[bookId][holder];
    }

    function claim(uint256 bookId) external nonReentrant returns (uint256 amount) {
        address token = bookToken[bookId];
        if (token == address(0)) {
            revert RevenueVault__BookTokenMismatch();
        }

        _syncHolder(bookId, msg.sender);
        amount = pendingRevenue[bookId][msg.sender];
        if (amount == 0) {
            revert RevenueVault__NothingToClaim();
        }

        pendingRevenue[bookId][msg.sender] = 0;
        claimedRevenue[bookId][msg.sender] += amount;
        paymentToken.safeTransfer(msg.sender, amount);

        emit RevenueClaimed(bookId, msg.sender, amount);
    }

    function _syncHolder(uint256 bookId, address holder) internal {
        if (holder == address(0)) {
            return;
        }

        address token = bookToken[bookId];
        uint256 accumulated = (IERC20(token).balanceOf(holder) * accRevenuePerShare[bookId]) / ACC_REVENUE_PRECISION;
        uint256 debt = rewardDebt[bookId][holder];
        if (accumulated > debt) {
            pendingRevenue[bookId][holder] += accumulated - debt;
        }
        rewardDebt[bookId][holder] = accumulated;
    }

    function _updateHolderDebt(uint256 bookId, address holder) internal {
        if (holder == address(0)) {
            return;
        }

        address token = bookToken[bookId];
        rewardDebt[bookId][holder] =
            (IERC20(token).balanceOf(holder) * accRevenuePerShare[bookId]) / ACC_REVENUE_PRECISION;
    }
}
