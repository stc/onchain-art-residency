// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// @title Grid Lines Onchain
/// @notice Generates a binary representation of a token ID as stacked areas.
contract GridOnchain is ERC721, Ownable {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant POSITION_SCALE = 1_000_000;
    uint256 private constant CANVAS_SIZE = 1_000;
    uint256 private constant MIN_LINES = 10;
    uint256 private constant MAX_LINES = 600;
    uint256 private constant MIN_SPEED = 4;
    uint256 private constant MAX_SPEED = 30;
    uint256 private constant MIN_CYCLE_INTERVAL = 3;
    uint256 private constant MAX_CYCLE_INTERVAL = 12;

    struct Area {
        uint256 position;
        uint256 lineCount;
        int256 speed;
        uint256 cycleInterval;
        uint256 cycleOffset;
        uint256 pauseDuration;
        uint256 restartRandomState;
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
        uint256 areaCount = (tokenId % 16) + 1;
        areas = new Area[](areaCount);

        uint256 state = tokenId % RANDOM_MODULUS;
        uint256[] memory positions = new uint256[](areaCount);

        for (uint256 index = 0; index + 1 < areaCount; index++) {
            state = nextRandom(state);
            positions[index] = state;
        }
        positions[areaCount - 1] = RANDOM_MODULUS;
        sort(positions);

        state = nextRandom(state);
        uint256 denseAreaCount = areaCount > 1
            ? (state >= RANDOM_MODULUS / 2 ? 2 : 1)
            : 1;
        state = nextRandom(state);
        uint256 denseAreaIndex = state % areaCount;
        state = nextRandom(state);
        uint256 secondDenseAreaIndex = areaCount > 1
            ? (denseAreaIndex + 1 + (state % (areaCount - 1))) % areaCount
            : 0;
        for (uint256 index = 0; index < areaCount; index++) {
            state = nextRandom(state);
            bool isDense = index == denseAreaIndex ||
                (denseAreaCount == 2 && index == secondDenseAreaIndex);
            uint256 lineCount = isDense
                ? randomInteger(state, 1, 4)
                : randomInteger(state, MIN_LINES, MAX_LINES);

            state = nextRandom(state);
            uint256 magnitude = randomInteger(state, MIN_SPEED, MAX_SPEED);

            state = nextRandom(state);
            int256 speed = state < RANDOM_MODULUS / 2
                ? -int256(magnitude)
                : int256(magnitude);

            state = nextRandom(state);
            uint256 cycleInterval = randomInteger(
                state,
                MIN_CYCLE_INTERVAL,
                MAX_CYCLE_INTERVAL
            );

            state = nextRandom(state);
            uint256 cycleOffset = randomInteger(state, 0, cycleInterval);

            state = nextRandom(state);
            uint256 pauseDuration = randomInteger(state, 1, 16);

            state = nextRandom(state);
            uint256 restartRandomState = state;

            areas[index] = Area({
                position: positions[index] == RANDOM_MODULUS
                    ? POSITION_SCALE
                    : (positions[index] * POSITION_SCALE) / RANDOM_MODULUS,
                lineCount: lineCount,
                speed: speed,
                cycleInterval: cycleInterval,
                cycleOffset: cycleOffset,
                pauseDuration: pauseDuration,
                restartRandomState: restartRandomState
            });
        }
    }

    /// @notice Returns the generated SVG for a token ID.
    function generateSVG(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        uint256 digitCount = 1;
        uint256 value = tokenId;
        while (value > 1) {
            value >>= 1;
            digitCount++;
        }

        uint256 scaledCanvas = CANVAS_SIZE * POSITION_SCALE;
        string memory svg = string.concat(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000">',
            '<rect width="1000" height="1000" fill="black"/>'
        );

        // Bit zero is the bottom area; zero bits remain black.
        for (uint256 index = 0; index < digitCount; index++) {
            if (((tokenId >> index) & 1) == 1) {
                uint256 top = ((digitCount - index - 1) * scaledCanvas) /
                    digitCount;
                uint256 bottom = ((digitCount - index) * scaledCanvas) /
                    digitCount;
                svg = string.concat(
                    svg,
                    '<rect x="0" y="',
                    toDecimal(top, 6),
                    '" width="1000" height="',
                    toDecimal(bottom - top, 6),
                    '" fill="white"/>'
                );
            }
        }

        // Matching neighbouring areas get an 8px separator; contrasting areas
        // have no separator.
        for (uint256 index = 1; index < digitCount; index++) {
            uint256 lowerBit = (tokenId >> (index - 1)) & 1;
            uint256 upperBit = (tokenId >> index) & 1;
            if (lowerBit != upperBit) continue;

            uint256 y = ((digitCount - index) * scaledCanvas) / digitCount;
            svg = string.concat(
                svg,
                '<line x1="0" y1="',
                toDecimal(y, 6),
                '" x2="1000" y2="',
                toDecimal(y, 6),
                '" stroke="',
                lowerBit == 1 ? 'black' : 'white',
                '" stroke-width="8"/>'
            );
        }

        return string.concat(svg, '</svg>');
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
            '","description":"Binary representation of the token ID in vertically stacked areas.","image":"data:image/svg+xml;base64,',
            base64(bytes(generateSVG(tokenId))),
            '"}'
        );

        return string.concat('data:application/json;base64,', base64(bytes(json)));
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
            '\nCANVAS_BACKGROUND = BLACK\nLINE_COLOR = WHITE\nAREA_COUNT = (TOKEN_ID MODULO 16) + 1\nAREA_COUNT repeats every 16 token IDs and ranges from 1 through 16\n\nPSEUDORANDOM GENERATOR\n  state = TOKEN_ID MODULO 2^32\n  NEXT_RANDOM:\n    state = (1,664,525 * state + 1,013,904,223) MODULO 2^32\n    RETURN state\n  RANDOM_INTEGER(minimum, maximum):\n    value = NEXT_RANDOM()\n    RETURN minimum + FLOOR(value * (maximum - minimum + 1) / 2^32)\n\nCREATE AREAS\n  Divide the canvas into AREA_COUNT vertical areas using NEXT_RANDOM()\n  Sort the positions from left to right\n  DENSE_AREA_COUNT = 2 if NEXT_RANDOM() is at least 2^31, otherwise 1\n  Select one or two distinct areas using NEXT_RANDOM() as dense areas\n  FOR each area\n    IF this is a dense area\n      lineCount = RANDOM_INTEGER(1, 4)\n    ELSE\n      lineCount = RANDOM_INTEGER(10, 600)\n    END IF\n    speedMagnitude = RANDOM_INTEGER(4, 30)\n    Choose direction using NEXT_RANDOM()\n    cycleInterval = RANDOM_INTEGER(3, 12) seconds\n    cycleOffset = RANDOM_INTEGER(0, cycleInterval) seconds\n    pauseDuration = RANDOM_INTEGER(1, 16) seconds\n    Seed the restart speed generator using NEXT_RANDOM()\n  END FOR\n\nANIMATION LOOP\n  STOP_DURATION = 2.4 seconds\n  Each area holds at zero for its pauseDuration (1 to 16 seconds)\n  RESTART_DURATION = 0.12 seconds\n  Clear the canvas with CANVAS_BACKGROUND\n  FOR each area\n    Draw its horizontal lines using LINE_COLOR\n    Set each line width to half the distance to the next line\n    Move each horizontal line vertically according to the area's current speed\n    After cycleInterval seconds, tween speed to zero over STOP_DURATION\n    Hold at zero for pauseDuration, then tween back to full speed over RESTART_DURATION\n  END FOR\n  Play a short tone when a line enters the scene\n  Repeat\n\nAUDIO\n  pitch = 4800 + (AREA_INDEX MODULO 8) * 1300 Hz\n  gain = 0.012 + (AREA_INDEX MODULO 8) * 0.004\n\nTOKEN-ID DERIVED VALUES\n'
        );

        for (uint256 index = 0; index < areas.length; index++) {
            output = string.concat(
                output,
                '  AREA ',
                toString(index + 1),
                ': position = ',
                toDecimal((areas[index].position + 5_000) / 10_000, 2),
                ', lineCount = ',
                toString(areas[index].lineCount),
                ', speed = ',
                signedString(areas[index].speed),
                ', cycleInterval = ',
                toString(areas[index].cycleInterval),
                ', cycleOffset = ',
                toString(areas[index].cycleOffset),
                ', pauseDuration = ',
                toString(areas[index].pauseDuration),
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
            ';const RANDOM_MODULUS=2**32,MIN_LINES=10,MAX_LINES=600,MIN_SPEED=4,MAX_SPEED=30,MIN_CYCLE_INTERVAL=3,MAX_CYCLE_INTERVAL=12,STOP_DURATION=2.4,MIN_PAUSE_DURATION=1,MAX_PAUSE_DURATION=16,RESTART_DURATION=.12;const AREAS=createAreas(TOKEN_ID),LINE_POSITIONS=AREAS.map(area=>createLinePositions(area.lineCount)),AREA_OFFSETS=AREAS.map(()=>0),AREA_TRAVEL=AREAS.map(()=>0),AREA_CYCLE_INDICES=AREAS.map(()=>-1);let previousTime=0,animationTime=0,audioContext;function createRandomGenerator(tokenId){let state=tokenId>>>0;return()=>{state=(Math.imul(1664525,state)+1013904223)>>>0;return state}}function randomInteger(nextRandom,minimum,maximum){const state=nextRandom();return minimum+Math.floor(state*(maximum-minimum+1)/RANDOM_MODULUS)}function createAreas(tokenId){const nextRandom=createRandomGenerator(tokenId),areaCount=tokenId%16+1,positions=Array.from({length:areaCount-1},()=>nextRandom()/RANDOM_MODULUS).sort((first,second)=>first-second);positions.push(1);const denseAreaCount=areaCount>1?(nextRandom()<RANDOM_MODULUS/2?1:2):1,denseAreaIndex=nextRandom()%areaCount,secondDenseAreaIndex=areaCount>1?(denseAreaIndex+1+nextRandom()%(areaCount-1))%areaCount:0;return positions.map((position,index)=>{const isDense=index===denseAreaIndex||(denseAreaCount===2&&index===secondDenseAreaIndex),lineCount=randomInteger(nextRandom,isDense?1:MIN_LINES,isDense?4:MAX_LINES),magnitude=randomInteger(nextRandom,MIN_SPEED,MAX_SPEED),speed=nextRandom()<RANDOM_MODULUS/2?-magnitude:magnitude,cycleInterval=randomInteger(nextRandom,MIN_CYCLE_INTERVAL,MAX_CYCLE_INTERVAL),cycleOffset=randomInteger(nextRandom,0,cycleInterval),pauseDuration=randomInteger(nextRandom,MIN_PAUSE_DURATION,MAX_PAUSE_DURATION),restartRandomState=nextRandom();return{position,lineCount,speed,cycleInterval,cycleOffset,pauseDuration,restartRandomState}})}function createLinePositions(lineCount){return Array.from({length:lineCount},(_,index)=>index/lineCount)}function getMovementSpeed(area,time){const cycleLength=area.cycleInterval+STOP_DURATION+area.pauseDuration+RESTART_DURATION,cycleTime=(time+area.cycleOffset)%cycleLength;if(cycleTime<area.cycleInterval)return area.speed;const stopTime=cycleTime-area.cycleInterval;if(stopTime<STOP_DURATION)return area.speed*(1-stopTime/STOP_DURATION);const restartTime=stopTime-STOP_DURATION-area.pauseDuration;if(restartTime<0)return 0;return area.currentRestartSpeed*Math.min(1,restartTime/RESTART_DURATION)}function getCycleIndex(area,time){const cycleLength=area.cycleInterval+STOP_DURATION+area.pauseDuration+RESTART_DURATION;return Math.floor((time+area.cycleOffset)/cycleLength)}function chooseRestartSpeed(area){area.restartRandomState=(Math.imul(1664525,area.restartRandomState)+1013904223)>>>0;const magnitude=MIN_SPEED+Math.floor(area.restartRandomState*(MAX_SPEED-MIN_SPEED+1)/RANDOM_MODULUS);area.restartRandomState=(Math.imul(1664525,area.restartRandomState)+1013904223)>>>0;area.currentRestartSpeed=area.restartRandomState<RANDOM_MODULUS/2?-magnitude:magnitude}function enableAudio(){audioContext||=new AudioContext();audioContext.resume()}function playTone(areaIndex){if(!audioContext||audioContext.state!=="running")return;const now=audioContext.currentTime,oscillator=audioContext.createOscillator(),gain=audioContext.createGain();oscillator.type="sine";oscillator.frequency.value=4800+(areaIndex%8)*1300;gain.gain.setValueAtTime(.012+(areaIndex%8)*.004,now);gain.gain.exponentialRampToValueAtTime(.001,now+.025);oscillator.connect(gain);gain.connect(audioContext.destination);oscillator.start(now);oscillator.stop(now+.025)}window.enableAudio=enableAudio;window.addEventListener("pointerdown",enableAudio,{once:true});const canvas=document.getElementById("canvas"),context=canvas.getContext("2d");function resizeCanvas(){const pixelRatio=window.devicePixelRatio||1,width=window.innerWidth,height=window.innerHeight;canvas.width=width*pixelRatio;canvas.height=height*pixelRatio;context.setTransform(pixelRatio,0,0,pixelRatio,0,0);drawLines(width,height)}function drawLines(width,height){context.fillStyle="#000";context.fillRect(0,0,width,height);context.strokeStyle="#fff";let left=0;for(const[index,area]of AREAS.entries()){const right=Math.max(left,Math.min(area.position,1)*width);drawArea(left,right,height,AREA_OFFSETS[index],LINE_POSITIONS[index]);left=right}}function drawArea(left,right,height,offset,positions){if(right<=left||positions.length===0)return;positions.forEach((position,index)=>{const nextPosition=positions[(index+1)%positions.length],interval=(index===positions.length-1?1-position+nextPosition:nextPosition-position)*height,y=((position*height+offset)%height+height)%height;context.lineWidth=interval/2;context.beginPath();context.moveTo(left,y);context.lineTo(right,y);context.stroke()})}function animate(time){const elapsed=previousTime===0?0:(time-previousTime)/1000;previousTime=time;animationTime+=elapsed;AREA_OFFSETS.forEach((_,index)=>{const area=AREAS[index],cycleIndex=getCycleIndex(area,animationTime);if(cycleIndex!==AREA_CYCLE_INDICES[index]){AREA_CYCLE_INDICES[index]=cycleIndex;chooseRestartSpeed(area)}const spacing=window.innerHeight/area.lineCount,previousLine=Math.floor(Math.abs(AREA_TRAVEL[index])/spacing);AREA_TRAVEL[index]+=getMovementSpeed(area,animationTime)*elapsed;const currentLine=Math.floor(Math.abs(AREA_TRAVEL[index])/spacing);for(let line=previousLine;line<currentLine;line++)playTone(index);AREA_OFFSETS[index]=AREA_TRAVEL[index]%window.innerHeight});drawLines(window.innerWidth,window.innerHeight);window.requestAnimationFrame(animate)}window.addEventListener("resize",animate);resizeCanvas();window.requestAnimationFrame(animate);'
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
