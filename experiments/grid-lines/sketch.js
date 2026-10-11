const AREA_COUNT = 3;
const MIN_LINES = 2;
const MAX_LINES = 100;
const INTERVAL_MODE = 'random'; // 'equal' or 'random'
const AREAS = randomizeAreas(AREA_COUNT);
const RANDOM_LINE_POSITIONS = AREAS.map(([, lineCount]) =>
  createRandomLinePositions(lineCount),
);
const AREA_SPEEDS = AREAS.map((_, index) =>
  (index % 2 === 0 ? 1 : -1) * (4 + index * 2),
);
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

function createRandomLinePositions(lineCount) {
  return Array.from({ length: lineCount }, () => Math.random()).sort(
    (first, second) => first - second,
  );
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
      lineCount,
      AREA_OFFSETS[index],
      RANDOM_LINE_POSITIONS[index],
    );
    left = right;
  }
}

function drawArea(left, right, height, lineCount, offset, randomPositions) {
  if (right <= left || lineCount <= 0) return;

  if (INTERVAL_MODE === 'random') {
    drawRandomIntervalLines(left, right, height, offset, randomPositions);
    return;
  }

  drawEqualIntervalLines(left, right, height, lineCount, offset);
}

function drawEqualIntervalLines(left, right, height, lineCount, offset) {
  const interval = height / lineCount;
  context.lineWidth = interval / 2;
  context.beginPath();

  for (let index = 0; index < lineCount; index += 1) {
    const y = ((index * interval + offset) % height + height) % height;
    context.moveTo(left, y);
    context.lineTo(right, y);
  }

  context.stroke();
}

function drawRandomIntervalLines(left, right, height, offset, positions) {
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
