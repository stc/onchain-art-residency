// SPDX-License-Identifier: GPL-3.0-or-later
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/common/ERC2981.sol";

/// @title Grid Lines Onchain
/// @notice Generates a binary representation of a token ID as stacked areas.
contract GridOnchain is ERC721, ERC2981, Ownable {
    uint256 private constant RANDOM_MODULUS = 4_294_967_296;
    uint256 private constant POSITION_SCALE = 1_000_000;
    uint256 private constant CANVAS_SIZE = 1_000;
    uint256 private constant MIN_LINES = 10;
    uint256 private constant MAX_LINES = 600;
    uint256 private constant MIN_SPEED = 4;
    uint256 private constant MAX_SPEED = 30;
    uint256 private constant MIN_CYCLE_INTERVAL = 3;
    uint256 private constant MAX_CYCLE_INTERVAL = 12;
    uint256 private constant MAX_PUBLIC_TOKEN_ID = 127;
    uint256 private constant MAX_WALLET_TOKENS = 10;

    struct Area {
        uint256 position;
        uint256 lineCount;
        int256 speed;
        uint256 cycleInterval;
        uint256 cycleOffset;
        uint256 pauseDuration;
        uint256 restartRandomState;
    }

    constructor() ERC721("Grid Lines", "GRID") Ownable(msg.sender) {
        _setDefaultRoyalty(msg.sender, 1_000);
    }

    function mint(address recipient, uint256 tokenId) external onlyOwner {
        _safeMint(recipient, tokenId);
    }

    /// @notice Mints an available token ID from the public 0–127 range.
    function publicMint(uint256 tokenId) external {
        require(tokenId <= MAX_PUBLIC_TOKEN_ID, "Token ID out of range");
        require(_ownerOf(tokenId) == address(0), "Token already minted");
        _safeMint(msg.sender, tokenId);
    }

    /// @notice Updates the royalty recipient while keeping the royalty at 10%.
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
            Area memory area;
            (area, state) = createArea(state, positions[index], isDense);
            areas[index] = area;
        }
    }

    function createArea(
        uint256 state,
        uint256 position,
        bool isDense
    ) internal pure returns (Area memory area, uint256 nextState) {
        state = nextRandom(state);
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

        area = Area({
            position: position == RANDOM_MODULUS
                ? POSITION_SCALE
                : (position * POSITION_SCALE) / RANDOM_MODULUS,
            lineCount: lineCount,
            speed: speed,
            cycleInterval: cycleInterval,
            cycleOffset: cycleOffset,
            pauseDuration: pauseDuration,
            restartRandomState: restartRandomState
        });
        nextState = state;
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
            '\nCANVAS_BACKGROUND = BLACK\nLINE_COLOR = WHITE\nAREA_COUNT = (TOKEN_ID MODULO 16) + 1\nAREA_COUNT repeats every 16 token IDs and ranges from 1 through 16\n\nPSEUDORANDOM GENERATOR\n  state = TOKEN_ID MODULO 2^32\n  NEXT_RANDOM:\n    state = (1,664,525 * state + 1,013,904,223) MODULO 2^32\n    RETURN state\n  RANDOM_INTEGER(minimum, maximum):\n    value = NEXT_RANDOM()\n    RETURN minimum + FLOOR(value * (maximum - minimum + 1) / 2^32)\n\nCREATE AREAS\n  Divide the canvas into AREA_COUNT vertical areas using NEXT_RANDOM()\n  Sort the positions from left to right\n  DENSE_AREA_COUNT = 2 if NEXT_RANDOM() is at least 2^31, otherwise 1\n  Select one or two distinct areas using NEXT_RANDOM() as dense areas\n  FOR each area\n    IF this is a dense area\n      lineCount = RANDOM_INTEGER(1, 4)\n    ELSE\n      lineCount = RANDOM_INTEGER(10, 600)\n    END IF\n    speedMagnitude = RANDOM_INTEGER(4, 30)\n    Choose direction using NEXT_RANDOM()\n    cycleInterval = RANDOM_INTEGER(3, 12) seconds\n    cycleOffset = RANDOM_INTEGER(0, cycleInterval) seconds\n    pauseDuration = RANDOM_INTEGER(1, 16) seconds\n    Seed the restart speed generator using NEXT_RANDOM()\n  END FOR\n\nANIMATION LOOP\n  STOP_DURATION = 2.4 seconds\n  Each area holds at zero for its pauseDuration (1 to 16 seconds)\n  RESTART_DURATION = 0.12 seconds\n  Clear the canvas with CANVAS_BACKGROUND\n  FOR each area\n    Draw its horizontal lines using LINE_COLOR\n    Set each line width to half the distance to the next line\n    Move each horizontal line vertically according to the current speed of the area\n    After cycleInterval seconds, tween speed to zero over STOP_DURATION\n    Hold at zero for pauseDuration, then tween back to full speed over RESTART_DURATION\n  END FOR\n  Play a short tone when a line enters the scene\n  Repeat\n\nAUDIO\n  pitch = 4800 + (AREA_INDEX MODULO 8) * 1300 Hz\n  gain = 0.012 + (AREA_INDEX MODULO 8) * 0.004\n\nTOKEN-ID DERIVED VALUES\n'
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
            ';const R=2**32,L=10,X=600,S=4,M=30,I=3,J=12,D=2.4,P=1,Q=16,A=.12;const E=areas(TOKEN_ID),O=E.map(()=>0),T=E.map(()=>0),C=E.map(()=>-1);let p=0,t=0,x;function rng(v){let s=v>>>0;return()=>s=(Math.imul(1664525,s)+1013904223)>>>0}function ri(n,a,b){return a+Math.floor(n()*(b-a+1)/R)}function areas(id){let n=rng(id),c=id%16+1,q=Array.from({length:c-1},()=>n()/R).sort((a,b)=>a-b);q.push(1);let d=c>1?(n()<R/2?1:2):1,i=n()%c,j=c>1?(i+1+n()%(c-1))%c:0;return q.map((z,k)=>{let h=k==i||d==2&&k==j,l=ri(n,h?1:L,h?4:X),m=ri(n,S,M),s=n()<R/2?-m:m,u=ri(n,I,J),o=ri(n,0,u),w=ri(n,1,Q);return{x:z,n:l,s,u,o,w,r:n()}})}function sp(a,y){let l=a.u+D+a.w+A,e=(y+a.o)%l;if(e<a.u)return a.s;let d=e-a.u;if(d<D)return a.s*(1-d/D);d-=D+a.w;if(d<0)return 0;return a.v*Math.min(1,d/A)}function ci(a,y){return Math.floor((y+a.o)/(a.u+D+a.w+A))}function rs(a){a.r=(Math.imul(1664525,a.r)+1013904223)>>>0;let m=S+Math.floor(a.r*(M-S+1)/R);a.r=(Math.imul(1664525,a.r)+1013904223)>>>0;a.v=a.r<R/2?-m:m}function tn(i){if(!x||x.state!=="running")return;let n=x.currentTime,o=x.createOscillator(),g=x.createGain();o.type="sine";o.frequency.value=4800+(i%8)*1300;g.gain.setValueAtTime(.012+(i%8)*.004,n);g.gain.exponentialRampToValueAtTime(.001,n+.025);o.connect(g);g.connect(x.destination);o.start(n);o.stop(n+.025)}addEventListener("pointerdown",()=>{x||=new AudioContext();x.resume()},{once:true});const c=document.getElementById("canvas"),g=c.getContext("2d");function re(){let d=devicePixelRatio||1,w=innerWidth,h=innerHeight;c.width=w*d;c.height=h*d;g.setTransform(d,0,0,d,0,0);dr(w,h)}function dr(w,h){g.fillStyle="#000";g.fillRect(0,0,w,h);g.strokeStyle="#fff";let l=0;E.forEach((a,i)=>{let r=Math.max(l,Math.min(a.x,1)*w);da(l,r,h,O[i],a);l=r})}function da(l,r,h,o,a){if(r<=l||!a.n)return;let q=h/a.n;for(let i=0;i<a.n;i++){let y=((i/a.n*h+o)%h+h)%h;g.lineWidth=q/2;g.beginPath();g.moveTo(l,y);g.lineTo(r,y);g.stroke()}}function an(y){let e=p?(y-p)/1e3:0;p=y;t+=e;E.forEach((a,i)=>{let k=ci(a,t);if(k!=C[i])C[i]=k,rs(a);let q=innerHeight/a.n,b=Math.floor(Math.abs(T[i])/q);T[i]+=sp(a,t)*e;let d=Math.floor(Math.abs(T[i])/q);for(;b<d;b++)tn(i);O[i]=T[i]%innerHeight});dr(innerWidth,innerHeight);requestAnimationFrame(an)}addEventListener("resize",re);re();requestAnimationFrame(an);'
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
