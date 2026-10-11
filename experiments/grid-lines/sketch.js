const AREA_COUNT = 3;
const MIN_LINES = 1;
const MAX_LINES = 10;
const MIN_SPEED = 4;
const MAX_SPEED = 14;

let AREA_INTERVAL_MODES = [];
for(let i=0; i<AREA_COUNT; i++) {
  Math.random() > 0.5 ? AREA_INTERVAL_MODES[i] = 'random' : AREA_INTERVAL_MODES[i] = 'equal';
}
const AREAS = randomizeAreas(AREA_COUNT);
const LINE_POSITIONS = AREAS.map(([, lineCount], index) =>
  createLinePositions(lineCount, AREA_INTERVAL_MODES[index] === 'random'),
);
const AREA_SPEEDS = AREAS.map(() => randomSpeed());
const AREA_OFFSETS = AREAS.map(() => 0);
let previousTime = 0;

function randomizeAreas(areaCount) {
  const positions = Array.from({ length: Math.max(0, areaCount - 1) }, () =>
    Math.random(),
  ).sort((first, second) => first - second);

  return Array.from({ length: areaCount }, (_, index) => {
    const position = index === areaCount - 1 ? 1 : positions[index];
    const lineCount = Math.floor(
      Math.random() * (MAX_LINES - MIN_LINES + 1) + MIN_LINES,
    );

    return [position, lineCount];
  });
}

function createLinePositions(lineCount, random) {
  const positions = Array.from({ length: lineCount }, (_, index) =>
    random ? Math.random() : index / lineCount,
  );

  return random ? positions.sort((first, second) => first - second) : positions;
}

function randomSpeed() {
  const magnitude =
    Math.floor(Math.random() * (MAX_SPEED - MIN_SPEED + 1)) + MIN_SPEED;
  return Math.random() < 0.5 ? -magnitude : magnitude;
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

  for (const [index, [position, lineCount]] of AREAS.entries()) {
    const right = Math.max(left, Math.min(position, 1) * width);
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
      (AREA_OFFSETS[index] + AREA_SPEEDS[index] * elapsed) % window.innerHeight;
  });

  drawLines(window.innerWidth, window.innerHeight);
  window.requestAnimationFrame(animate);
}

window.addEventListener('resize', resizeCanvas);
resizeCanvas();
window.requestAnimationFrame(animate);
