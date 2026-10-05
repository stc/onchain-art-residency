// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract GenerativeSVG is ERC721 {

    using Strings for uint256;

    uint256 public nextTokenId;

    uint256 constant SIZE = 16;
    uint256 constant CELL = 64;

    constructor()
        ERC721("Wolfram Generative", "WOLFRAM")
    {}

    function mint() public {
        _safeMint(msg.sender, nextTokenId);
        nextTokenId++;
    }

    function getRule(uint256 tokenId)
        public
        pure
        returns (uint256)
    {
        uint256 seed = uint256(
            keccak256(
                abi.encodePacked(tokenId)
            )
        );

        return seed & 255;
    }

    function generateSVG(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        uint256 seed = uint256(
            keccak256(
                abi.encodePacked(tokenId)
            )
        );

        uint256 rule = seed & 255;

        uint16 row = uint16(seed);

        string memory path = "";

        for (uint256 y = 0; y < SIZE; y++) {

            for (uint256 x = 0; x < SIZE; x++) {

                uint16 mask =
                    uint16(1) << uint16(x);

                if ((row & mask) != 0) {

                    path = string(
                        abi.encodePacked(
                            path,
                            "M",
                            (x * CELL).toString(),
                            " ",
                            (y * CELL).toString(),
                            "h",
                            CELL.toString(),
                            "v",
                            CELL.toString(),
                            "h-",
                            CELL.toString(),
                            "z"
                        )
                    );
                }
            }

            uint16 left =
                uint16(
                    (uint32(row) << 1) |
                    (uint32(row) >> 15)
                );

            uint16 right =
                uint16(
                    (uint32(row) >> 1) |
                    (uint32(row) << 15)
                );

            uint16 next;

            for (uint256 x = 0; x < SIZE; x++) {

                uint16 mask =
                    uint16(1) << uint16(x);

                uint256 pattern = 0;

                if ((left & mask) != 0)
                    pattern += 4;

                if ((row & mask) != 0)
                    pattern += 2;

                if ((right & mask) != 0)
                    pattern += 1;

                if (
                    (rule & (uint256(1) << pattern)) != 0
                ) {
                    next |= mask;
                }
            }

            row = next;
        }

        string memory svg = string(
            abi.encodePacked(
                '<svg xmlns="http://www.w3.org/2000/svg"',
                ' width="1024" height="1024"',
                ' viewBox="0 0 1024 1024">',
                '<rect width="1024" height="1024" fill="black"/>',
                '<path d="',
                path,
                '" fill="white"/>',
                '</svg>'
            )
        );

        return svg;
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

        string memory svg = generateSVG(tokenId);

        string memory json = string(
            abi.encodePacked(
                '{"name":"Wolfram #',
                tokenId.toString(),
                '","description":"Fully on-chain Wolfram cellular automaton.","image":"data:image/svg+xml;base64,',
                Base64.encode(bytes(svg)),
                '"}'
            )
        );

        return string(
            abi.encodePacked(
                'data:application/json;base64,',
                Base64.encode(bytes(json))
            )
        );
    }
}