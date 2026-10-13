const TOKEN_ID = 33;

const RANDOM_MODULUS = 2 ** 32;
const AREA_COUNT_MODULUS = 16;
const MIN_LINES = 10;
const MAX_LINES = 600;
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
  const areaCount = (tokenId % AREA_COUNT_MODULUS) + 1;
  const positions = Array.from(
    { length: Math.max(0, areaCount - 1) },
    () => nextRandom(),
  )
    .map((position) => position / RANDOM_MODULUS)
    .sort((first, second) => first - second);
  positions.push(1);
  const denseAreaCount =
    areaCount > 1 ? (nextRandom() < RANDOM_MODULUS / 2 ? 1 : 2) : 1;
  const denseAreaIndex = nextRandom() % areaCount;
  const secondDenseAreaIndex =
    areaCount > 1
      ? (denseAreaIndex + 1 + (nextRandom() % (areaCount - 1))) % areaCount
      : 0;

  return positions.map((position, index) => {
    const isDense =
      index === denseAreaIndex ||
      (denseAreaCount === 2 && index === secondDenseAreaIndex);
    const lineCount = randomInteger(
      nextRandom,
      isDense ? 1 : MIN_LINES,
      isDense ? 4 : MAX_LINES,
    );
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
    `TOKEN_ID = ${tokenId}`,
    '',
    'CANVAS_BACKGROUND = BLACK',
    'LINE_COLOR = WHITE',
    'AREA_COUNT = (TOKEN_ID MODULO 16) + 1',
    'AREA_COUNT repeats every 16 token IDs and ranges from 1 through 16',
    '',
    'PSEUDORANDOM GENERATOR',
    '  state = TOKEN_ID MODULO 2^32',
    '  NEXT_RANDOM:',
    '    state = (1,664,525 * state + 1,013,904,223) MODULO 2^32',
    '    RETURN state',
    '  RANDOM_INTEGER(minimum, maximum):',
    '    value = NEXT_RANDOM()',
    '    RETURN minimum + FLOOR(value * (maximum - minimum + 1) / 2^32)',
    '',
    'CREATE AREAS',
    '  Divide the canvas into AREA_COUNT vertical areas using NEXT_RANDOM()',
    '  Sort the positions from left to right',
    '  DENSE_AREA_COUNT = 2 if NEXT_RANDOM() is at least 2^31, otherwise 1',
    '  Select one or two distinct areas using NEXT_RANDOM() as dense areas',
    '  FOR each area',
    '    IF this is a dense area',
    '      lineCount = RANDOM_INTEGER(1, 4)',
    '    ELSE',
    '      lineCount = RANDOM_INTEGER(10, 600)',
    '    END IF',
    '    speedMagnitude = RANDOM_INTEGER(4, 30)',
    '    Choose direction using NEXT_RANDOM()',
    '  END FOR',
    '',
    'ANIMATION LOOP',
    '  Clear the canvas with CANVAS_BACKGROUND',
    '  FOR each area',
    '    Draw its horizontal lines using LINE_COLOR',
    '    Set each line width to half the distance to the next line',
    '    Move the lines vertically according to the area speed',
    '  END FOR',
    '  Play a short tone when a line enters the scene',
    '  Repeat',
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
