const TOKEN_ID = 5;

const RANDOM_MODULUS = 2 ** 32;
const MIN_LINES = 1;
const MAX_LINES = 300;
const MIN_SPEED = 4;
const MAX_SPEED = 30;

let randomState = TOKEN_ID >>> 0;
const AREAS = createAreas(TOKEN_ID);
const LINE_POSITIONS = AREAS.map((area) => createLinePositions(area.lineCount));
const AREA_OFFSETS = AREAS.map(() => 0);
let previousTime = 0;

function nextRandom() {
  randomState = (Math.imul(1_664_525, randomState) + 1_013_904_223) >>> 0;
  return randomState;
}

function randomInteger(minimum, maximum) {
  const state = nextRandom();
  return minimum + Math.floor((state * (maximum - minimum + 1)) / RANDOM_MODULUS);
}

function createAreas(areaCount) {
  const positions = Array.from(
    { length: Math.max(0, areaCount - 1) },
    nextRandom,
  )
    .map((position) => position / RANDOM_MODULUS)
    .sort((first, second) => first - second);
  positions.push(1);

  return positions.map((position) => {
    const lineCount = randomInteger(MIN_LINES, MAX_LINES);
    const magnitude = randomInteger(MIN_SPEED, MAX_SPEED);
    const speed = nextRandom() < RANDOM_MODULUS / 2 ? -magnitude : magnitude;

    return { position, lineCount, speed };
  });
}

function createLinePositions(lineCount) {
  return Array.from({ length: lineCount }, (_, index) => index / lineCount);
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
    AREA_OFFSETS[index] =
      (AREA_OFFSETS[index] + AREAS[index].speed * elapsed) % window.innerHeight;
  });

  drawLines(window.innerWidth, window.innerHeight);
  window.requestAnimationFrame(animate);
}

window.addEventListener('resize', resizeCanvas);
resizeCanvas();
window.requestAnimationFrame(animate);
