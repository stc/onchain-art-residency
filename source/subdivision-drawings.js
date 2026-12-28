/* 

A javascript implementation of the subdivision drawing idea
Seed should be derived from the token transaction hash, combined with the token ID


*/

(() => {
  'use strict';

  const seedStart = 11;
  const layout = {
    depth: 8,
    split: 0.96,
    min: 0.006,
    large: 0.02,
    font: 0.013333333333333334,
    label: 0.004444444444444444,
    line: 0.001,
    padding: 0.04
  };
  const motion = {
    verticalWait: [5, 12],
    horizontalWait: [7, 15],
    horizontalDistance: [0.03, 0.3],
    resizeWait: [12, 24],
    rest: 0.6,
    firstDistance: [0.25, 0.45],
    firstDuration: [1.2, 3.2]
  };

  function mixSeed(seed) {
    let state = seed >>> 0;
    state = Math.imul(state ^ (state >>> 16), 2246822507) >>> 0;
    state = Math.imul(state ^ (state >>> 13), 3266483099) >>> 0;
    return (state ^ (state >>> 16)) >>> 0;
  }

  function createRandom(seed) {
    let state = mixSeed(seed);
    return () => {
      state = (state + 0x6d2b79f5) >>> 0;
      let t = Math.imul(state ^ (state >>> 15), state | 1);
      t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }

  let seed = seedStart;
  let random = createRandom(seed);
  const between = (min, max) => min + random() * (max - min);
  const chance = probability => random() < probability;
  const pick = items => items[Math.floor(random() * items.length)];

  const palettes = [
    ['#000', '#ddd'],
    ['#f00', '#aaa'],
    ['#00d', '#ddd'],
    ['#ddd', '#00d'],
    ['#ddd', '#000'],
    ['#0d0', '#061006'],
    ['#ffb000', '#100b00'],
    ['#fd0', '#061018'],
    ['#55ff55', '#f00'],
    ['#ff55ff', '#22d'],
    ['#00ffff', '#f0f'],
    ['#fff', '#f00'],
    ['#fff', '#000'],
    ['#009', '#ffb000'],
    ['#060', '#ffb000'],
    ['#000', '#ffb000'],
  ];
  function paletteFor(seed) {
    const random = createRandom(seed);
    return palettes[Math.floor(random() * palettes.length)];
  }

  const palette = paletteFor(seed);

  function toFixed(value, decimals) {
    return value.toFixed(decimals);
  }

  function createComposition(width, height, maxDepth, splitProbability) {
    const minCell = Math.min(width, height) * layout.min;
    const minSplit = minCell * 2;
    const cells = [];
    const accents = palette;
    const usedAccent = [false, false];

    function leafColor(region, avoidDark) {
      if (!usedAccent[region]) {
        usedAccent[region] = true;
        return accents[region];
      }
      return pick(avoidDark && region === 1
        ? [palette[1], accents[region]]
        : [palette[0], palette[1], accents[region]]);
    }

    function addLeaf(x, y, w, h, region, avoidDark) {
      const mover = chance(0.65) && h > minCell * 2;
      const color = leafColor(region, avoidDark);
      const direction = chance(0.5) ? -1 : 1;
      const speed = mover ? direction * between(0.04, 0.09) * height : 0;
      const moveEdge = mover ? (chance(0.5) ? 'top' : 'bottom') : null;
      const blinkWait = between(30, 90);
      const heightPhase = between(0, Math.PI * 2);
      const heightRate = between(0.2, 0.8);
      cells.push({
        x, y, w, h, region, color, mover, speed, moveEdge,
        edgeMax: mover ? h * 0.45 : 0,
        shrinkMax: mover ? h * 0.35 : 0,
        sizeOffset: 0,
        sizeTarget: 0,
        sizeMoveIn: between(...motion.resizeWait),
        sizeResponse: between(1.5, 4),
        offset: 0,
        alpha: 1,
        blinkWait,
        blinkT: -1,
        heightPhase,
        heightRate,
        velocity: 0,
        target: 0,
        moveIn: between(...motion.verticalWait),
        response: 2,
        dashFrom: 0,
        dashTo: 0,
        dashT: 0,
        dashDur: 0,
        wobblePhase: heightPhase,
        wobbleRate: 0.5 + heightRate
      });
    }

    function subdivide(x, y, w, h, level, region = 0, avoidDark = false) {
      const verticalChance = level === 0
        ? 0.5
        : w / h > 1.25 ? 0.5 : h / w > 1.25 ? 0.1 : 0.4;
      let vertical = chance(verticalChance);
      let span = vertical ? w : h;
      if (span < minSplit) {
        vertical = !vertical;
        span = vertical ? w : h;
      }
      const canSplit = level < maxDepth && span >= minSplit;
      if (!canSplit || (level > 1 && !chance(splitProbability))) {
        addLeaf(x, y, w, h, region, avoidDark);
        return;
      }

      const fraction = level === 0
        ? between(0.1, 0.9)
        : chance(0.5) ? between(0.02, 0.1) : between(0.9, 0.98);
      const cut = Math.min(Math.max(span * fraction, minCell), span - minCell);
      const [first, second] = level === 0 ? [0, 1] : [region, region];
      const protectsSecondLarge = level === 1 && region === 1;
      const firstAvoidDark = avoidDark || (protectsSecondLarge && fraction > 0.5);
      const secondAvoidDark = avoidDark || (protectsSecondLarge && fraction < 0.5);
      if (vertical) {
        subdivide(x, y, cut, h, level + 1, first, firstAvoidDark);
        subdivide(x + cut, y, w - cut, h, level + 1, second, secondAvoidDark);
      } else {
        subdivide(x, y, w, cut, level + 1, first, firstAvoidDark);
        subdivide(x, y + cut, w, h - cut, level + 1, second, secondAvoidDark);
      }
    }

    subdivide(0, 0, width, height, 0);
    const groups = new Map();
    for (const cell of cells) {
      const band = Math.min(3, Math.floor((cell.x / Math.max(width, 1)) * 4));
      const key = `${cell.region}:${band}`;
      if (!groups.has(key)) {
        groups.set(key, {
          offset: 0,
          velocity: 0,
          target: 0,
          moveFor: 0,
           moveIn: between(...motion.horizontalWait),
          rest: 0,
          response: between(0.6, 1.8),
        });
      }
      cell.group = groups.get(key);
    }
    return { cells, groups: [...groups.values()] };
  }

  // Animation

  const blinkDuration = 2.4;
  const easeOutCubic = t => 1 - Math.pow(1 - t, 3);

  function updateBlink(cell, dt) {
    if (cell.blinkT < 0) {
      cell.blinkWait -= dt;
      if (cell.blinkWait <= 0) {
        cell.blinkT = 0;
        playBlinkGrains();
      }
      return;
    }
    cell.blinkT += dt;
    const progress = cell.blinkT / blinkDuration;
    if (progress >= 1) {
      cell.alpha = 1;
      cell.blinkT = -1;
      cell.blinkWait = between(30, 90);
    } else {
      cell.alpha = 1 - Math.sin(Math.PI * progress);
    }
  }

  function startDash(cell, initial = false) {
    const direction = Math.sign(cell.speed);
    cell.dashFrom = cell.offset;
    const distance = initial ? between(...motion.firstDistance) : between(0.04, 0.14);
    cell.dashTo = cell.offset + direction * distance * (compositionHeight || height);
    cell.dashDur = initial ? between(...motion.firstDuration) : between(0.06, 0.2);
    cell.dashT = 0;
    playNote(cell);
    playClick();
  }

  function updateMotion(cell, dt) {
    cell.sizeMoveIn -= dt;
    if (cell.sizeMoveIn <= 0) {
      cell.sizeMoveIn = between(...motion.resizeWait);
      cell.sizeTarget = chance(0.25)
        ? 0
        : (chance(0.5) ? -1 : 1) * between(0.2, 1) * cell.shrinkMax;
      cell.sizeResponse = between(1.5, 4);
    }
    cell.sizeOffset += (cell.sizeTarget - cell.sizeOffset)
      * (1 - Math.exp(-dt * cell.sizeResponse));
    if (cell.dashDur > 0) {
      cell.dashT += dt;
      const progress = Math.min(1, cell.dashT / cell.dashDur);
      cell.offset = cell.dashFrom + (cell.dashTo - cell.dashFrom) * easeOutCubic(progress);
      if (progress >= 1) {
        cell.dashDur = 0;
        cell.velocity = 0;
        cell.target = 0;
        cell.moveIn = between(...motion.verticalWait);
      }
      return;
    }
    cell.moveIn -= dt;
    if (cell.moveIn <= 0 && chance(0.55)) {
      startDash(cell);
      return;
    }
    if (cell.moveIn <= 0) {
      cell.moveIn = between(...motion.verticalWait);
      const fast = chance(0.3);
      cell.response = fast ? between(3, 6) : between(0.8, 2.5);
      if (chance(motion.rest)) {
        cell.target = 0;
      } else {
        cell.target = cell.speed * (fast ? between(2, 5) : between(0.5, 1.4));
      }
    }
    cell.velocity += (cell.target - cell.velocity) * (1 - Math.exp(-dt * cell.response));
    cell.wobblePhase += cell.wobbleRate * dt;
    cell.offset += cell.velocity * (1 + 0.2 * Math.sin(cell.wobblePhase)) * dt;
  }

  function updateCells(cells, dt) {
    for (const group of groups) {
      if (group.moveFor > 0) {
        group.moveFor -= dt;
        if (group.moveFor <= 0) group.target = 0;
      }
      if (group.rest > 0) {
        group.rest -= dt;
        group.target = 0;
      } else {
        group.moveIn -= dt;
        if (group.moveIn <= 0) {
          group.moveIn = between(...motion.horizontalWait);
          if (chance(0.4)) {
            group.target = 0;
            group.rest = between(...motion.horizontalWait);
          } else {
            group.target = (chance(0.5) ? -1 : 1)
              * between(...motion.horizontalDistance) * compositionWidth;
            group.moveFor = between(0.35, 1.2);
          }
          group.response = between(2, 5);
        }
      }
      group.velocity += (group.target - group.velocity)
        * (1 - Math.exp(-dt * group.response));
      group.offset += group.velocity * dt;
    }
    for (const cell of cells) {
      if (cell.mover) {
        updateMotion(cell, dt);
      } else {
        updateBlink(cell, dt);
      }
    }
  }

  function createAnimator(getCells, onFrame) {
    let running = false;
    let lastTime = 0;

    function frame(time) {
      const dt = lastTime ? (time - lastTime) / 1000 : 0;
      lastTime = time;
      updateCells(getCells(), dt);
      onFrame();
      requestAnimationFrame(frame);
    }

    return {
      start() {
        if (running) return;
        running = true;
        requestAnimationFrame(frame);
      }
    };
  }

  // Sounds

  const scaleSteps = [0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24];

  function scaleFor(seed) {
    const root = 110 * Math.pow(4, createRandom(seed + 1)());
    return scaleSteps.map(degree => root * Math.pow(2, degree / 12));
  }

  let audio = null;
  let master = null;
  let reverb = null;
  let noiseBuffer = null;
  let lastClickTime = -1;
  let clickCount = 0;
  let lastNoteTime = -1;

  function createImpulse(duration) {
    const length = Math.round(audio.sampleRate * duration);
    const impulse = audio.createBuffer(2, length, audio.sampleRate);
    for (let channel = 0; channel < 2; channel++) {
      const data = impulse.getChannelData(channel);
      for (let i = 0; i < length; i++) {
        data[i] = (random() * 2 - 1) * Math.pow(1 - i / length, 2);
      }
    }
    return impulse;
  }

  function ensureAudio() {
    if (audio) {
      return audio.state === 'suspended' ? audio.resume() : Promise.resolve();
    }
    audio = new AudioContext();
    master = audio.createGain();
    master.gain.value = 1;
    master.connect(audio.destination);
    reverb = audio.createConvolver();
    reverb.buffer = createImpulse(7);
    const reverbOut = audio.createGain();
    reverbOut.gain.value = 1.4;
    reverb.connect(reverbOut).connect(master);
    noiseBuffer = audio.createBuffer(1, Math.round(audio.sampleRate * 0.05), audio.sampleRate);
    const data = noiseBuffer.getChannelData(0);
    for (let i = 0; i < data.length; i++) data[i] = random() * 2 - 1;
    return audio.resume();
  }

  function grainGain(start, length, amp) {
    const gain = audio.createGain();
    gain.gain.setValueAtTime(0, start);
    gain.gain.linearRampToValueAtTime(amp, start + length * 0.5);
    gain.gain.linearRampToValueAtTime(0, start + length);
    return gain;
  }

  function playLow(t) {
    const base = between(2000, 18820);
    for (let i = 0; i < 8; i++) {
      const start = t + i * 0.016 + random() * 0.004;
      const length = 0.0001 + random() * 0.01;
      const amp = (0.01 + random() * 0.05) * (1 - i / 8);
      const osc = audio.createOscillator();
      osc.frequency.value = base * (1 + random() * 0.25);
      osc.connect(grainGain(start, length, amp)).connect(master);
      osc.start(start);
      osc.stop(start + length);
    }
  }

  function playHigh(t) {
    const center = between(8000, 14000);
    for (let i = 0; i < 6; i++) {
      const start = t + i * 0.005 + random() * 0.002;
      const length = 0.0001 + random() * 0.04;
      const amp = (0.01 + random() * 0.2) * (1 - i / 6);
      const src = audio.createBufferSource();
      src.buffer = noiseBuffer;
      const filter = audio.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = center * (1 + random() * 0.2);
      filter.Q.value = 6;
      src.connect(filter).connect(grainGain(start, length, amp)).connect(master);
      src.start(start, random() * (noiseBuffer.duration - length), length);
    }
  }

  function playNote(cell) {
    if (!audio || audio.state !== 'running') return;
    const now = audio.currentTime;
    if (now - lastNoteTime < 0.08) return;
    lastNoteTime = now;
    const scale = scaleFor(seed);
    const index = Math.min(scale.length - 1, Math.floor((cell.x / width) * scale.length));
    const voices = [0, 2, 4].map(step => scale[Math.min(scale.length - 1, index + step)]);
    const destination = chance(0.35) ? reverb : master;
    for (const frequency of voices) {
      const osc = audio.createOscillator();
      const gain = audio.createGain();
      osc.frequency.value = frequency;
      gain.gain.setValueAtTime(0.0001, now);
      gain.gain.exponentialRampToValueAtTime(0.005 + random() * 0.02, now + 0.0002);
      gain.gain.exponentialRampToValueAtTime(0.00001, now + 0.6);
      osc.connect(gain).connect(destination);
      osc.start(now);
      osc.stop(now + 0.95);
    }
  }

  function playBlinkGrains() {
    if (!audio || audio.state !== 'running') return;
    const now = audio.currentTime;
    const base = 70 * Math.pow(120 / 70, createRandom(seed)());
    const count = Math.round(blinkDuration * 40);
    for (let i = 0; i < count; i++) {
      const progress = i / count;
      const t = now + progress * blinkDuration + random() * 0.01;
      const amp = 0.01 * Math.sin(Math.PI * progress);
      const length = 0.03 + random() * 0.03;
      const osc = audio.createOscillator();
      osc.frequency.value = base * Math.pow(2, Math.floor(random() * 3));
      osc.connect(grainGain(t, length, amp)).connect(master);
      osc.start(t);
      osc.stop(t + length);
    }
  }

  function playClick() {
    if (!audio || audio.state !== 'running') return;
    const now = audio.currentTime;
    if (now - lastClickTime < 0.03) return;
    lastClickTime = now;
    clickCount += 1;
    if (clickCount % 10 === 0) {
      playLow(now);
    }
    if (clickCount % 8 === 0) {
      playHigh(now);
    }
  }

  function playPressChirp() {
    if (!audio || audio.state !== 'running') return;
    const now = audio.currentTime;
    const duration = 0.045;
    const osc = audio.createOscillator();
    const gain = audio.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(10800, now);
    osc.frequency.exponentialRampToValueAtTime(4200, now + 0.018);
    osc.frequency.exponentialRampToValueAtTime(18200, now + duration);
    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.exponentialRampToValueAtTime(0.1, now + 0.001);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + duration);
    osc.connect(gain).connect(master);
    osc.start(now);
    osc.stop(now + duration);
  }

  // Canvas

  const canvas = document.querySelector('#art');
  const ctx = canvas.getContext('2d', { colorSpace: 'display-p3' });
  let width = 0, height = 0;
  let compositionWidth = 0, compositionHeight = 0;
  let initialWidth = typeof RENDER_WIDTH === 'number' ? RENDER_WIDTH : null;
  let initialHeight = typeof RENDER_HEIGHT === 'number' ? RENDER_HEIGHT : null;
  let cells = [];
  let groups = [];
  let pointerPresses = 0;

  function generate() {
    random = createRandom(seed);
    const padding = Math.min(width, height) * layout.padding;
    compositionWidth = Math.max(1, width - padding * 2);
    compositionHeight = Math.max(1, height - padding * 2);
    const composition = createComposition(compositionWidth, compositionHeight, layout.depth, layout.split);
    cells = composition.cells;
    groups = composition.groups;
    drawLeaves();
  }

  function drawLeaves() {
    ctx.clearRect(0, 0, width, height);
    ctx.fillStyle = palette[0];
    ctx.fillRect(0, 0, width, height);
    const padding = Math.min(width, height) * layout.padding;
    const animationWidth = width - padding * 2;
    const animationHeight = height - padding * 2;
    const shortSide = Math.min(animationWidth, animationHeight);
    const scaleX = animationWidth / compositionWidth;
    const scaleY = animationHeight / compositionHeight;
    ctx.save();
    ctx.beginPath();
    ctx.rect(padding, padding, animationWidth, animationHeight);
    ctx.clip();
    ctx.translate(padding, padding);
    const indexFontSize = shortSide * layout.font;
    const indexOffset = shortSide * layout.label;
    ctx.font = `${indexFontSize}px ui-monospace, SFMono-Regular, Menlo, monospace`;
    ctx.textBaseline = 'top';
    ctx.lineWidth = shortSide * layout.line;
    for (const [index, cell] of cells.entries()) {
      const baseY = ((((cell.y + cell.offset) % compositionHeight) + compositionHeight) % compositionHeight) * scaleY;
      const groupOffset = cell.group?.offset || 0;
      const x = ((((cell.x + groupOffset) % compositionWidth) + compositionWidth) % compositionWidth) * scaleX;
      const primaryCell = cell.color === palette[0];
      const edgeOffset = cell.mover
        ? cell.edgeMax * Math.tanh(cell.offset / cell.edgeMax) * scaleY
        : 0;
      const shrinkOffset = cell.mover
        ? cell.sizeOffset * scaleY
        : 0;
      const top = baseY
        + (cell.moveEdge === 'top' ? edgeOffset + shrinkOffset : 0);
      const bottom = baseY + cell.h * scaleY
        + (cell.moveEdge === 'bottom' ? edgeOffset - shrinkOffset : 0);
      ctx.globalAlpha = cell.alpha;
      ctx.strokeStyle = primaryCell ? palette[1] : palette[0];
      ctx.fillStyle = primaryCell ? palette[0] : palette[1];
      for (const offsetX of [0, -compositionWidth]) {
        for (const offsetY of [0, -compositionHeight]) {
          ctx.beginPath();
          ctx.moveTo(x + offsetX, top + offsetY);
          ctx.lineTo(x + cell.w * scaleX + offsetX, top + offsetY);
          ctx.lineTo(x + cell.w * scaleX + offsetX, bottom + offsetY);
          ctx.lineTo(x + offsetX, bottom + offsetY);
          ctx.closePath();
          ctx.fill();
          ctx.stroke();
        }
      }
      if (cell.w * cell.h >= compositionWidth * compositionHeight * layout.large) {
        ctx.fillStyle = primaryCell ? palette[1] : palette[0];
        ctx.fillText(String(index), x + indexOffset, top + indexOffset);
      }
      ctx.globalAlpha = 1;
    }
    ctx.restore();
    ctx.strokeStyle = palette[1];
    ctx.lineWidth = 1;
    ctx.strokeRect(padding, padding, animationWidth, animationHeight);
  }

  function startInitialMovement() {
    const movers = cells.filter(cell => cell.mover);
    let started = 0;
    for (const cell of movers) {
      if (started >= 5) break;
      if (started === 0 || chance(0.45)) {
        startDash(cell, true);
        started += 1;
      }
    }
  }

  const animator = createAnimator(() => cells, drawLeaves);
  canvas.addEventListener('pointerdown', () => {
    ensureAudio().then(playPressChirp);
  });
  canvas.addEventListener('pointerup', () => {
    ensureAudio();
    if (pointerPresses === 0) startInitialMovement();
    pointerPresses += 1;
    if (pointerPresses > 1) {
      seed += 1;
      generate();
      startInitialMovement();
    }
    animator.start();
  });

  function resize() {
    const dpr = Math.min(2, window.devicePixelRatio || 1);
    width = initialWidth ?? window.innerWidth;
    height = initialHeight ?? window.innerHeight;
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    if (!compositionWidth) generate();
    else drawLeaves();
    initialWidth = null;
    initialHeight = null;
  }

  window.addEventListener('resize', resize, { passive: true });
  window.addEventListener('keydown', event => {
    if (event.code !== 'Space') return;
    event.preventDefault();
    seed += 1;
    generate();
  });
  resize();
})();
