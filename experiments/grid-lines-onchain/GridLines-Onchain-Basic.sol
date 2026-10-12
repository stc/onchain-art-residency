// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @title Grid Lines Onchain
/// @notice Generates deterministic equal-spaced grid lines from a token ID.
contract GridOnchain is ERC721, Ownable {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant POSITION_SCALE = 1_000_000;
    uint256 private constant CANVAS_SIZE = 1_000;
    uint256 private constant MIN_LINES = 1;
    uint256 private constant MAX_LINES = 300;
    uint256 private constant MIN_SPEED = 4;
    uint256 private constant MAX_SPEED = 30;

    struct Area {
        uint256 position;
        uint256 lineCount;
        int256 speed;
    }

    constructor() ERC721("Grid Lines", "GRID") Ownable(msg.sender) {}

    function mint(address recipient, uint256 tokenId) external onlyOwner {
        _safeMint(recipient, tokenId);
    }

    function getAreas(uint256 tokenId)
        public
        pure
        returns (Area[] memory areas)
    {
        areas = new Area[](tokenId);
        if (tokenId == 0) return areas;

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
            uint256 lineCount = randomInteger(state, MIN_LINES, MAX_LINES);

            state = nextRandom(state);
            uint256 magnitude = randomInteger(state, MIN_SPEED, MAX_SPEED);

            state = nextRandom(state);
            int256 speed = state < RANDOM_MODULUS / 2
                ? -int256(magnitude)
                : int256(magnitude);

            areas[index] = Area({
                position: positions[index] == RANDOM_MODULUS
                    ? POSITION_SCALE
                    : (positions[index] * POSITION_SCALE) / RANDOM_MODULUS,
                lineCount: lineCount,
                speed: speed
            });
        }
    }

    /// @notice Returns the generated SVG for a token ID.
    function generateSVG(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        uint256 spacing = (CANVAS_SIZE * POSITION_SCALE) / (tokenId + 1);
        uint256 remaining = CANVAS_SIZE * POSITION_SCALE - spacing;

        return string.concat(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000">',
            '<rect width="1000" height="1000" fill="black"/>',
            '<defs><pattern id="grid-lines" width="',
            toDecimal(spacing, 6),
            '" height="1000" patternUnits="userSpaceOnUse"><line x1="0" y1="0" x2="0" y2="1000" stroke="white" stroke-width="1"/></pattern></defs>',
            '<rect x="',
            toDecimal(spacing, 6),
            '" width="',
            toDecimal(remaining, 6),
            '" height="1000" fill="url(#grid-lines)"/></svg>'
        );
    }

    /// @notice Returns the generated SVG as a standalone data URI.
    function svgURI(uint256 tokenId) public pure returns (string memory) {
        return string.concat(
            'data:image/svg+xml;utf8,',
            generateSVG(tokenId)
        );
    }

    /// @notice ERC-721-compatible metadata URI containing the generated SVG.
    function tokenURI(uint256 tokenId)
        public
        pure
        override
        returns (string memory)
    {
        string memory json = string.concat(
            '{"name":"Grid Lines #',
            toString(tokenId),
            '","description":"Deterministic equal-spaced grid lines derived from the token ID.","image":"',
            jsonEscape(svgURI(tokenId)),
            '"}'
        );

        return string.concat('data:application/json;base64,', base64(bytes(json)));
    }

    function jsonEscape(string memory value)
        internal
        pure
        returns (string memory)
    {
        bytes memory input = bytes(value);
        bytes memory output = new bytes(input.length * 2);
        uint256 length;

        for (uint256 index = 0; index < input.length; index++) {
            if (input[index] == '"' || input[index] == '\\') {
                output[length++] = '\\';
            }
            output[length++] = input[index];
        }

        assembly {
            mstore(output, length)
        }
        return string(output);
    }

    /// @notice Returns the exact pseudocode and values derived from a token ID.
    function generatePseudocode(uint256 tokenId)
        external
        pure
        returns (string memory)
    {
        Area[] memory areas = getAreas(tokenId);
        string memory output = string.concat(
            'TOKEN_ID = ',
            toString(tokenId),
            ' (INPUT TOKEN ID)\n\n',
            'CONSTANT RANDOM_MODULUS = 2^32\n',
            'CONSTANT MIN_LINES = 1\n',
            'CONSTANT MAX_LINES = 300\n',
            'CONSTANT MIN_SPEED = 4\n',
            'CONSTANT MAX_SPEED = 30\n\n',
            'FUNCTION NEXT_RANDOM()\n',
            '  state = (1,664,525 * state + 1,013,904,223) MODULO 2^32\n',
            '  RETURN state\n\n',
            'FUNCTION RANDOM_INTEGER(minimum, maximum)\n',
            '  state = NEXT_RANDOM()\n',
            '  RETURN minimum + FLOOR(state * (maximum - minimum + 1) / RANDOM_MODULUS)\n\n',
            'AREA_COUNT = TOKEN_ID\n',
            'STATE = TOKEN_ID MODULO RANDOM_MODULUS\n',
            'GENERATE AREA_COUNT - 1 positions with NEXT_RANDOM()\n',
            'CONVERT positions to the range 0 through 1 and sort them\n',
            'APPEND position 1 as the right edge\n',
            'FOR each position\n',
            '  lineCount = RANDOM_INTEGER(MIN_LINES, MAX_LINES)\n',
            '  magnitude = RANDOM_INTEGER(MIN_SPEED, MAX_SPEED)\n',
            '  speed = positive or negative magnitude based on NEXT_RANDOM()\n',
            '  line positions are index / lineCount (equal intervals)\n',
            'END FOR\n\n',
            'TOKEN-ID DERIVED VALUES\n'
        );

        for (uint256 index = 0; index < areas.length; index++) {
            output = string.concat(
                output,
                '  AREA ',
                toString(index + 1),
                ': position = ',
                toDecimal(areas[index].position, 6),
                ', lineCount = ',
                toString(areas[index].lineCount),
                ', speed = ',
                signedString(areas[index].speed),
                '\n'
            );
        }

        return output;
    }

    /// @notice Returns the JavaScript renderer stored by the contract.
    function rendererCode(uint256 tokenId) public pure returns (string memory) {
        return string.concat(
            'const TOKEN_ID=',
            toString(tokenId),
            ';',
            'const RANDOM_MODULUS=2**32,MIN_LINES=1,MAX_LINES=300,MIN_SPEED=4,MAX_SPEED=30;',
            'const AREAS=createAreas(TOKEN_ID),LINE_POSITIONS=AREAS.map(area=>createLinePositions(area.lineCount)),AREA_OFFSETS=AREAS.map(()=>0);let previousTime=0;',
            'function createRandomGenerator(tokenId){let state=tokenId>>>0;return()=>{state=(Math.imul(1664525,state)+1013904223)>>>0;return state}}',
            'function randomInteger(nextRandom,minimum,maximum){const state=nextRandom();return minimum+Math.floor(state*(maximum-minimum+1)/RANDOM_MODULUS)}',
            'function createAreas(tokenId){const nextRandom=createRandomGenerator(tokenId),areaCount=tokenId,positions=Array.from({length:Math.max(0,areaCount-1)},()=>nextRandom()).map(position=>position/RANDOM_MODULUS).sort((first,second)=>first-second);positions.push(1);return positions.map(position=>{const lineCount=randomInteger(nextRandom,MIN_LINES,MAX_LINES),magnitude=randomInteger(nextRandom,MIN_SPEED,MAX_SPEED),speed=nextRandom()<RANDOM_MODULUS/2?-magnitude:magnitude;return{position,lineCount,speed}})}',
            'function generatePseudocode(tokenId=TOKEN_ID){const areas=createAreas(tokenId),derivedValues=areas.map((area,index)=>`  AREA ${index+1}: position = ${area.position}, lineCount = ${area.lineCount}, speed = ${area.speed}`);return[`TOKEN_ID = ${tokenId} (INPUT TOKEN ID)`,"", "CONSTANT RANDOM_MODULUS = 2^32",`CONSTANT MIN_LINES = ${MIN_LINES}`,`CONSTANT MAX_LINES = ${MAX_LINES}`,`CONSTANT MIN_SPEED = ${MIN_SPEED}`,`CONSTANT MAX_SPEED = ${MAX_SPEED}`,"","FUNCTION NEXT_RANDOM()","  state = (1,664,525 * state + 1,013,904,223) MODULO 2^32","  RETURN state","","FUNCTION RANDOM_INTEGER(minimum, maximum)","  state = NEXT_RANDOM()","  RETURN minimum + FLOOR(state * (maximum - minimum + 1) / RANDOM_MODULUS)","","AREA_COUNT = TOKEN_ID","STATE = TOKEN_ID MODULO RANDOM_MODULUS","GENERATE AREA_COUNT - 1 positions with NEXT_RANDOM()","CONVERT positions to the range 0 through 1 and sort them","APPEND position 1 as the right edge","FOR each position","  lineCount = RANDOM_INTEGER(MIN_LINES, MAX_LINES)","  magnitude = RANDOM_INTEGER(MIN_SPEED, MAX_SPEED)","  speed = positive or negative magnitude based on NEXT_RANDOM()","  line positions are index / lineCount (equal intervals)","END FOR","","TOKEN-ID DERIVED VALUES",...derivedValues].join("\\n")}',
            'window.generatePseudocode=generatePseudocode;console.log(generatePseudocode());',
            'function createLinePositions(lineCount){return Array.from({length:lineCount},(_,index)=>index/lineCount)}',
            'const canvas=document.getElementById("canvas"),context=canvas.getContext("2d");',
            'function resizeCanvas(){const pixelRatio=window.devicePixelRatio||1,width=window.innerWidth,height=window.innerHeight;canvas.width=width*pixelRatio;canvas.height=height*pixelRatio;context.setTransform(pixelRatio,0,0,pixelRatio,0,0);drawLines(width,height)}',
            'function drawLines(width,height){context.fillStyle="#000";context.fillRect(0,0,width,height);context.strokeStyle="#fff";let left=0;for(const[index,area]of AREAS.entries()){const right=Math.max(left,Math.min(area.position,1)*width);drawArea(left,right,height,AREA_OFFSETS[index],LINE_POSITIONS[index]);left=right}}',
            'function drawArea(left,right,height,offset,positions){if(right<=left||positions.length===0)return;positions.forEach((position,index)=>{const nextPosition=positions[(index+1)%positions.length],interval=(index===positions.length-1?1-position+nextPosition:nextPosition-position)*height,y=((position*height+offset)%height+height)%height;context.lineWidth=interval/2;context.beginPath();context.moveTo(left,y);context.lineTo(right,y);context.stroke()})}',
            'function animate(time){const elapsed=previousTime===0?0:(time-previousTime)/1000;previousTime=time;AREA_OFFSETS.forEach((_,index)=>{AREA_OFFSETS[index]=(AREA_OFFSETS[index]+AREAS[index].speed*elapsed)%window.innerHeight});drawLines(window.innerWidth,window.innerHeight);window.requestAnimationFrame(animate)}',
            'window.addEventListener("resize",resizeCanvas);resizeCanvas();window.requestAnimationFrame(animate);'
        );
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
