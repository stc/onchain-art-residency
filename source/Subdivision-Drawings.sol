// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";

contract SubdivisionDrawings is ERC721, ERC2981, Ownable {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant MAX_PUBLIC_TOKEN_ID = 64;
    uint256 private constant MAX_WALLET_TOKENS = 32;
    uint256 private constant UINT32_MASK = 0xffffffff;
    uint256 private constant ONE = 1e18;
    uint256 private constant SUB_MAX_DEPTH = 8;
    uint256 private constant SUB_SPLIT_PROBABILITY = 96e16;
    uint256 private constant SUB_MIN_LEAF_RATIO = 6e15;
    uint256 private constant SUB_LARGE_LEAF_AREA_RATIO = 2e16;
    uint256 private constant SUB_LEAF_INDEX_FONT_RATIO = 13333333333333333;
    uint256 private constant SUB_CONTOUR_WIDTH_RATIO = 1e15;
    uint256 private constant SUB_ANIMATION_PADDING_RATIO = 4e16;
    uint256 private constant SUB_SVG_MIN_HEIGHT_RATIO = 5e16;
    uint256 private constant SUB_PALETTE_COUNT = 17;

    struct SubRandom {
        uint256 state;
    }

    struct SubAccent {
        uint256 index;
    }

    constructor() ERC721("subdivision-drawings", "DRAW") Ownable(msg.sender) {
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
        SubRandom memory paletteRng = SubRandom(mixSeed(tokenId));
        uint256 paletteIndex = random(paletteRng)
            * SUB_PALETTE_COUNT / ONE;
        SubRandom memory rng = SubRandom(mixSeed(tokenId));
        uint256[5] memory order;
        uint256[5] memory heights;
        uint256 svgMinHeight = 1_000 * SUB_SVG_MIN_HEIGHT_RATIO / ONE;

        for (uint256 i = 0; i < 5; i++) {
            order[i] = i;
        }

        for (uint256 i = 5; i > 1; i--) {
            uint256 j = random(rng) * i / ONE;
            uint256 temp = order[i - 1];
            order[i - 1] = order[j];
            order[j] = temp;
        }

        uint256 remaining = 1_000;
        for (uint256 i = 0; i < 5; i++) {
            if (i == 4) {
                heights[i] = svgMinHeight
                    + random(rng) * (remaining - 2 * svgMinHeight) / ONE;
            } else {
                uint256 maximum = remaining
                    - (4 - i) * svgMinHeight
                    - svgMinHeight;
                heights[i] = svgMinHeight
                    + random(rng)
                    * (maximum - svgMinHeight + 1)
                    / ONE;
            }
            remaining -= heights[i];
        }

        string memory svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000" shape-rendering="crispEdges">';
        uint256 y;
        for (uint256 i = 0; i < 5; i++) {
            svg = string.concat(
                svg,
                '<rect x="0" y="',
                toString(y),
                '" width="1000" height="',
                toString(heights[i]),
                '" fill="',
                svgFill(order[i], paletteIndex),
                '"/>'
            );
            y += heights[i];
        }

        svg = svgBitStripes(svg, tokenId, y, remaining, paletteIndex);

        return string.concat(svg, '</svg>');
    }

    function svgBitStripes(
        string memory svg,
        uint256 tokenId,
        uint256 y,
        uint256 remaining,
        uint256 paletteIndex
    ) internal pure returns (string memory) {
        for (uint256 i = 0; i < 7; i++) {
            uint256 x = i * 1_000 / 7;
            uint256 nextX = (i + 1) * 1_000 / 7;
            bool bit = ((tokenId >> (6 - i)) & 1) == 1;
            svg = string.concat(
                svg,
                '<rect x="',
                toString(x),
                '" y="',
                toString(y),
                '" width="',
                toString(nextX - x),
                '" height="',
                toString(remaining),
                '" fill="',
                svgBitFill(paletteIndex, bit),
                '"/>'
            );
        }
        return svg;
    }

    function svgFill(uint256 color, uint256 paletteIndex)
        internal
        pure
        returns (string memory)
    {
        if (color == 0) return palettePrimary(paletteIndex);
        if (color == 1) return paletteSecondary(paletteIndex);
        if (color == 2) return paletteSecondary(paletteIndex);
        if (color == 3) return palettePrimary(paletteIndex);
        return paletteSecondary(paletteIndex);
    }

    function svgBitFill(uint256 paletteIndex, bool bit)
        internal
        pure
        returns (string memory)
    {
        return bit
            ? palettePrimary(paletteIndex)
            : paletteSecondary(paletteIndex);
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
            '{"name":"SUB-DIV-DRAW #',
            toString(tokenId),
            '","description":"Subdivision Drawings, to be drawn as instructed in the pseudocode.","image":"data:image/svg+xml;base64,',
            base64(bytes(generateSVG(tokenId))),
            '","animation_url":"',
            animationHtml(tokenId),
            '"}'
        );

        return string.concat('data:application/json;base64,', base64(bytes(json)));
    }

    /// @notice Returns a self-contained HTML animation as a data URI.
    /// @dev The JavaScript source and the HTML wrapper are generated on-chain,
    ///      so marketplaces do not need to load a renderer from a server.
    function animationHtml(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        string memory html = string.concat(
            '<!doctype html><html><head>',
            '<meta charset="utf-8">',
            '<meta name="viewport" content="width=device-width,initial-scale=1">',
            '<style>html,body,canvas{width:100%;height:100%;margin:0;display:block;background:#000}body{overflow:hidden}</style>',
            '</head><body><canvas id="canvas"></canvas><script>',
            generateSource(tokenId),
            '</script></body></html>'
        );

        return string.concat(
            'data:text/html;base64,',
            base64(bytes(html))
        );
    }

    /// @notice Returns the deterministic renderer generated from the current JS source.
    function rendererSource(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        string memory source = string.concat('const TOKEN_ID=', toString(tokenId), ';',
            '(()=>{const b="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',
            'zF+HaC9GLBTkHYoDqPmv/wJifijzdCIAAA==";(async()=>{const s=await new Response(new Blob([Uint8Array.from(atob(b),c=>c.charCodeAt(0))]).stream().pipeThrough(new DecompressionStream("gzip"))).text();eval(s)})()})();'
        );
        return source;
    }
    function generateSource(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        return rendererSource(tokenId);
    }

    function generatePseudocode(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        SubAccent memory accent0 = selectedPalette(tokenId);
        return string.concat(
            pseudocodeHeader(tokenId, accent0),
            pseudocodeSteps()
        );
    }

    function pseudocodeHeader(
        uint256 tokenId,
        SubAccent memory accent0
    )
        internal
        pure
        returns (string memory)
    {
        string memory intro = string.concat(
            'SUB-DIV STRUCTURE #',
            toString(tokenId),
            '\n\n',
            'Start with an empty canvas.\n\n'
        );
        string memory paletteLines = string.concat(
            '- Use ',
            palettePrimary(accent0.index),
            ' as the primary and ',
            paletteSecondary(accent0.index),
            ' as the background color for the composition elements.\n',
            '- Reserve ',
            toFixed(SUB_ANIMATION_PADDING_RATIO * 100 * 100 / ONE, 2),
            '% of the shorter canvas side as an inset on every edge; subdivide and animate only the inset rectangle.\n',
            '- Draw each rectangle with a ',
            toFixed(SUB_CONTOUR_WIDTH_RATIO * 100 * 100 / ONE, 2),
            '% of the inset rectangle\'s shorter side contour in the contrasting palette color.\n',
            '- Outline the inset rectangle with a one-pixel contrasting border.\n',
            '- Large pieces (at least ',
            toString(SUB_LARGE_LEAF_AREA_RATIO * 100 / ONE),
            '% of the inset composition area) show their zero-based leaf index in the contrasting color.\n'
        );
        return string.concat(
            intro,
            'Colors\n',
            paletteLines,
            toFixed(SUB_LEAF_INDEX_FONT_RATIO * 100 * 100 / ONE, 2),
            '% of the inset rectangle\'s shorter side contrasting label at the top-left.\n\n'
        );
    }

    function pseudocodeSteps()
        internal
        pure
        returns (string memory)
    {
        string memory firstSteps = string.concat(
            'Steps\n',
            '1. Fill the canvas with the selected palette background color.\n',
            '2. Inside the inset rectangle, cut once with a horizontal or vertical line, chosen with equal probability, between 10% and 90% along its length. The first piece gets palette primary and the second piece gets palette background.\n',
            '3. Keep cutting. Each rectangle is cut across its shape: wider than 1.25 times its height, a vertical line 50% of the time; taller than 1.25 times its width, 10%; otherwise 40%. If that direction would leave a side too short, cut the other way.\n'
        );
        string memory middleSteps = string.concat(
            '4. Cuts below the first one land near an edge, not in the middle: 2% to 10% or 90% to 98% along the cut. This leaves one large piece beside narrow pieces.\n',
            '5. The two sides of the first cut are always cut once more. After that, each rectangle has a ',
            toString(SUB_SPLIT_PROBABILITY * 100 / ONE),
            '% chance of being cut again; otherwise it is a final piece. Stop at depth ',
            toString(SUB_MAX_DEPTH),
            '.\n'
        );
        string memory colorSteps = string.concat(
            '6. No piece is thinner than ',
            toFixed(SUB_MIN_LEAF_RATIO * 100 * 10 / ONE, 1),
            '% of the inset rectangle\'s shorter side. Rectangles too small to cut in either direction stay whole.\n'
        );
        string memory drawSteps = string.concat(
            '7. Color each final piece with the palette primary or background color.\n',
            '8. Draw each final piece over the background in leaf order with a ',
            toFixed(SUB_CONTOUR_WIDTH_RATIO * 100 * 100 / ONE, 2),
            '% of the inset rectangle\'s shorter side contrasting contour.\n',
            '9. Immediately after each piece at least ',
            toString(SUB_LARGE_LEAF_AREA_RATIO * 100 / ONE),
            '% of the inset composition area, draw its zero-based leaf index in an adjustable ',
            toFixed(SUB_LEAF_INDEX_FONT_RATIO * 100 * 100 / ONE, 2),
            '% of the inset rectangle\'s shorter side contrasting label at its top-left corner. This puts the label one z-order step above its piece and below subsequent pieces.\n\n',
            'Optional Improvements\n',
            '- About 65% of sufficiently tall pieces move vertically, upward or downward, with a randomly selected top or bottom edge deforming.\n',
            '- Vertical movement waits 5 to 12 seconds between actions and rests frequently; movement eases to a stop rather than bouncing.\n',
            '- Moving edges resize toward signed targets, waiting 12 to 24 seconds between changes and holding their reached size without oscillation.\n',
            '- Leaves are grouped by side and horizontal band. Groups occasionally move 3% to 30% of the canvas width for 0.35 to 1.2 seconds, then ease to a stop; groups wait 7 to 15 seconds and wrap horizontally.\n',
            '- On the first click, up to five moving pieces make a slow 25% to 45% movement over 1.2 to 3.2 seconds; each later click regenerates the composition and starts the same movement immediately.\n',
            '- Other pieces blink deliberately, and movement/blink events make short sounds.'
        );
        return string.concat(
            firstSteps,
            string.concat(
                middleSteps,
                string.concat(colorSteps, drawSteps)
            )
        );
    }

    function palettePrimary(uint256 index)
        internal
        pure
        returns (string memory)
    {
        if (index == 0) return '#000';
        if (index == 1) return '#f00';
        if (index == 2) return '#00d';
        if (index == 3) return '#ddd';
        if (index == 4) return '#ddd';
        if (index == 5) return '#0d0';
        if (index == 6) return '#ffb000';
        if (index == 7) return '#fd0';
        if (index == 8) return '#55ff55';
        if (index == 9) return '#ff55ff';
        if (index == 10) return '#00ffff';
        if (index == 11) return '#fff';
        if (index == 12) return '#fff';
        if (index == 13) return '#009';
        if (index == 14) return '#060';
        if (index == 15) return '#000';
        return '#060';
    }

    function paletteSecondary(uint256 index)
        internal
        pure
        returns (string memory)
    {
        if (index == 0) return '#ddd';
        if (index == 1) return '#aaa';
        if (index == 2) return '#ddd';
        if (index == 3) return '#00d';
        if (index == 4) return '#000';
        if (index == 5) return '#061006';
        if (index == 6) return '#100b00';
        if (index == 7) return '#061018';
        if (index == 8) return '#f00';
        if (index == 9) return '#22d';
        if (index == 10) return '#f0f';
        if (index == 11) return '#f00';
        if (index == 12) return '#000';
        if (index == 13) return '#ffb000';
        if (index == 14) return '#ffb000';
        if (index == 15) return '#ffb000';
        return '#ddd';
    }

    function selectedPalette(uint256 tokenId)
        internal
        pure
        returns (SubAccent memory accent)
    {
        SubRandom memory rng = SubRandom(mixSeed(tokenId));
        accent.index = random(rng) * SUB_PALETTE_COUNT / ONE;
    }

    function random(SubRandom memory rng) internal pure returns (uint256) {
        rng.state = (rng.state + 0x6d2b79f5) & UINT32_MASK;
        uint256 s = rng.state;
        uint256 t = ((s ^ (s >> 15)) * (s | 1)) & UINT32_MASK;
        t ^= (t + (((t ^ (t >> 7)) * (t | 61)) & UINT32_MASK)) & UINT32_MASK;
        return ((t ^ (t >> 14)) & UINT32_MASK) * ONE / RANDOM_MODULUS;
    }

    function mixSeed(uint256 seed) internal pure returns (uint256) {
        uint256 state = seed & UINT32_MASK;
        state = ((state ^ (state >> 16)) * 2_246_822_507) & UINT32_MASK;
        state = ((state ^ (state >> 13)) * 3_266_483_099) & UINT32_MASK;
        return (state ^ (state >> 16)) & UINT32_MASK;
    }

    function toFixed(uint256 value, uint256 decimals)
        internal
        pure
        returns (string memory)
    {
        uint256 scale = 10 ** decimals;
        string memory fraction = toString(value % scale);
        while (bytes(fraction).length < decimals) {
            fraction = string.concat('0', fraction);
        }
        return string.concat(toString(value / scale), '.', fraction);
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
