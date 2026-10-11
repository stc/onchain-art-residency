// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

/// @title Grid Onchain
/// @notice Derives a grid pattern and renders it as a static SVG from a token ID.
contract GridOnchain {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant POSITION_SCALE = 1_000_000;
    uint256 private constant CANVAS_SIZE = 1_000;
    uint256 private constant MIN_LINE_COUNT = 100;
    uint256 private constant MAX_LINE_COUNT = 500;
    uint256 private constant MIN_SPEED = 4;
    uint256 private constant MAX_SPEED = 30;
    uint256 private constant MAX_MODULO = 50;

    struct Area {
        uint256 position;
        uint256 lineCount;
        int256 speed;
        uint256 moduloA;
        uint256 moduloB;
    }

    function getAreas(uint256 tokenId) public pure returns (Area[] memory result) {
        result = new Area[](tokenId);
        if (tokenId == 0) return result;

        uint256 state = tokenId % RANDOM_MODULUS;
        uint256[] memory positions = new uint256[](tokenId);

        for (uint256 index = 0; index + 1 < tokenId; index++) {
            state = nextRandom(state);
            positions[index] = state;
        }
        positions[tokenId - 1] = RANDOM_MODULUS;
        sort(positions);

        for (uint256 index = 0; index < tokenId; index++) {
            state = nextRandom(state);
            uint256 lineCount = randomInteger(state, MIN_LINE_COUNT, MAX_LINE_COUNT);

            state = nextRandom(state);
            uint256 magnitude = MIN_SPEED +
                (state * (MAX_SPEED - MIN_SPEED + 1)) /
                RANDOM_MODULUS;

            state = nextRandom(state);
            int256 speed = state < RANDOM_MODULUS / 2
                ? -int256(magnitude)
                : int256(magnitude);

            state = nextRandom(state);
            uint256 moduloA = 1 + (state * MAX_MODULO) / RANDOM_MODULUS;

            state = nextRandom(state);
            uint256 moduloB = 1 + (state * MAX_MODULO) / RANDOM_MODULUS;

            result[index] = Area({
                position: positions[index] == RANDOM_MODULUS
                    ? POSITION_SCALE
                    : (positions[index] * POSITION_SCALE) / RANDOM_MODULUS,
                lineCount: lineCount,
                speed: speed,
                moduloA: moduloA,
                moduloB: moduloB
            });
        }
    }

    function generateSVG(uint256 tokenId) external pure returns (string memory) {
        Area[] memory generated = getAreas(tokenId);
        string memory svg = string.concat(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000">',
            '<rect width="1000" height="1000" fill="black"/>',
            '<g stroke="white" stroke-width="1">'
        );

        uint256 left;
        for (uint256 areaIndex = 0; areaIndex < generated.length; areaIndex++) {
            Area memory area = generated[areaIndex];
            uint256 right = (area.position * CANVAS_SIZE) / POSITION_SCALE;

            for (uint256 lineIndex = 0; lineIndex < area.lineCount; lineIndex++) {
                if (
                    lineIndex % area.moduloA != 0 &&
                    lineIndex % area.moduloB != 0
                ) continue;

                uint256 y = (lineIndex * CANVAS_SIZE) / area.lineCount;
                svg = string.concat(
                    svg,
                    '<line x1="',
                    toString(left),
                    '" y1="',
                    toString(y),
                    '" x2="',
                    toString(right),
                    '" y2="',
                    toString(y),
                    '"/>'
                );
            }
            left = right;
        }

        return string.concat(svg, '</g></svg>');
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

    function sort(uint256[] memory values) internal pure {
        for (uint256 index = 1; index < values.length; index++) {
            uint256 value = values[index];
            uint256 cursor = index;
            while (cursor > 0 && values[cursor - 1] > value) {
                values[cursor] = values[cursor - 1];
                cursor--;
            }
            values[cursor] = value;
        }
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
}
