// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SVG {
    function getSVG(uint256 n) public pure returns (string memory) {
        return string(
            abi.encodePacked(
                '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512">',
                '<rect width="512" height="512" fill="black"/>',
                '<circle cx="256" cy="256" r="',
                uint2str(n),
                '" fill="white"/>',
                '</svg>'
            )
        );
    }

    function uint2str(uint256 n) internal pure returns (string memory) {
        if (n == 0) return "0";

        uint256 temp = n;
        uint256 digits;

        while (temp != 0) {
            digits++;
            temp /= 10;
        }

        bytes memory buffer = new bytes(digits);

        while (n != 0) {
            digits--;
            buffer[digits] = bytes1(uint8(48 + n % 10));
            n /= 10;
        }

        return string(buffer);
    }
}