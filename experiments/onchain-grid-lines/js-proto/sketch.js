const TOKEN_ID = 5;

const RANDOM_MODULUS = 2 ** 32;
const AREA_COUNT_MODULUS = 14;
const MIN_LINES = 1;
const MAX_LINES = 300;
const MIN_SPEED = 4;
const MAX_SPEED = 30;

const AREAS = createAreas(TOKEN_ID);
const LINE_POSITIONS = AREAS.map((area) => createLinePositions(area.lineCount));
const AREA_OFFSETS = AREAS.map(() => 0);
const AREA_TRAVEL = AREAS.map(() => 0);
let previousTime = 0;
let audioContext;

function createRandomGenerator(tokenId) {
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
  const nextRandom = createRandomGenerator(tokenId);
  const areaCount = (tokenId % AREA_COUNT_MODULUS) + 2;
  const positions = Array.from(
    { length: Math.max(0, areaCount - 1) },
    () => nextRandom(),
  )
    .map((position) => position / RANDOM_MODULUS)
    .sort((first, second) => first - second);
  positions.push(1);

  return positions.map((position) => {
    const lineCount = randomInteger(nextRandom, MIN_LINES, MAX_LINES);
    const magnitude = randomInteger(nextRandom, MIN_SPEED, MAX_SPEED);
    const speed = nextRandom() < RANDOM_MODULUS / 2 ? -magnitude : magnitude;

    return { position, lineCount, speed };
  });
}

function generatePseudocode(tokenId = TOKEN_ID) {
  const areas = createAreas(tokenId);
  const derivedValues = areas.map(
    (area, index) =>
      `  AREA ${index + 1}: position = ${area.position}, lineCount = ${area.lineCount}, speed = ${area.speed}`,
  );

  return [
    `TOKEN_ID = ${tokenId} (INPUT TOKEN ID)`,
    '',
    'CONSTANT RANDOM_MODULUS = 2^32',
    `CONSTANT MIN_LINES = ${MIN_LINES}`,
    `CONSTANT MAX_LINES = ${MAX_LINES}`,
    `CONSTANT MIN_SPEED = ${MIN_SPEED}`,
    `CONSTANT MAX_SPEED = ${MAX_SPEED}`,
    '',
    'FUNCTION NEXT_RANDOM()',
    '  state = (1,664,525 * state + 1,013,904,223) MODULO 2^32',
    '  RETURN state',
    '',
    'FUNCTION RANDOM_INTEGER(minimum, maximum)',
    '  state = NEXT_RANDOM()',
    '  RETURN minimum + FLOOR(state * (maximum - minimum + 1) / RANDOM_MODULUS)',
    '',
    'AREA_COUNT = (TOKEN_ID MODULO 14) + 2',
    'STATE = TOKEN_ID MODULO RANDOM_MODULUS',
    'GENERATE AREA_COUNT - 1 positions with NEXT_RANDOM()',
    'CONVERT positions to the range 0 through 1 and sort them',
    'APPEND position 1 as the right edge',
    'FOR each position',
    '  lineCount = RANDOM_INTEGER(MIN_LINES, MAX_LINES)',
    '  magnitude = RANDOM_INTEGER(MIN_SPEED, MAX_SPEED)',
    '  speed = positive or negative magnitude based on NEXT_RANDOM()',
    '  line positions are index / lineCount (equal intervals)',
    '  play a short high-pitched sine tone whenever a new line enters the scene',
    'END FOR',
    '',
    'FUNCTION PLAY_TONE(areaIndex)',
    '  oscillator = short sine wave at a high frequency',
    '  PLAY oscillator for a brief duration',
    'END FUNCTION',
    '',
    'TOKEN-ID DERIVED VALUES',
    ...derivedValues,
  ].join('\n');
}

window.generatePseudocode = generatePseudocode;
console.log(generatePseudocode());

function createLinePositions(lineCount) {
  return Array.from({ length: lineCount }, (_, index) => index / lineCount);
}

function enableAudio() {
  audioContext ||= new AudioContext();
  audioContext.resume();
}

function playTone(areaIndex) {
  if (!audioContext || audioContext.state !== 'running') return;

  const now = audioContext.currentTime;
  const oscillator = audioContext.createOscillator();
  const gain = audioContext.createGain();
  oscillator.type = 'sine';
  oscillator.frequency.value = 2880 + (areaIndex % 8) * 1100;
  gain.gain.setValueAtTime(0.04, now);
  gain.gain.exponentialRampToValueAtTime(0.001, now + 0.025);
  oscillator.connect(gain);
  gain.connect(audioContext.destination);
  oscillator.start(now);
  oscillator.stop(now + 0.025);
}

window.enableAudio = enableAudio;
window.addEventListener('pointerdown', enableAudio, { once: true });

const canvas = document.getElementById('canvas');
const context = canvas.getContext('2d');

function resizeCanvas() {
  const pixelRatio = window.devicePixelRatio || 1;
  const width = window.innerWidth;
  const height = window.innerHeight;

  canvas.width = width * pixelRatio;
  canvas.height = height * pixelRatio;
  context.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0);

  drawLines(width, height);
}

function drawLines(width, height) {
  context.fillStyle = '#000';
  context.fillRect(0, 0, width, height);

  context.strokeStyle = '#fff';

  let left = 0;

  for (const [index, area] of AREAS.entries()) {
    const right = Math.max(left, Math.min(area.position, 1) * width);
    drawArea(
      left,
      right,
      height,
      AREA_OFFSETS[index],
      LINE_POSITIONS[index],
    );
    left = right;
  }
}

function drawArea(left, right, height, offset, positions) {
  if (right <= left || positions.length === 0) return;

  positions.forEach((position, index) => {
    const nextPosition = positions[(index + 1) % positions.length];
    const interval =
      (index === positions.length - 1
        ? 1 - position + nextPosition
        : nextPosition - position) * height;
    const y = ((position * height + offset) % height + height) % height;

    context.lineWidth = interval / 2;
    context.beginPath();
    context.moveTo(left, y);
    context.lineTo(right, y);
    context.stroke();
  });
}

function animate(time) {
  const elapsed = previousTime === 0 ? 0 : (time - previousTime) / 1000;
  previousTime = time;

  AREA_OFFSETS.forEach((_, index) => {
    const area = AREAS[index];
    const spacing = window.innerHeight / area.lineCount;
    const previousLine = Math.floor(Math.abs(AREA_TRAVEL[index]) / spacing);
    AREA_TRAVEL[index] += area.speed * elapsed;
    const currentLine = Math.floor(Math.abs(AREA_TRAVEL[index]) / spacing);

    for (let line = previousLine; line < currentLine; line += 1) {
      playTone(index);
    }

    AREA_OFFSETS[index] = AREA_TRAVEL[index] % window.innerHeight;
  });

  drawLines(window.innerWidth, window.innerHeight);
  window.requestAnimationFrame(animate);
}

window.addEventListener('resize', resizeCanvas);
resizeCanvas();
window.requestAnimationFrame(animate);
