const TOKEN_ID = 5;

const MIN_LINE_COUNT = 100;
const MAX_LINE_COUNT = 500;
const MIN_SPEED = 4;
const MAX_SPEED = 30;
const MAX_MODULO = 50;

const AREAS = createAreas(TOKEN_ID);

const AREA_OFFSETS = AREAS.map(() => 0);
let previousTime = 0;

function generatePseudocode() {
  const areaValues = AREAS.map(
    ([position, lineCount, speed, moduloA, moduloB], index) =>
      `  AREA ${index + 1}: position=${position.toFixed(6)}, lines=${lineCount}, speed=${speed}, moduloA=${moduloA}, moduloB=${moduloB}`,
  );

  return [
    'INPUT token ID = ' + TOKEN_ID,
    'INITIALIZE RANDOM_STATE = token ID modulo 2^32',
    'FUNCTION RANDOM():',
    '  RANDOM_STATE = LOWEST_32_BITS(1664525 * RANDOM_STATE + 1013904223)',
    '  RETURN RANDOM_STATE / 4294967296',
    'FUNCTION RANDOM_INTEGER(minimum, maximum):',
    '  RETURN minimum + FLOOR(RANDOM() * (maximum - minimum + 1))',
    'AREA_COUNT = token ID',
    'GENERATE AREA_COUNT - 1 random positions between 0 and 1',
    'SORT the positions from left to right',
    'APPEND position 1 as the right edge of the final area',
    'FOR each area:',
    '  GENERATE line count, speed, modulo A, and modulo B from the seeded generator',
    '  DRAW a horizontal line when line index modulo A equals 0 OR modulo B equals 0',
    '  MOVE all lines by the area speed and wrap them at the canvas edges',
    '',
    'DERIVED VALUES:',
    `  AREA_COUNT: ${AREAS.length}`,
    ...areaValues,
  ].join('\n');
}

console.log(generatePseudocode());

function createAreas(tokenID) {
  const random = seededRandom(tokenID);
  const areaCount = Math.max(0, Math.floor(tokenID));

  if (areaCount === 0) return [];

  const positions = Array.from({ length: areaCount - 1 }, random).sort(
    (first, second) => first - second,
  );

  positions.push(1);

  return positions.map((position) => [
    position,
    randomInteger(random, MIN_LINE_COUNT, MAX_LINE_COUNT),
    randomSpeed(random),
    randomInteger(random, 1, MAX_MODULO),
    randomInteger(random, 1, MAX_MODULO),
  ]);
}

function randomInteger(random, minimum, maximum) {
  return minimum + Math.floor(random() * (maximum - minimum + 1));
}

function randomSpeed(random) {
  const magnitude = randomInteger(random, MIN_SPEED, MAX_SPEED);
  return random() < 0.5 ? -magnitude : magnitude;
}

function seededRandom(tokenID) {
  let state = tokenID >>> 0;

  return () => {
    state = (Math.imul(1664525, state) + 1013904223) >>> 0;
    return state / 4294967296;
  };
}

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

  for (const [index, [position, lineCount, , moduloA, moduloB]] of AREAS.entries()) {
    const right = Math.max(left, Math.min(position, 1) * width);
    drawArea(
      left,
      right,
      height,
      lineCount,
      AREA_OFFSETS[index],
      moduloA,
      moduloB,
    );
    left = right;
  }
}

function drawArea(left, right, height, lineCount, offset, moduloA, moduloB) {
  if (right <= left || lineCount <= 0) return;

  const interval = height / lineCount;
  context.lineWidth = 1;
  context.beginPath();

  for (let index = 0; index < lineCount; index += 1) {
    const matchesModulo =
      (moduloA == null && moduloB == null) ||
      (moduloA != null && index % moduloA === 0) ||
      (moduloB != null && index % moduloB === 0);

    if (!matchesModulo) continue;

    const y = ((index * interval + offset) % height + height) % height;
    context.moveTo(left, y);
    context.lineTo(right, y);
  }

  context.stroke();
}

function animate(time) {
  const elapsed = previousTime === 0 ? 0 : (time - previousTime) / 1000;
  previousTime = time;

  AREAS.forEach(([, , speed], index) => {
    AREA_OFFSETS[index] =
      (AREA_OFFSETS[index] + speed * elapsed) % window.innerHeight;
  });

  drawLines(window.innerWidth, window.innerHeight);
  window.requestAnimationFrame(animate);
}

window.addEventListener('resize', resizeCanvas);
resizeCanvas();
window.requestAnimationFrame(animate);
