let waveFrequency = 0.08;
let waveDirection = 30; // Degrees: 0–360.
let secondWaveFrequency = 0.08;
let secondWaveDirection = 30; // Degrees: 0–360.
let waveExposure = 1;
let secondWaveExposure = 1;
let sectionSizes = [1, 1, 1, 1];
let sectionDitherSizes = [2, 4, 8, 16];

const sourceSize = 128;
const ditherScale = 4;
const previewSize = 32;
let ditheredPixels;

function setup() {
  const canvas = createCanvas(
    sourceSize + sourceSize * ditherScale,
    sourceSize * ditherScale,
  );
  canvas.parent('canvas-holder');
  pixelDensity(1);
  noSmooth();
  ditheredPixels = Array.from({ length: sourceSize }, () =>
    Array(sourceSize).fill(false),
  );
  setupRandomizer();
  setupFullscreen();
}

function setupFullscreen() {
  const button = document.getElementById('fullscreen-result');
  const canvas = document.querySelector('#canvas-holder canvas');

  button.addEventListener('click', async () => {
    if (document.fullscreenElement) {
      await document.exitFullscreen();
    } else {
      await canvas.requestFullscreen();
    }
  });

  document.addEventListener('fullscreenchange', () => {
    button.textContent = document.fullscreenElement
      ? 'Exit fullscreen'
      : 'Fullscreen result';
  });
}

function setupRandomizer() {
  const ranges = document.querySelectorAll('#controls input[type="range"]');

  ranges.forEach((range) => {
    const min = createBoundInput('min', range);
    const max = createBoundInput('max', range);
    range.parentElement.insertBefore(min, range);
    range.parentElement.insertBefore(max, range.nextSibling);

    min.addEventListener('change', () => updateRangeBounds(range, min, max));
    max.addEventListener('change', () => updateRangeBounds(range, min, max));
  });

  document.getElementById('randomize').addEventListener('click', () => {
    ranges.forEach((range) => {
      const min = range.parentElement.querySelector('.random-min');
      const max = range.parentElement.querySelector('.random-max');
      const lower = Number(min.value);
      const upper = Number(max.value);
      const step = Number(range.step) || 1;
      const steps = Math.floor((upper - lower) / step);
      const value = lower + Math.floor(Math.random() * (steps + 1)) * step;

      range.value = formatNumber(Math.min(value, upper), step);
    });
  });
}

function createBoundInput(bound, range) {
  const input = document.createElement('input');
  input.type = 'number';
  input.className = `random-bound random-${bound}`;
  input.value = range[bound];
  input.step = range.step;
  input.title = `${bound} bound for randomization`;
  input.setAttribute('aria-label', `${bound} random value for ${range.id}`);
  return input;
}

function updateRangeBounds(range, min, max) {
  let lower = Number(min.value);
  let upper = Number(max.value);

  if (lower > upper) {
    [lower, upper] = [upper, lower];
    min.value = lower;
    max.value = upper;
  }

  range.min = lower;
  range.max = upper;
  range.value = Math.min(Math.max(Number(range.value), lower), upper);
}

function formatNumber(value, step) {
  const decimals = String(step).split('.')[1]?.length || 0;
  return Number(value.toFixed(decimals));
}

function draw() {
  readControls();

  const direction = radians(waveDirection);
  const frequency = waveFrequency;
  const secondDirection = radians(secondWaveDirection);
  const secondFrequency = secondWaveFrequency;

  background(0);
  drawSourceWave(direction, frequency, waveExposure);
  drawSourceWave(secondDirection, secondFrequency, secondWaveExposure);

  // Keep the source preview at native size, and show the generated result
  // enlarged beside it so the dither pattern is easy to inspect.
  push();
  translate(sourceSize, 0);
  scale(ditherScale);
  ditheredPixels = Array.from({ length: sourceSize }, () =>
    Array(sourceSize).fill(false),
  );
  drawDitheredSections(
    direction,
    frequency,
    waveExposure,
    secondDirection,
    secondFrequency,
    secondWaveExposure,
  );
  pop();
  updateSvgPreview();
}

function updateSvgPreview() {
  const cells = [];
  const scale = sourceSize / previewSize;

  for (let y = 0; y < previewSize; y += 1) {
    for (let x = 0; x < previewSize; x += 1) {
      let whitePixels = 0;
      const startX = x * scale;
      const startY = y * scale;

      for (let sourceY = startY; sourceY < startY + scale; sourceY += 1) {
        for (let sourceX = startX; sourceX < startX + scale; sourceX += 1) {
          if (ditheredPixels[sourceY][sourceX]) whitePixels += 1;
        }
      }

      if (whitePixels >= (scale * scale) / 2) {
        cells.push(`<rect x="${x}" y="${y}" width="1" height="1"/>`);
      }
    }
  }

  document.getElementById('small-dither-preview').innerHTML =
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${previewSize} ${previewSize}" shape-rendering="crispEdges"><rect width="${previewSize}" height="${previewSize}" fill="#000"/><g fill="#fff">${cells.join('')}</g></svg>`;
}

function readControls() {
  waveFrequency = Number(document.getElementById('wave-frequency').value);
  waveDirection = Number(document.getElementById('wave-direction').value);
  secondWaveFrequency = Number(
    document.getElementById('second-wave-frequency').value,
  );
  secondWaveDirection = Number(
    document.getElementById('second-wave-direction').value,
  );
  waveExposure = Number(document.getElementById('wave-exposure').value);
  secondWaveExposure = Number(
    document.getElementById('second-wave-exposure').value,
  );
  sectionSizes = [1, 2, 3, 4].map((section) =>
    Number(document.getElementById(`section-${section}-size`).value),
  );
  sectionDitherSizes = [1, 2, 3, 4].map((section) =>
    Number(document.getElementById(`section-${section}-dither`).value),
  );

  document.getElementById('wave-frequency-value').value = waveFrequency;
  document.getElementById('wave-direction-value').value = waveDirection;
  document.getElementById('second-wave-frequency-value').value =
    secondWaveFrequency;
  document.getElementById('second-wave-direction-value').value =
    secondWaveDirection;
  document.getElementById('wave-exposure-value').value = waveExposure;
  document.getElementById('second-wave-exposure-value').value =
    secondWaveExposure;

  sectionSizes.forEach((size, index) => {
    document.getElementById(`section-${index + 1}-size-value`).value = size;
  });
  sectionDitherSizes.forEach((size, index) => {
    document.getElementById(`section-${index + 1}-dither-value`).value = size;
  });
}

function drawSourceWave(direction, frequency, exposure) {
  drawingContext.save();
  drawingContext.beginPath();
  drawingContext.rect(0, 0, sourceSize, sourceSize);
  drawingContext.clip();

  push();
  translate(sourceSize / 2, sourceSize / 2);
  rotate(direction);
  strokeWeight(1);

  for (let x = -sourceSize; x < sourceSize; x += 1) {
    const brightness = constrain(
      map(sin(x * frequency), -1, 1, 0, 255) * exposure,
      0,
      255,
    );

    stroke(255, brightness);
    line(x, -sourceSize * 2, x, sourceSize * 2);
  }

  pop();
  drawingContext.restore();
}

function drawDitheredSections(
  direction,
  frequency,
  exposure,
  secondDirection,
  secondFrequency,
  secondExposure,
) {
  const totalSize = sectionSizes.reduce((sum, size) => sum + size, 0);
  // Keep one error field for the complete source image so diffusion can
  // continue across band boundaries, even when the block size changes.
  const errors = Array.from({ length: sourceSize + 1 }, () =>
    Array(sourceSize + 1).fill(0),
  );
  let sectionY = 0;
  let sourceY = 0;

  for (let section = 0; section < 4; section += 1) {
    const sectionHeight = (sectionSizes[section] / totalSize) * sourceSize;
    drawDitheredSection(
      0,
      sectionY,
      sourceY,
      sectionHeight,
      sectionDitherSizes[section],
      direction,
      frequency,
      exposure,
      secondDirection,
      secondFrequency,
      secondExposure,
      errors,
    );
    sectionY += sectionHeight;
    sourceY += sectionHeight;
  }
}

function drawDitheredSection(
  offsetX,
  offsetY,
  sourceY,
  sectionHeight,
  ditherSize,
  direction,
  frequency,
  exposure,
  secondDirection,
  secondFrequency,
  secondExposure,
  errors,
) {
  const size = max(1, floor(ditherSize));
  const columns = ceil(sourceSize / size);
  const rows = ceil(sectionHeight / size);
  const values = [];

  for (let y = 0; y < rows; y += 1) {
    values[y] = [];

    for (let x = 0; x < columns; x += 1) {
      const blockStartX = x * size;
      const blockStartY = floor(sourceY + y * size);
      const blockEndX = min(blockStartX + size, sourceSize);
      const blockEndY = min(floor(sourceY + (y + 1) * size), sourceSize);
      let brightnessTotal = 0;
      let pixelCount = 0;

      // Average the complete block instead of relying on a single center
      // sample, making the result less sensitive to small parameter changes.
      for (let pixelY = blockStartY; pixelY < blockEndY; pixelY += 1) {
        for (let pixelX = blockStartX; pixelX < blockEndX; pixelX += 1) {
          brightnessTotal += combinedWaveBrightness(
            pixelX,
            pixelY,
            direction,
            frequency,
            exposure,
            secondDirection,
            secondFrequency,
            secondExposure,
          );
          pixelCount += 1;
        }
      }

      values[y][x] = pixelCount > 0 ? brightnessTotal / pixelCount : 0;
    }
  }

  noStroke();

  // Always scan left-to-right, then top-to-bottom. Do not alternate the
  // direction between rows: this keeps every frame reproducible.
  for (let y = 0; y < rows; y += 1) {
    for (let x = 0; x < columns; x += 1) {
      // Add the error accumulated from already-processed cells before
      // quantizing. The fixed scan order makes the result deterministic.
      const sampleX = floor(x * size);
      const sampleY = floor(sourceY + y * size);
      const adjusted = values[y][x] + errors[sampleY][sampleX];
      const output = adjusted >= 127.5 ? 255 : 0;
      const error = adjusted - output;

      // Floyd–Steinberg error diffusion:
      //       7
      //   3   5   1
      const nextX = sampleX + size;
      const nextY = sampleY + size;
      if (nextX < sourceSize) errors[sampleY][nextX] += (error * 7) / 16;
      if (x > 0 && nextY <= sourceSize) {
        errors[nextY][max(0, sampleX - size)] += (error * 3) / 16;
      }
      if (nextY <= sourceSize) errors[nextY][sampleX] += (error * 5) / 16;
      if (nextX < sourceSize && nextY <= sourceSize) {
        errors[nextY][nextX] += error / 16;
      }

      fill(output);
      rect(offsetX + x * size, offsetY + y * size, size, size);

      const startX = sampleX;
      const endX = min(startX + size, sourceSize);
      const startY = sampleY;
      const endY = min(startY + size, sourceSize);
      for (let pixelY = startY; pixelY < endY; pixelY += 1) {
        for (let pixelX = startX; pixelX < endX; pixelX += 1) {
          ditheredPixels[pixelY][pixelX] = output === 255;
        }
      }

    }
  }
}

function waveBrightness(x, y, direction, frequency, exposure) {
  const center = sourceSize / 2;
  const deltaX = x - center;
  const deltaY = y - center;
  const localX = deltaX * cos(direction) + deltaY * sin(direction);

  return constrain(
    map(sin(localX * frequency), -1, 1, 0, 255) * exposure,
    0,
    255,
  );
}

function combinedWaveBrightness(
  x,
  y,
  direction,
  frequency,
  exposure,
  secondDirection,
  secondFrequency,
  secondExposure,
) {
  const first = waveBrightness(x, y, direction, frequency, exposure);
  const second = waveBrightness(
    x,
    y,
    secondDirection,
    secondFrequency,
    secondExposure,
  );

  return 255 - ((255 - first) * (255 - second)) / 255;
}
