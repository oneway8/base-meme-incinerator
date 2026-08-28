// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title BaseMemeIncinerator
 * @dev Burn junk meme tokens to DEAD address & track cleaner tiers on Base
 */
interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract BaseMemeIncinerator {
    address public constant DEAD_ADDRESS = 0x000000000000000000000000000000000000dEaD;

    uint256 public constant BRONZE_THRESHOLD = 100;
    uint256 public constant SILVER_THRESHOLD = 300;
    uint256 public constant GOLD_THRESHOLD = 1000;
    uint256 public constant DIAMOND_THRESHOLD = 10000;

    mapping(address => mapping(address => bool)) public hasBurnedToken;
    mapping(address => uint256) public uniqueTokensBurned;
    mapping(address => uint256) public totalBurnTransactions;

    uint256 public globalBurnCount;
    uint256 public totalCleaners;

    event TokenBurned(address indexed user, address indexed token, uint256 amount, uint256 totalUniqueTokens);
    event BatchBurnExecuted(address indexed user, uint256 count, uint256 newTotalUnique);

    function burnToken(address token, uint256 amount) external {
        require(token != address(0) && token != DEAD_ADDRESS, "Invalid token");
        require(amount > 0, "Amount > 0");

        require(IERC20(token).transferFrom(msg.sender, DEAD_ADDRESS, amount), "Transfer failed");

        if (totalBurnTransactions[msg.sender] == 0) {
            totalCleaners++;
        }
        totalBurnTransactions[msg.sender]++;
        globalBurnCount++;

        if (!hasBurnedToken[msg.sender][token]) {
            hasBurnedToken[msg.sender][token] = true;
            uniqueTokensBurned[msg.sender]++;
        }

        emit TokenBurned(msg.sender, token, amount, uniqueTokensBurned[msg.sender]);
    }

    function batchBurn(address[] calldata tokens, uint256[] calldata amounts) external {
        require(tokens.length > 0 && tokens.length == amounts.length, "Invalid inputs");

        for (uint256 i = 0; i < tokens.length; i++) {
            if (tokens[i] != address(0) && tokens[i] != DEAD_ADDRESS && amounts[i] > 0) {
                if (IERC20(tokens[i]).transferFrom(msg.sender, DEAD_ADDRESS, amounts[i])) {
                    if (!hasBurnedToken[msg.sender][tokens[i]]) {
                        hasBurnedToken[msg.sender][tokens[i]] = true;
                        uniqueTokensBurned[msg.sender]++;
                    }
                    totalBurnTransactions[msg.sender]++;
                    globalBurnCount++;
                }
            }
        }

        emit BatchBurnExecuted(msg.sender, tokens.length, uniqueTokensBurned[msg.sender]);
    }

    function getTier(address user) external view returns (string memory) {
        uint256 count = uniqueTokensBurned[user];
        if (count >= DIAMOND_THRESHOLD) return "DIAMOND ECO GOD (10,000+)";
        if (count >= GOLD_THRESHOLD) return "GOLD INCINERATOR (1,000+)";
        if (count >= SILVER_THRESHOLD) return "SILVER JANITOR (300+)";
        if (count >= BRONZE_THRESHOLD) return "BRONZE SWEEPER (100+)";
        return "UNRANKED (<100)";
    }
}
