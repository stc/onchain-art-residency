let waveFrequency = 0.08;
let waveDirection = 30; // Degrees: 0–360.
let ditherSize = 8; // Width and height of each dither square.
let secondWaveFrequency = 0.08;
let secondWaveDirection = 30; // Degrees: 0–360.
let waveExposure = 1;
let secondWaveExposure = 1;

const sourceSize = 128;

function setup() {
  const canvas = createCanvas(256, 128);
  canvas.parent('canvas-container');
  pixelDensity(1);
  noSmooth();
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
  drawDitheredWave(
    direction,
    frequency,
    waveExposure,
    secondDirection,
    secondFrequency,
    secondWaveExposure,
  );
}

function readControls() {
  waveFrequency = Number(document.getElementById('wave-frequency').value);
  waveDirection = Number(document.getElementById('wave-direction').value);
  ditherSize = Number(document.getElementById('dither-size').value);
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

  document.getElementById('wave-frequency-value').value = waveFrequency;
  document.getElementById('wave-direction-value').value = waveDirection;
  document.getElementById('dither-size-value').value = ditherSize;
  document.getElementById('second-wave-frequency-value').value =
    secondWaveFrequency;
  document.getElementById('second-wave-direction-value').value =
    secondWaveDirection;
  document.getElementById('wave-exposure-value').value = waveExposure;
  document.getElementById('second-wave-exposure-value').value =
    secondWaveExposure;
}

function drawSourceWave(direction, frequency, exposure) {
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
}

function drawDitheredWave(
  direction,
  frequency,
  exposure,
  secondDirection,
  secondFrequency,
  secondExposure,
) {
  const size = max(1, floor(ditherSize));
  const columns = ceil(sourceSize / size);
  const rows = ceil(sourceSize / size);
  const values = [];

  for (let y = 0; y < rows; y += 1) {
    values[y] = [];

    for (let x = 0; x < columns; x += 1) {
      const sampleX = min(x * size + size / 2, sourceSize - 1);
      const sampleY = min(y * size + size / 2, sourceSize - 1);
      values[y][x] = combinedWaveBrightness(
        sampleX,
        sampleY,
        direction,
        frequency,
        exposure,
        secondDirection,
        secondFrequency,
        secondExposure,
      );
    }
  }

  noStroke();

  for (let y = 0; y < rows; y += 1) {
    for (let x = 0; x < columns; x += 1) {
      const adjusted = constrain(values[y][x], 0, 255);
      const output = adjusted < 128 ? 0 : 255;
      const error = adjusted - output;

      fill(output);
      rect(sourceSize + x * size, y * size, size, size);

      distributeError(values, x + 1, y, error * (7 / 16));
      distributeError(values, x - 1, y + 1, error * (3 / 16));
      distributeError(values, x, y + 1, error * (5 / 16));
      distributeError(values, x + 1, y + 1, error * (1 / 16));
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

function distributeError(values, x, y, error) {
  if (values[y] && values[y][x] !== undefined) {
    values[y][x] += error;
  }
}
