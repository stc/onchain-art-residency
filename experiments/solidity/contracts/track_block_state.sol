// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract RomanBlockCounter is ERC721 {
    using Strings for uint256;

    uint256 private _nextTokenId = 1;

    constructor() ERC721("Roman Block Counter", "RBC") {}

    function mint() external {
        uint256 tokenId = _nextTokenId++;
        _safeMint(msg.sender, tokenId);
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override
        returns (string memory)
    {
        require(
            _ownerOf(tokenId) != address(0),
            "Token does not exist"
        );

        string memory svg = generateSVG();

        string memory json = string(
            abi.encodePacked(
                "{",
                    '"name":"Roman Block Counter #',
                    tokenId.toString(),
                    '",',
                    '"description":"A fully on-chain representation of the Ethereum block height expressed in Roman numerals.",',
                    '"attributes":[',
                        '{"trait_type":"Block","value":',
                        block.number.toString(),
                        '}',
                    '],',
                    '"image":"data:image/svg+xml;base64,',
                    Base64.encode(bytes(svg)),
                    '"',
                "}"
            )
        );

        return string(
            abi.encodePacked(
                "data:application/json;base64,",
                Base64.encode(bytes(json))
            )
        );
    }

    function getSVG() external view returns (string memory) {
        return generateSVG();
    }

    function generateSVG()
        internal
        view
        returns (string memory)
    {
        string memory roman = toRoman(block.number);

        return string(
            abi.encodePacked(
                '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="160" viewBox="0 0 640 160" shape-rendering="crispEdges">',
                '<rect x="0" y="0" width="640" height="160" fill="black"/>',
                '<g fill="none" stroke="white" stroke-width="1" opacity="0.05">',
                    '<path d="M0 40H640"/>',
                    '<path d="M0 80H640"/>',
                    '<path d="M0 120H640"/>',
                    '<path d="M80 0V160"/>',
                    '<path d="M160 0V160"/>',
                    '<path d="M240 0V160"/>',
                    '<path d="M320 0V160"/>',
                    '<path d="M400 0V160"/>',
                    '<path d="M480 0V160"/>',
                    '<path d="M560 0V160"/>',
                '</g>',
                '<text x="320" y="80" text-anchor="middle" dominant-baseline="middle" font-family="monospace" font-size="42" font-weight="400" letter-spacing="3" fill="white">',
                    roman,
                '</text>',
                '</svg>'
            )
        );
    }

    function toRoman(uint256 number)
        internal
        pure
        returns (string memory)
    {
        string memory result = "";

        if (number >= 1000000) {
            uint256 millions = number / 1000000;

            result = string(
                abi.encodePacked(
                    "(",
                    romanUnder3999(millions),
                    ")"
                )
            );

            number %= 1000000;
        }

        if (number >= 1000) {
            uint256 thousands = number / 1000;

            result = string(
                abi.encodePacked(
                    result,
                    "[",
                    romanUnder3999(thousands),
                    "]"
                )
            );

            number %= 1000;
        }

        if (number > 0) {
            result = string(
                abi.encodePacked(
                    result,
                    romanUnder3999(number)
                )
            );
        }

        return result;
    }

    function romanUnder3999(uint256 number)
        internal
        pure
        returns (string memory)
    {
        string memory result = "";

        while (number >= 1000) {
            result = string(abi.encodePacked(result, "M"));
            number -= 1000;
        }

        if (number >= 900) {
            result = string(abi.encodePacked(result, "CM"));
            number -= 900;
        } else if (number >= 500) {
            result = string(abi.encodePacked(result, "D"));
            number -= 500;

            while (number >= 100) {
                result = string(abi.encodePacked(result, "C"));
                number -= 100;
            }
        } else if (number >= 400) {
            result = string(abi.encodePacked(result, "CD"));
            number -= 400;
        } else {
            while (number >= 100) {
                result = string(abi.encodePacked(result, "C"));
                number -= 100;
            }
        }

        if (number >= 90) {
            result = string(abi.encodePacked(result, "XC"));
            number -= 90;
        } else if (number >= 50) {
            result = string(abi.encodePacked(result, "L"));
            number -= 50;

            while (number >= 10) {
                result = string(abi.encodePacked(result, "X"));
                number -= 10;
            }
        } else if (number >= 40) {
            result = string(abi.encodePacked(result, "XL"));
            number -= 40;
        } else {
            while (number >= 10) {
                result = string(abi.encodePacked(result, "X"));
                number -= 10;
            }
        }

        if (number == 9) {
            result = string(abi.encodePacked(result, "IX"));
        } else if (number >= 5) {
            result = string(abi.encodePacked(result, "V"));
            number -= 5;

            while (number >= 1) {
                result = string(abi.encodePacked(result, "I"));
                number -= 1;
            }
        } else if (number == 4) {
            result = string(abi.encodePacked(result, "IV"));
        } else {
            while (number >= 1) {
                result = string(abi.encodePacked(result, "I"));
                number -= 1;
            }
        }

        return result;
    }

    function currentBlock()
        external
        view
        returns (uint256)
    {
        return block.number;
    }
}