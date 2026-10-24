// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";

contract PatternFlow is ERC721, ERC2981, Ownable {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant POSITION_SCALE = 1_000_000;
    uint256 private constant CANVAS_SIZE = 1_000;
    uint256 private constant MAX_PUBLIC_TOKEN_ID = 127;
    uint256 private constant MAX_WALLET_TOKENS = 10;


    constructor() ERC721("Pattern Flow", "FLOW") Ownable(msg.sender) {
        _setDefaultRoyalty(msg.sender, 1_000);
    }

    function mint(address recipient, uint256 tokenId) external onlyOwner {
        _safeMint(recipient, tokenId);
    }

    function publicMint(uint256 tokenId) external {
        require(tokenId <= MAX_PUBLIC_TOKEN_ID, "Token ID out of range");
        require(_ownerOf(tokenId) == address(0), "Token already minted");
        _safeMint(msg.sender, tokenId);
    }

    function setRoyaltyRecipient(address recipient) external onlyOwner {
        _setDefaultRoyalty(recipient, 1_000);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC2981)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    function _update(address to, uint256 tokenId, address auth)
        internal
        override
        returns (address)
    {
        address from = _ownerOf(tokenId);
        if (to != address(0) && from != to) {
            require(
                balanceOf(to) < MAX_WALLET_TOKENS,
                "Wallet token limit reached"
            );
        }
        return super._update(to, tokenId, auth);
    }

    function generateSVG(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        uint256 stateSeed = tokenId;
        uint256 state = 0;
        for (uint256 x = 0; x < 16; x++) {
            stateSeed = nextRandom(stateSeed);
            if (stateSeed < RANDOM_MODULUS / 2) state |= uint256(1) << x;
        }

        stateSeed = nextRandom(stateSeed);
        uint256 ruleA_DOWN = stateSeed % 256;
        stateSeed = nextRandom(stateSeed);
        uint256 ruleB_DOWN = stateSeed % 256;
        stateSeed = nextRandom(stateSeed);
        uint256 ruleA_UP = stateSeed % 256;
        stateSeed = nextRandom(stateSeed);
        uint256 ruleB_UP = stateSeed % 256;

        stateSeed = nextRandom(stateSeed);
        uint256 interval_DOWN = 2 + (stateSeed % 19);
        stateSeed = nextRandom(stateSeed);
        uint256 interval_UP = 2 + (stateSeed % 19);
        uint256 state_DOWN = state;
        uint256 state_UP = state;
        string memory svg = string.concat(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" shape-rendering="crispEdges">',
            '<rect width="16" height="16" fill="black"/>',
            '<path fill="white" d="'
        );

        svg = appendState(svg, state, 8, 1);
        for (uint256 row = 0; row < 7; row++) {
            state_DOWN = evolveState(
                state_DOWN, row, ruleA_DOWN, ruleB_DOWN, interval_DOWN
            );
            svg = appendState(svg, state_DOWN, 9 + row, 1);
        }
        for (uint256 row = 0; row < 8; row++) {
            state_UP = evolveState(
                state_UP, row, ruleA_UP, ruleB_UP, interval_UP
            );
            svg = appendState(svg, state_UP, 7 - row, 1);
        }

        return string.concat(svg, '"/></svg>');
    }

    function evolveState(
        uint256 state,
        uint256 step,
        uint256 ruleA,
        uint256 ruleB,
        uint256 interval
    ) internal pure returns (uint256 next) {
        uint256 spacing = 3 + (step / interval);
        for (uint256 x = 0; x < 16; x++) {
            uint256 left = (state >> ((x + 15) % 16)) & 1;
            uint256 center = (state >> x) & 1;
            uint256 right = (state >> ((x + 1) % 16)) & 1;
            uint256 rule = x % spacing == 0 ? ruleA : ruleB;
            uint256 pattern = (left << 2) | (center << 1) | right;
            if (((rule >> pattern) & 1) == 1) next |= uint256(1) << x;
        }
    }

    function appendState(
        string memory svg,
        uint256 state,
        uint256 y,
        uint256 cellSize
    ) internal pure returns (string memory) {
        uint256 x;
        while (x < 16) {
            if (((state >> x) & 1) == 0) {
                x++;
                continue;
            }

            uint256 start = x;
            while (x < 16 && ((state >> x) & 1) == 1) x++;
            uint256 width = x - start;
            svg = string.concat(
                svg,
                'M',
                toString(start * cellSize),
                ' ',
                toString(y),
                'h',
                toString(width * cellSize),
                'v',
                toString(cellSize),
                'h-',
                toString(width * cellSize),
                'z'
            );
        }
        return svg;
    }

    function svgURI(uint256 tokenId) public pure returns (string memory) {
        return string.concat(
            'data:image/svg+xml;utf8,',
            generateSVG(tokenId)
        );
    }

    function tokenURI(uint256 tokenId)
        public
        pure
        override
        returns (string memory)
    {
        string memory json = string.concat(
            '{"name":"Pattern Flow #',
            toString(tokenId),
            '","description":"A mirrored pair of classical one-dimensional cellular automata generated from the token ID.","image":"data:image/svg+xml;base64,',
            base64(bytes(generateSVG(tokenId))),
            '"}'
        );

        return string.concat('data:application/json;base64,', base64(bytes(json)));
    }

    function nextRandom(uint256 state) internal pure returns (uint256) {
        return (1_664_525 * state + 1_013_904_223) % RANDOM_MODULUS;
    }

    function randomInteger(
        uint256 state,
        uint256 minimum,
        uint256 maximum
    ) internal pure returns (uint256) {
        return minimum + (state * (maximum - minimum + 1)) / RANDOM_MODULUS;
    }


    function signedString(int256 value) internal pure returns (string memory) {
        if (value < 0) {
            return string.concat('-', toString(uint256(-value)));
        }
        return string.concat('+', toString(uint256(value)));
    }

    function toDecimal(uint256 value, uint256 decimals)
        internal
        pure
        returns (string memory)
    {
        uint256 scale = 10 ** decimals;
        uint256 whole = value / scale;
        uint256 fraction = value % scale;
        if (fraction == 0) return toString(whole);

        string memory fractionString = toString(fraction);
        while (bytes(fractionString).length < decimals) {
            fractionString = string.concat('0', fractionString);
        }
        while (bytes(fractionString)[bytes(fractionString).length - 1] == '0') {
            bytes memory trimmed = bytes(fractionString);
            assembly {
                mstore(trimmed, sub(mload(trimmed), 1))
            }
            fractionString = string(trimmed);
        }
        return string.concat(toString(whole), '.', fractionString);
    }

    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return '0';

        uint256 digits;
        uint256 copy = value;
        while (copy != 0) {
            digits++;
            copy /= 10;
        }

        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + (value % 10)));
            value /= 10;
        }
        return string(buffer);
    }

    function base64(bytes memory data) internal pure returns (string memory) {
        bytes memory table = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        if (data.length == 0) return '';

        bytes memory result = new bytes(4 * ((data.length + 2) / 3));
        for (uint256 index = 0; index < data.length; index += 3) {
            uint256 value = uint256(uint8(data[index])) << 16;
            if (index + 1 < data.length) value |= uint256(uint8(data[index + 1])) << 8;
            if (index + 2 < data.length) value |= uint256(uint8(data[index + 2]));

            result[4 * index / 3] = table[(value >> 18) & 0x3F];
            result[4 * index / 3 + 1] = table[(value >> 12) & 0x3F];
            result[4 * index / 3 + 2] = index + 1 < data.length
                ? table[(value >> 6) & 0x3F]
                : bytes1('=');
            result[4 * index / 3 + 3] = index + 2 < data.length
                ? table[value & 0x3F]
                : bytes1('=');
        }
        return string(result);
    }
}
