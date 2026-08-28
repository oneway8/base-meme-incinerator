// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

/**
 * @title IncineratorBadgeNFT
 * @dev 100% Onchain Dynamic SVG Badge NFT for Base Meme Incinerator
 */
contract IncineratorBadgeNFT is ERC721, Ownable {
    using Strings for uint256;
    using Strings for address;

    enum Tier { NONE, BRONZE, SILVER, GOLD, DIAMOND }

    address public incineratorContract;
    uint256 private _nextTokenId;

    mapping(address => uint256) public userToTokenId;
    mapping(uint256 => address) public tokenIdToUser;
    mapping(uint256 => Tier) public tokenTier;
    mapping(uint256 => uint256) public tokenBurnCount;

    event BadgeMinted(address indexed user, uint256 tokenId, Tier tier);
    event BadgeUpgraded(address indexed user, uint256 tokenId, Tier oldTier, Tier newTier);

    modifier onlyIncinerator() {
        require(msg.sender == incineratorContract, "Caller is not incinerator");
        _;
    }

    constructor() ERC721("Base Incinerator Cleaner Badge", "TRASH") Ownable(msg.sender) {}

    function setIncineratorContract(address _incinerator) external onlyOwner {
        incineratorContract = _incinerator;
    }

    function mintOrUpdateBadge(address user, Tier tier, uint256 uniqueCount) external onlyIncinerator returns (uint256) {
        require(tier != Tier.NONE, "Tier must be at least BRONZE");

        uint256 tokenId = userToTokenId[user];
        if (tokenId == 0) {
            _nextTokenId++;
            tokenId = _nextTokenId;
            userToTokenId[user] = tokenId;
            tokenIdToUser[tokenId] = user;
            tokenTier[tokenId] = tier;
            tokenBurnCount[tokenId] = uniqueCount;

            _safeMint(user, tokenId);
            emit BadgeMinted(user, tokenId, tier);
        } else {
            Tier oldTier = tokenTier[tokenId];
            tokenTier[tokenId] = tier;
            tokenBurnCount[tokenId] = uniqueCount;
            emit BadgeUpgraded(user, tokenId, oldTier, tier);
        }

        return tokenId;
    }

    function getTierString(Tier tier) public pure returns (string memory) {
        if (tier == Tier.BRONZE) return "BRONZE SWEEPER";
        if (tier == Tier.SILVER) return "SILVER JANITOR";
        if (tier == Tier.GOLD) return "GOLD INCINERATOR";
        if (tier == Tier.DIAMOND) return "DIAMOND ECO GOD";
        return "UNRANKED";
    }

    function getTierColor(Tier tier) public pure returns (string memory color1, string memory color2) {
        if (tier == Tier.BRONZE) return ("#CD7F32", "#8B4513");
        if (tier == Tier.SILVER) return ("#C0C0C0", "#708090");
        if (tier == Tier.GOLD) return ("#FFD700", "#FF8C00");
        if (tier == Tier.DIAMOND) return ("#00FFFF", "#0052FF"); // Base Blue to Cyan
        return ("#333333", "#111111");
    }

    function generateSVG(uint256 tokenId) public view returns (string memory) {
        Tier tier = tokenTier[tokenId];
        uint256 count = tokenBurnCount[tokenId];
        address user = tokenIdToUser[tokenId];
        (string memory c1, string memory c2) = getTierColor(tier);
        string memory tierName = getTierString(tier);

        return string(
            abi.encodePacked(
                '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400" width="100%" height="100%">',
                '<defs>',
                '<linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">',
                '<stop offset="0%" stop-color="#0B0E14" />',
                '<stop offset="100%" stop-color="#1A202C" />',
                '</linearGradient>',
                '<linearGradient id="tierGrad" x1="0%" y1="0%" x2="100%" y2="100%">',
                '<stop offset="0%" stop-color="', c1, '" />',
                '<stop offset="100%" stop-color="', c2, '" />',
                '</linearGradient>',
                '</defs>',
                '<rect width="400" height="400" rx="24" fill="url(#bg)" stroke="url(#tierGrad)" stroke-width="4"/>',
                '<text x="200" y="70" font-family="sans-serif" font-size="20" font-weight="bold" fill="#0052FF" text-anchor="middle">BASE MEME INCINERATOR</text>',
                '<circle cx="200" cy="180" r="70" fill="url(#tierGrad)" opacity="0.2" />',
                unicode'<text x="200" y="195" font-size="64" text-anchor="middle">🔥</text>',
                '<rect x="60" y="270" width="280" height="40" rx="12" fill="url(#tierGrad)"/>',
                '<text x="200" y="296" font-family="sans-serif" font-size="16" font-weight="bold" fill="#000000" text-anchor="middle">', tierName, '</text>',
                '<text x="200" y="340" font-family="sans-serif" font-size="14" fill="#A0AEC0" text-anchor="middle">Unique Tokens Burned: ', count.toString(), '</text>',
                '<text x="200" y="365" font-family="monospace" font-size="11" fill="#718096" text-anchor="middle">', Strings.toHexString(uint256(uint160(user)), 20), '</text>',
                '</svg>'
            )
        );
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);

        Tier tier = tokenTier[tokenId];
        uint256 count = tokenBurnCount[tokenId];
        string memory tierName = getTierString(tier);
        string memory svg = generateSVG(tokenId);
        string memory imageURI = string(abi.encodePacked("data:image/svg+xml;base64,", Base64.encode(bytes(svg))));

        string memory json = Base64.encode(
            bytes(
                abi.encodePacked(
                    '{"name": "Base Cleaner Badge #', tokenId.toString(),
                    '", "description": "Official Proof-of-Burn Cleaner Badge on Base Network", ',
                    '"image": "', imageURI, '", ',
                    '"attributes": [',
                    '{"trait_type": "Tier", "value": "', tierName, '"},',
                    '{"trait_type": "Unique Tokens Burned", "value": ', count.toString(), '}',
                    ']}'
                )
            )
        );

        return string(abi.encodePacked("data:application/json;base64,", json));
    }
}
