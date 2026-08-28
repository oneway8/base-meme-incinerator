// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./IncineratorBadgeNFT.sol";

/**
 * @title MemeIncinerator
 * @dev Burn junk meme tokens on Base and earn Dynamic Cleaner Badge NFTs
 * @notice Tier Thresholds:
 *   - Bronze:  100 unique token types
 *   - Silver:  300 unique token types
 *   - Gold:    1,000 unique token types
 *   - Diamond: 10,000 unique token types
 */
contract MemeIncinerator is Ownable {
    using SafeERC20 for IERC20;

    address public constant DEAD_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    uint256 public constant BRONZE_THRESHOLD = 100;
    uint256 public constant SILVER_THRESHOLD = 300;
    uint256 public constant GOLD_THRESHOLD = 1000;
    uint256 public constant DIAMOND_THRESHOLD = 10000;

    IncineratorBadgeNFT public immutable badgeNFT;

    // User => (Token Address => Has Burned)
    mapping(address => mapping(address => bool)) public hasBurnedToken;
    // User => Count of unique tokens burned
    mapping(address => uint256) public uniqueTokensBurned;
    // User => Total burn transaction count
    mapping(address => uint256) public totalBurnTransactions;
    // User => List of burned token addresses
    mapping(address => address[]) private _userBurnedTokens;

    // Global statistics
    uint256 public globalBurnCount;
    uint256 public totalCleaners;

    event TokenBurned(
        address indexed user,
        address indexed token,
        uint256 amount,
        uint256 totalUniqueTokens,
        IncineratorBadgeNFT.Tier tier
    );

    event BatchBurnExecuted(
        address indexed user,
        uint256 tokensCount,
        uint256 newTotalUnique,
        IncineratorBadgeNFT.Tier tier
    );

    constructor(address _badgeNFT) Ownable(msg.sender) {
        require(_badgeNFT != address(0), "Invalid badge address");
        badgeNFT = IncineratorBadgeNFT(_badgeNFT);
    }

    /**
     * @notice Burn a single meme token
     * @param token Address of ERC20 token to burn
     * @param amount Amount to burn
     */
    function burnToken(address token, uint256 amount) external {
        require(token != address(0) && token != DEAD_ADDRESS, "Invalid token address");
        require(amount > 0, "Amount must be > 0");

        _executeBurn(msg.sender, token, amount);

        IncineratorBadgeNFT.Tier tier = calculateTier(uniqueTokensBurned[msg.sender]);
        _syncBadge(msg.sender, tier);

        emit TokenBurned(msg.sender, token, amount, uniqueTokensBurned[msg.sender], tier);
    }

    /**
     * @notice Batch burn multiple meme tokens in a single transaction
     * @param tokens Array of token addresses
     * @param amounts Array of amounts corresponding to each token
     */
    function batchBurn(address[] calldata tokens, uint256[] calldata amounts) external {
        require(tokens.length > 0, "Empty tokens list");
        require(tokens.length == amounts.length, "Array length mismatch");

        for (uint256 i = 0; i < tokens.length; i++) {
            address token = tokens[i];
            uint256 amount = amounts[i];
            if (token != address(0) && token != DEAD_ADDRESS && amount > 0) {
                _executeBurn(msg.sender, token, amount);
            }
        }

        uint256 totalUnique = uniqueTokensBurned[msg.sender];
        IncineratorBadgeNFT.Tier tier = calculateTier(totalUnique);
        _syncBadge(msg.sender, tier);

        emit BatchBurnExecuted(msg.sender, tokens.length, totalUnique, tier);
    }

    function _executeBurn(address user, address token, uint256 amount) internal {
        // Transfer tokens from user directly to DEAD_ADDRESS
        IERC20(token).safeTransferFrom(user, DEAD_ADDRESS, amount);

        if (totalBurnTransactions[user] == 0) {
            totalCleaners++;
        }
        totalBurnTransactions[user]++;
        globalBurnCount++;

        // Track unique token
        if (!hasBurnedToken[user][token]) {
            hasBurnedToken[user][token] = true;
            uniqueTokensBurned[user]++;
            _userBurnedTokens[user].push(token);
        }
    }

    function _syncBadge(address user, IncineratorBadgeNFT.Tier tier) internal {
        if (tier != IncineratorBadgeNFT.Tier.NONE) {
            badgeNFT.mintOrUpdateBadge(user, tier, uniqueTokensBurned[user]);
        }
    }

    /**
     * @notice Calculate tier based on unique tokens burned count
     */
    function calculateTier(uint256 uniqueCount) public pure returns (IncineratorBadgeNFT.Tier) {
        if (uniqueCount >= DIAMOND_THRESHOLD) return IncineratorBadgeNFT.Tier.DIAMOND;
        if (uniqueCount >= GOLD_THRESHOLD) return IncineratorBadgeNFT.Tier.GOLD;
        if (uniqueCount >= SILVER_THRESHOLD) return IncineratorBadgeNFT.Tier.SILVER;
        if (uniqueCount >= BRONZE_THRESHOLD) return IncineratorBadgeNFT.Tier.BRONZE;
        return IncineratorBadgeNFT.Tier.NONE;
    }

    /**
     * @notice Get user stats for UI / Farcaster Mini-App
     */
    function getUserStats(address user)
        external
        view
        returns (
            uint256 uniqueCount,
            uint256 totalTxs,
            IncineratorBadgeNFT.Tier tier,
            string memory tierName,
            uint256 nextTierTarget,
            uint256 nftTokenId
        )
    {
        uniqueCount = uniqueTokensBurned[user];
        totalTxs = totalBurnTransactions[user];
        tier = calculateTier(uniqueCount);
        tierName = badgeNFT.getTierString(tier);
        nftTokenId = badgeNFT.userToTokenId(user);

        if (uniqueCount < BRONZE_THRESHOLD) {
            nextTierTarget = BRONZE_THRESHOLD - uniqueCount;
        } else if (uniqueCount < SILVER_THRESHOLD) {
            nextTierTarget = SILVER_THRESHOLD - uniqueCount;
        } else if (uniqueCount < GOLD_THRESHOLD) {
            nextTierTarget = GOLD_THRESHOLD - uniqueCount;
        } else if (uniqueCount < DIAMOND_THRESHOLD) {
            nextTierTarget = DIAMOND_THRESHOLD - uniqueCount;
        } else {
            nextTierTarget = 0;
        }
    }

    function getUserBurnedTokens(address user) external view returns (address[] memory) {
        return _userBurnedTokens[user];
    }
}
