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
    uint256 private constant SUB_CANVAS_WIDTH = 1_600;
    uint256 private constant SUB_CANVAS_HEIGHT = 900;
    uint256 private constant SUB_MAX_DEPTH = 7;
    uint256 private constant SUB_SPLIT_PROBABILITY = 8e17;
    uint256 private constant SUB_MIN_LEAF_RATIO = 6e15;
    uint256 private constant SUB_SVG_MIN_HEIGHT = 50;

    struct SubRandom {
        uint256 state;
    }

    struct SubAccent {
        uint256 lightness;
        uint256 chroma;
        uint256 hue;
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
        SubRandom memory rng = SubRandom(subMixSeed(tokenId));
        SubAccent[2] memory colors;
        uint256[5] memory order;
        uint256[5] memory heights;

        for (uint256 i = 0; i < 2; i++) {
            colors[i] = subVividAccent(rng);
        }
        for (uint256 i = 0; i < 5; i++) {
            order[i] = i;
        }

        for (uint256 i = 5; i > 1; i--) {
            uint256 j = subRandom(rng) * i / ONE;
            uint256 temp = order[i - 1];
            order[i - 1] = order[j];
            order[j] = temp;
        }

        uint256 remaining = 1_000;
        for (uint256 i = 0; i < 5; i++) {
            if (i == 4) {
                heights[i] = SUB_SVG_MIN_HEIGHT
                    + subRandom(rng) * (remaining - 2 * SUB_SVG_MIN_HEIGHT) / ONE;
            } else {
                uint256 maximum = remaining
                    - (4 - i) * SUB_SVG_MIN_HEIGHT
                    - SUB_SVG_MIN_HEIGHT;
                heights[i] = SUB_SVG_MIN_HEIGHT
                    + subRandom(rng)
                    * (maximum - SUB_SVG_MIN_HEIGHT + 1)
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
                subSVGFill(order[i], colors[0], colors[1]),
                '"/>'
            );
            y += heights[i];
        }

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
                bit ? '#fff' : '#000',
                '"/>'
            );
        }

        return string.concat(svg, '</svg>');
    }

    function subSVGFill(
        uint256 color,
        SubAccent memory accent0,
        SubAccent memory accent1
    ) internal pure returns (string memory) {
        if (color == 0) return subColorString(accent0);
        if (color == 1) return subColorString(accent1);
        if (color == 2) return '#222';
        if (color == 3) return '#fff';
        return '#ccc';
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

    function generateSource(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        return string.concat(
            'const TOKEN_ID=',
            toString(tokenId),
            ';',
            '(()=>{"use strict";const t=TOKEN_ID;function n(t){let n=function(t){let n=t>>>0;return n=Math.imul(n^n>>>16,2246822507)>>>0,n=Math.imul(n^n>>>13,3266483099)>>>0,(n^n>>>16)>>>0}(t);return()=>{n=n+1831565813>>>0;let t=Math.imul(n^n>>>15,1|n);return t^=t+Math.imul(t^t>>>7,61|t),((t^t>>>14)>>>0)/4294967296}}let e=t,o=n(e),a=null;const r=(t,n)=>t+o()*(n-t),i=t=>o()<t;function c(){const t=360*o(),n=t>30&&t<110?r(.82,.92):r(.6,.75),e=r(.28,.88);return`oklch(${n.toFixed(3)} ${e.toFixed(3)} ${t.toFixed(1)})`}function s(t,n,e,a,s){const l=.006*Math.min(t,n),u=2*l,h=[],f=s||[c(),c()],d=[!1,!1];function m(t){return d[t]?(n=["#222","#fff","#ccc",f[t]])[Math.floor(o()*n.length)]:(d[t]=!0,f[t]);var n}return function t(o,c,s,f,d,p=0){let M=d>0&&i(s/f>1.25?.5:f/s>1.25?.1:.4),v=M?s:f;if(v<u&&(M=!M,v=M?s:f),!(d<e&&v>=u)||d>1&&!i(a))return void function(t,e,o,a,c){const s=i(.35)&&a>2*l,u=m(c),f=i(.5)?-1:1,d=s?f*r(.03,.06)*n:0,p=r(30,90),M=r(0,2*Math.PI),v=r(.2,.8);h.push({x:t,y:e,w:o,h:a,region:c,color:u,mover:s,speed:d,offset:0,alpha:1,blinkIn:p,blinkT:-1,heightPhase:M,heightRate:v,velocity:0,target:0,moveIn:0,response:2,dashFrom:0,dashTo:0,dashT:0,dashDur:0,wobblePhase:M,wobbleRate:.5+v})}(o,c,s,f,p);const g=0===d?r(.1,.9):i(.5)?r(.02,.1):r(.9,.98),T=Math.min(Math.max(v*g,l),v-l),[w,b]=0===d?[0,1]:[p,p];M?(t(o,c,T,f,d+1,w),t(o+T,c,s-T,f,d+1,b)):(t(o,c,s,T,d+1,w),t(o,c+T,s,f-T,d+1,b))}(0,0,t,n,0),{leaves:h}}const l=2.4;function u(t,o){if(t.blinkT<0)return t.blinkIn-=o,void(t.blinkIn<=0&&(t.blinkT=0,function(){if(!m||"running"!==m.state)return;const t=m.currentTime,o=70*Math.pow(120/70,n(e)()),a=Math.round(96);for(let n=0;n<a;n++){const e=n/a,r=t+e*l+.01*Math.random(),i=.01*Math.sin(Math.PI*e),c=.03+.03*Math.random(),s=m.createOscillator();s.frequency.value=o*Math.pow(2,Math.floor(3*Math.random())),s.connect(y(r,c,i)).connect(p),s.start(r),s.stop(r+c)}}()));t.blinkT+=o;const a=t.blinkT/l;a>=1?(t.alpha=1,t.blinkT=-1,t.blinkIn=r(30,90)):t.alpha=1-Math.sin(Math.PI*a)}function h(t){const a=Math.sign(t.speed);t.dashFrom=t.offset,t.dashTo=t.offset+a*r(.02,.1)*k,t.dashDur=r(.06,.2),t.dashT=0,function(t){if(!m||"running"!==m.state)return;const a=m.currentTime;if(a-w<.08)return;w=a;const r=function(t){const e=110*Math.pow(4,n(t+1)());return d.map(t=>e*Math.pow(2,t/12))}(e),c=Math.min(r.length-1,Math.floor(t.x/I*r.length)),s=[0,2,4].map(t=>r[Math.min(r.length-1,c+t)]),l=i(.35)?M:p;for(const t of s){const n=m.createOscillator(),e=m.createGain();n.frequency.value=t,e.gain.setValueAtTime(1e-4,a),e.gain.exponentialRampToValueAtTime(.005+.02*o(),a+2e-4),e.gain.exponentialRampToValueAtTime(1e-5,a+.6),n.connect(e).connect(l),n.start(a),n.stop(a+.95)}}(t),function(){if(!m||"running"!==m.state)return;const t=m.currentTime;if(t-g<.03)return;g=t,T+=1,function(t){const n=r(8e3,12e3);for(let e=0;e<6;e++){const a=t+.005*e+.002*Math.random(),r=.006+.006*Math.random(),i=(.1+.2*o())*(1-e/6),c=m.createBufferSource();c.buffer=v;const s=m.createBiquadFilter();s.type="bandpass",s.frequency.value=n*(1+.2*Math.random()),s.Q.value=6,c.connect(s).connect(y(a,r,i)).connect(p),c.start(a,Math.random()*(v.duration-r),r)}}(t),T%16==0&&function(t){const n=r(4460,8820);for(let e=0;e<8;e++){const a=t+.016*e+.004*Math.random(),r=.002+.12*Math.random(),i=(.01+.05*o())*(1-e/8),c=m.createOscillator();c.frequency.value=n*(1+.25*Math.random()),c.connect(y(a,r,i)).connect(p),c.start(a),c.stop(a+r)}}(t)}()}function f(t,n){if(t.dashDur>0){t.dashT+=n;const o=Math.min(1,t.dashT/t.dashDur);return t.offset=t.dashFrom+(t.dashTo-t.dashFrom)*(e=o,1-Math.pow(1-e,3)),void(o>=1&&(t.dashDur=0,t.velocity=0,t.target=0,t.moveIn=r(1,4)))}var e;if(t.moveIn-=n,t.moveIn<=0&&i(.35))h(t);else{if(t.moveIn<=0){t.moveIn=r(.4,2.5);const n=i(.3);t.response=n?r(3,6):r(.8,2.5),i(.25)?t.target=0:t.target=t.speed*(n?r(2,5):r(.5,1.4))}t.velocity+=(t.target-t.velocity)*(1-Math.exp(-n*t.response)),t.wobblePhase+=t.wobbleRate*n,t.offset+=t.velocity*(1+.2*Math.sin(t.wobblePhase))*n}}const d=[0,3,5,7,10,12,15,17,19,22,24];let m=null,p=null,M=null,v=null,g=-1,T=0,w=-1;function b(){if(m)return void("suspended"===m.state&&m.resume());m=new AudioContext,p=m.createGain(),p.gain.value=.5,p.connect(m.destination),M=m.createConvolver(),M.buffer=function(t){const n=Math.round(m.sampleRate*t),e=m.createBuffer(2,n,m.sampleRate);for(let t=0;t<2;t++){const o=e.getChannelData(t);for(let t=0;t<n;t++)o[t]=(2*Math.random()-1)*Math.pow(1-t/n,2)}return e}(7);const t=m.createGain();t.gain.value=1.4,M.connect(t).connect(p),v=m.createBuffer(1,Math.round(.05*m.sampleRate),m.sampleRate);const n=v.getChannelData(0);for(let t=0;t<n.length;t++)n[t]=2*Math.random()-1}function y(t,n,e){const o=m.createGain();return o.gain.setValueAtTime(0,t),o.gain.linearRampToValueAtTime(e,t+.5*n),o.gain.linearRampToValueAtTime(0,t+n),o}const R=document.querySelector("#canvas"),x=R.getContext("2d",{colorSpace:"display-p3"});let I=0,k=0,A=null,F=[];function D(){o=n(e),a?(c(),c()):a=[c(),c()],A=s(I,k,7,.8,a),F=A.leaves,q()}function q(){x.clearRect(0,0,I,k);for(const t of F){const n=((t.y+t.offset)%k+k)%k;x.globalAlpha=t.alpha,x.fillStyle=t.color,x.fillRect(t.x,n,t.w,t.h),x.fillRect(t.x,n-k,t.w,t.h),x.globalAlpha=1}}const P=function(t,n){let e=!1,o=0;function a(e){const r=o?(e-o)/1e3:0;o=e,function(t,n){for(const e of t)e.mover?f(e,n):u(e,n)}(t(),r),n(),requestAnimationFrame(a)}return{start(){e||(e=!0,requestAnimationFrame(a))}}}(()=>F,q);function V(){const t=Math.min(2,window.devicePixelRatio||1);I=window.innerWidth,k=window.innerHeight,R.width=Math.round(I*t),R.height=Math.round(k*t),x.setTransform(t,0,0,t,0,0),D()}R.addEventListener("pointerup",()=>{b(),P.start()}),window.addEventListener("resize",V,{passive:!0}),window.addEventListener("keydown",t=>{"Space"===t.code&&(t.preventDefault(),e+=1,D())}),V()})();'
        );
    }

    function generatePseudocode(uint256 tokenId)
        public
        pure
        returns (string memory)
    {
        SubRandom memory rng = SubRandom(subMixSeed(tokenId));
        SubAccent memory accent0 = subVividAccent(rng);
        SubAccent memory accent1 = subVividAccent(rng);
        uint256 shortSide = SUB_CANVAS_WIDTH < SUB_CANVAS_HEIGHT
            ? SUB_CANVAS_WIDTH
            : SUB_CANVAS_HEIGHT;
        uint256 minLeaf = shortSide * SUB_MIN_LEAF_RATIO;
        return string.concat(
            subPseudocodeHeader(tokenId, accent0, accent1),
            subPseudocodeSteps(minLeaf)
        );
    }

    function subPseudocodeHeader(
        uint256 tokenId,
        SubAccent memory accent0,
        SubAccent memory accent1
    )
        internal
        pure
        returns (string memory)
    {
        return string.concat(
            'SUB-DIV STRUCTURE #',
            toString(tokenId),
            '\n\n',
            'Use landscape-oriented canvas. The wider the better.\n\n',
            'Colors\n',
            '- Accent 0, for the top half: ',
            subDescribeAccent(accent0),
            '.\n',
            '- Accent 1, for the bottom half: ',
            subDescribeAccent(accent1),
            '.\n',
            '- Other pieces use #050505 (near-black), #fff (white), #4a4a4a (gray), or the accent of their half.\n\n'
        );
    }

    function subPseudocodeSteps(uint256 minLeaf)
        internal
        pure
        returns (string memory)
    {
        return string.concat(
            'Steps\n',
            '1. Fill the canvas with #111 (near-black).\n',
            '2. Cut the full canvas once with a horizontal line, between 10% and 90% of its height. The top piece gets accent 0 and the bottom piece gets accent 1.\n',
            '3. Keep cutting. Each rectangle is cut across its shape: wider than 1.25 times its height, a vertical line 50% of the time; taller than 1.25 times its width, 10%; otherwise 40%. If that direction would leave a side too short, cut the other way.\n',
            '4. Cuts below the first one land near an edge, not in the middle: 2% to 10% or 90% to 98% along the cut. This leaves one large piece beside thin stripes.\n',
            '5. The two halves of the first cut are always cut once more. After that, each rectangle has a ',
            toString(SUB_SPLIT_PROBABILITY * 100 / ONE),
            '% chance of being cut again; otherwise it is a final piece. Stop at depth ',
            toString(SUB_MAX_DEPTH),
            '.\n',
            '6. No piece is thinner than ',
            toString((minLeaf + ONE / 2) / ONE),
            ' px (',
            subFixed(SUB_MIN_LEAF_RATIO * 100 * 10 / ONE, 1),
            '% of the shorter side). Rectangles too small to cut in either direction stay whole.\n',
            '7. Color each final piece. The first final piece in each half is that half\'s accent. Every other piece is equally likely to be near-black, white, gray, or its half\'s accent.\n',
            '8. Draw the final pieces over the background.\n\n'
            'Optional improvements\n',
            '- Add vertical movements to some of the individual pieces.\n',
            '- Let the others vibrate, oscillate, blink deliberately\n',
            '- Add sounds to the movements that indicate the energy level of the system\n',
            '- Introduce other dynamic changes to the composition'
        );
    }

    function subDescribeAccent(SubAccent memory accent)
        internal
        pure
        returns (string memory)
    {
        string memory intensity = accent.chroma >= 700
            ? 'vivid'
            : accent.chroma >= 450 ? 'rich' : 'soft';
        string memory lightness = accent.lightness >= 800
            ? 'light'
            : accent.lightness >= 680 ? 'medium' : 'deep';
        string memory warmth = accent.hue > 300 && accent.hue < 1100 ? 'warm' : 'cool';
        return string.concat(
            subColorString(accent),
            ', a ',
            intensity,
            ' ',
            lightness,
            ' ',
            warmth,
            ' ',
            subHueName(accent.hue)
        );
    }

    function subColorString(SubAccent memory accent)
        internal
        pure
        returns (string memory)
    {
        return string.concat(
            'oklch(',
            subFixed(accent.lightness, 3),
            ' ',
            subFixed(accent.chroma, 3),
            ' ',
            subFixed(accent.hue, 1),
            ')'
        );
    }

    function subHueName(uint256 hue) internal pure returns (string memory) {
        if (hue < 300 || hue >= 3300) return 'red';
        if (hue < 600) return 'orange';
        if (hue < 1100) return 'yellow';
        if (hue < 1700) return 'green';
        if (hue < 2000) return 'cyan';
        if (hue < 2600) return 'blue';
        return 'purple';
    }

    function subVividAccent(SubRandom memory rng)
        internal
        pure
        returns (SubAccent memory accent)
    {
        uint256 hue = subRandom(rng) * 360;
        bool warm = hue > 30 * ONE && hue < 110 * ONE;
        uint256 lightness = warm
            ? subBetween(rng, 82e16, 92e16)
            : subBetween(rng, 6e17, 75e16);
        uint256 chroma = subBetween(rng, 28e16, 88e16);
        accent.lightness = (lightness * 1000 + ONE / 2) / ONE;
        accent.chroma = (chroma * 1000 + ONE / 2) / ONE;
        accent.hue = (hue * 10 + ONE / 2) / ONE;
    }

    function subRandom(SubRandom memory rng) internal pure returns (uint256) {
        rng.state = (rng.state + 0x6d2b79f5) & UINT32_MASK;
        uint256 s = rng.state;
        uint256 t = ((s ^ (s >> 15)) * (s | 1)) & UINT32_MASK;
        t ^= (t + (((t ^ (t >> 7)) * (t | 61)) & UINT32_MASK)) & UINT32_MASK;
        return ((t ^ (t >> 14)) & UINT32_MASK) * ONE / RANDOM_MODULUS;
    }

    function subMixSeed(uint256 seed) internal pure returns (uint256) {
        uint256 state = seed & UINT32_MASK;
        state = ((state ^ (state >> 16)) * 2_246_822_507) & UINT32_MASK;
        state = ((state ^ (state >> 13)) * 3_266_483_099) & UINT32_MASK;
        return (state ^ (state >> 16)) & UINT32_MASK;
    }

    function subBetween(SubRandom memory rng, uint256 minimum, uint256 maximum)
        internal
        pure
        returns (uint256)
    {
        return minimum + subRandom(rng) * (maximum - minimum) / ONE;
    }

    function subFixed(uint256 value, uint256 decimals)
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
