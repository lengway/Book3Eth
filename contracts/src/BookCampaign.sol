// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";

import {BookIPToken} from "./BookIPToken.sol";
import {ReadAccessNFT} from "./ReadAccessNFT.sol";
import {RevenueVault} from "./RevenueVault.sol";

contract BookCampaign is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    enum State {
        Funding,
        Funded,
        Published,
        TradingEnabled,
        Cancelled
    }

    error BookCampaign__InvalidState();
    error BookCampaign__DeadlinePassed();
    error BookCampaign__DeadlineNotPassed();
    error BookCampaign__GoalNotReached();
    error BookCampaign__GoalExceeded();
    error BookCampaign__NothingToClaim();
    error BookCampaign__TradingLocked();

    uint256 public constant MARKET_LOCK_PERIOD = 7 days;

    uint256 public immutable bookId;
    address public immutable author;
    IERC20 public immutable paymentToken;
    BookIPToken public immutable ipToken;
    ReadAccessNFT public immutable accessNFT;
    RevenueVault public immutable revenueVault;
    uint256 public immutable fundingGoal;
    uint256 public immutable ipTokenSupply;
    uint256 public immutable fundingDeadline;
    uint256 public immutable accessPrice;
    string public metadataURI;

    State public state;
    uint256 public raised;
    uint256 public fundingEndTime;
    uint256 public lockedAuthorFunds;
    uint256 public salesRevenue;
    bool public escrowReleased;

    mapping(address investor => uint256 contribution) public contributions;
    mapping(address investor => uint256 allocation) public ipTokenAllocation;
    mapping(address investor => bool claimed) public ipTokensClaimed;

    event Contributed(address indexed investor, uint256 amount, uint256 tokenAllocation);
    event FundingFinalized(uint256 raised, uint256 authorUpfront, uint256 lockedAmount);
    event FundingCancelled();
    event RefundClaimed(address indexed investor, uint256 amount);
    event IPTokensClaimed(address indexed investor, uint256 amount);
    event Published(string metadataURI);
    event AccessPurchased(address indexed reader, uint256 amount);
    event AuthorEscrowReleased(uint256 amount);
    event TradingEnabled();

    constructor(
        uint256 bookId_,
        address author_,
        IERC20 paymentToken_,
        BookIPToken ipToken_,
        ReadAccessNFT accessNFT_,
        RevenueVault revenueVault_,
        uint256 fundingGoal_,
        uint256 ipTokenSupply_,
        uint256 fundingDeadline_,
        uint256 accessPrice_,
        string memory metadataURI_,
        address owner_
    ) Ownable(owner_) {
        bookId = bookId_;
        author = author_;
        paymentToken = paymentToken_;
        ipToken = ipToken_;
        accessNFT = accessNFT_;
        revenueVault = revenueVault_;
        fundingGoal = fundingGoal_;
        ipTokenSupply = ipTokenSupply_;
        fundingDeadline = fundingDeadline_;
        accessPrice = accessPrice_;
        metadataURI = metadataURI_;
        state = State.Funding;
    }

    function contribute(uint256 amount) external nonReentrant {
        if (state != State.Funding) {
            revert BookCampaign__InvalidState();
        }
        if (block.timestamp > fundingDeadline) {
            revert BookCampaign__DeadlinePassed();
        }
        if (raised + amount > fundingGoal) {
            revert BookCampaign__GoalExceeded();
        }

        uint256 allocation = (amount * ipTokenSupply) / fundingGoal;
        raised += amount;
        contributions[msg.sender] += amount;
        ipTokenAllocation[msg.sender] += allocation;
        paymentToken.safeTransferFrom(msg.sender, address(this), amount);

        emit Contributed(msg.sender, amount, allocation);

        if (raised == fundingGoal) {
            _finalizeFunding();
        }
    }

    function finalizeFunding() external {
        if (state != State.Funding) {
            revert BookCampaign__InvalidState();
        }
        if (raised < fundingGoal) {
            revert BookCampaign__GoalNotReached();
        }
        _finalizeFunding();
    }

    function cancelFailedFunding() external {
        if (state != State.Funding) {
            revert BookCampaign__InvalidState();
        }
        if (block.timestamp <= fundingDeadline) {
            revert BookCampaign__DeadlineNotPassed();
        }
        if (raised >= fundingGoal) {
            revert BookCampaign__GoalNotReached();
        }

        state = State.Cancelled;
        emit FundingCancelled();
    }

    function claimRefund() external nonReentrant returns (uint256 amount) {
        if (state != State.Cancelled) {
            revert BookCampaign__InvalidState();
        }

        amount = contributions[msg.sender];
        if (amount == 0) {
            revert BookCampaign__NothingToClaim();
        }

        contributions[msg.sender] = 0;
        ipTokenAllocation[msg.sender] = 0;
        paymentToken.safeTransfer(msg.sender, amount);

        emit RefundClaimed(msg.sender, amount);
    }

    function claimIPTokens() external returns (uint256 amount) {
        if (state == State.Funding || state == State.Cancelled) {
            revert BookCampaign__InvalidState();
        }
        if (ipTokensClaimed[msg.sender]) {
            revert BookCampaign__NothingToClaim();
        }

        amount = ipTokenAllocation[msg.sender];
        if (amount == 0) {
            revert BookCampaign__NothingToClaim();
        }

        ipTokensClaimed[msg.sender] = true;
        ipToken.mint(msg.sender, amount);

        emit IPTokensClaimed(msg.sender, amount);
    }

    function publish(string calldata finalMetadataURI) external {
        if (msg.sender != author) {
            revert Ownable.OwnableUnauthorizedAccount(msg.sender);
        }
        if (state != State.Funded) {
            revert BookCampaign__InvalidState();
        }

        metadataURI = finalMetadataURI;
        state = State.Published;

        emit Published(finalMetadataURI);
    }

    function buyAccess() external nonReentrant {
        if (state != State.Published && state != State.TradingEnabled) {
            revert BookCampaign__InvalidState();
        }

        paymentToken.safeTransferFrom(msg.sender, address(revenueVault), accessPrice);
        revenueVault.recordRevenue(bookId, address(ipToken), accessPrice);
        accessNFT.mintAccess(msg.sender, bookId);
        salesRevenue += accessPrice;

        emit AccessPurchased(msg.sender, accessPrice);

        if (!escrowReleased && salesRevenue >= fundingGoal) {
            escrowReleased = true;
            uint256 amount = lockedAuthorFunds;
            lockedAuthorFunds = 0;
            paymentToken.safeTransfer(author, amount);
            emit AuthorEscrowReleased(amount);
        }
    }

    function enableTrading() external {
        if (state != State.Published) {
            revert BookCampaign__InvalidState();
        }
        if (block.timestamp < fundingEndTime + MARKET_LOCK_PERIOD) {
            revert BookCampaign__TradingLocked();
        }

        state = State.TradingEnabled;
        ipToken.enableTransfers();

        emit TradingEnabled();
    }

    function _finalizeFunding() internal {
        state = State.Funded;
        fundingEndTime = block.timestamp;

        uint256 authorUpfront = raised / 2;
        lockedAuthorFunds = raised - authorUpfront;
        paymentToken.safeTransfer(author, authorUpfront);

        emit FundingFinalized(raised, authorUpfront, lockedAuthorFunds);
    }
}
