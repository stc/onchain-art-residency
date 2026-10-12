// SPDX-License-Identifier: GPL-3.0-or-later

const TOKEN_ID = 5;
const RANDOM_MODULUS = 2 ** 32;
const POSITION_SCALE = 1_000_000;
const CANVAS_SIZE = 1_000;
const MIN_LINE_COUNT = 100;
const MAX_LINE_COUNT = 500;
const MIN_SPEED = 4;
const MAX_SPEED = 30;
const MAX_MODULO = 50;

function seededRandom(tokenId) {
  let state = tokenId >>> 0;
  return () => {
    state = (Math.imul(1_664_525, state) + 1_013_904_223) >>> 0;
    return state;
  };
}

function randomInteger(nextRandom, minimum, maximum) {
  const state = nextRandom();
  return minimum + Math.floor((state * (maximum - minimum + 1)) / RANDOM_MODULUS);
}

function createAreas(tokenId) {
  const nextRandom = seededRandom(tokenId);
  const positions = Array.from({ length: Math.max(0, tokenId - 1) }, nextRandom);
  positions.sort((first, second) => first - second);
  if (tokenId > 0) positions.push(RANDOM_MODULUS);

  return positions.map((rawPosition) => {
    const lineCount = randomInteger(nextRandom, MIN_LINE_COUNT, MAX_LINE_COUNT);
    const magnitude = randomInteger(nextRandom, MIN_SPEED, MAX_SPEED);
    const speed = nextRandom() < RANDOM_MODULUS / 2 ? -magnitude : magnitude;
    const moduloA = randomInteger(nextRandom, 1, MAX_MODULO);
    const moduloB = randomInteger(nextRandom, 1, MAX_MODULO);

    return {
      position:
        rawPosition === RANDOM_MODULUS
          ? POSITION_SCALE
          : Math.floor((rawPosition * POSITION_SCALE) / RANDOM_MODULUS),
      lineCount,
      speed,
      moduloA,
      moduloB,
    };
  });
}

function generateSVG(tokenId) {
  const areas = createAreas(tokenId);
  const output = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 1000">',
    '<rect width="1000" height="1000" fill="black"/>',
    '<g stroke="white" stroke-width="1">',
  ];

  let left = 0;
  for (const area of areas) {
    const right = Math.floor((area.position * CANVAS_SIZE) / POSITION_SCALE);
    for (let lineIndex = 0; lineIndex < area.lineCount; lineIndex += 1) {
      if (lineIndex % area.moduloA !== 0 && lineIndex % area.moduloB !== 0) continue;
      const y = Math.floor((lineIndex * CANVAS_SIZE) / area.lineCount);
      output.push(`<line x1="${left}" y1="${y}" x2="${right}" y2="${y}"/>`);
    }
    left = right;
  }

  output.push('</g></svg>');
  return output.join('');
}

if (typeof module !== 'undefined') {
  module.exports = { createAreas, generateSVG };
}

if (typeof process !== 'undefined' && process.argv[1]?.endsWith('render.js')) {
  process.stdout.write(generateSVG(TOKEN_ID));
}
