/*const CURATED_RULES = [
    1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 18, 19, 20, 21,
    22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 33, 34, 35, 37, 38, 39, 41,
    42, 43, 45, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62,
    63, 65, 67, 70, 71, 73, 75, 76, 77, 78, 79, 82, 83, 84, 85, 86, 87,
    89, 90, 91, 92, 93, 94, 95, 97, 102, 103, 105, 107, 109, 110, 111,
    122, 123, 124, 125, 126, 129, 131, 137, 146, 147, 151, 153, 161, 165,
    169, 173, 181, 182, 184, 193, 195, 210, 213, 225, 226, 229
];*/

const CURATED_RULES = [
    1, 2, 3, 5, 6, 7, 9, 10, 11, 13, 14, 15, 16, 17, 19, 20, 21,
    23, 24, 25, 26, 27, 28, 29, 31, 33, 34, 35, 37, 38, 39, 41,
    42, 43, 45, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 61, 62,
    63, 65, 67, 70, 71, 73, 75, 76, 77, 78, 79, 82, 83, 84, 85, 86, 87,
    89, 91, 92, 93, 94, 95, 97, 103, 105, 107, 109, 110, 111,
    123, 124, 125, 131, 137, 147, 151, 153, 165,
    169, 173, 181, 182, 184, 210, 213, 225, 226, 229
];

function curatedRule() {
    return CURATED_RULES[Math.floor(Math.random() * CURATED_RULES.length)];
}

function randomInterval(min, max) {
    const normalized = -Math.log(
        1 - Math.random() * (1 - Math.exp(-4))
    ) / 4;

    return min + Math.floor(normalized * (max - min + 1));
}

const RULE_A = curatedRule();
const RULE_B = curatedRule();
const RULE_C = curatedRule();
const SPACING_A = 2;
const SPACING_B = 6;
const STEP_INTERVAL = randomInterval(2, 20);
const CELL_SIZE = 1;
const RANDOM_INITIAL = true;

const canvas = document.getElementById("canvas");
const ctx = canvas.getContext("2d");

let grid = [];
let cols = 0;
let rows = 0;
let panelBoundaries = [0, 0, 0, 0];
let animationTimer = null;
let animationPanels = [];
let animationStep = 0;
let animationTime = 0;
let panelsWereStopped = false;
let audioContext;

const STOP_DURATION = 0.4;
const RESTART_DURATION = 0.02;
const MIN_PAUSE_DURATION = 3;
const MAX_PAUSE_DURATION = 15;
const MIN_ANIMATION_DURATION = 0.6;
const MAX_ANIMATION_DURATION = 2;
const MIN_RANDOM_RESTART_MOVEMENTS = 500;
const MAX_RANDOM_RESTART_MOVEMENTS = 2000;
const BASE_SPEED = 16;
const SPEED_INCREMENT = 50;

function enableAudio() {
    audioContext ||= new AudioContext();
    audioContext.resume();
}

function playTone(panelIndex) {
    if (!audioContext || audioContext.state !== "running") return;

    const now = audioContext.currentTime;
    const oscillator = audioContext.createOscillator();
    const gain = audioContext.createGain();
    oscillator.type = "sine";
    oscillator.frequency.value = 4800 + (panelIndex % 8) * 1300;
    gain.gain.setValueAtTime(0.012 + (panelIndex % 8) * 0.004, now);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.025);
    oscillator.connect(gain);
    gain.connect(audioContext.destination);
    oscillator.start(now);
    oscillator.stop(now + 0.025);
}

window.addEventListener("pointerdown", enableAudio, { once: true });

function clampInt(value, min, max) {
    return Math.max(min, Math.min(max, Number.isFinite(value) ? Math.floor(value) : min));
}

function getRule(value) {
    return clampInt(value, 0, 255);
}

function getInterval() {
    return clampInt(STEP_INTERVAL, 1, 1000000);
}

function getSpacing(value) {
    return clampInt(value, 1, 1000000);
}

function randomState(width) {
    return Array.from(
        { length: width },
        () => Math.random() < 0.5 ? 1 : 0
    );
}

function addRandomLivingCells(state) {
    if (state.length === 0) return;

    const cellCount = Math.min(
        state.length,
        1 + Math.floor(Math.random() * 10)
    );
    const cells = new Set();

    while (cells.size < cellCount) {
        cells.add(Math.floor(Math.random() * state.length));
    }

    cells.forEach(index => {
        state[index] = 1;
    });
}

function randomRestartAfter() {
    return MIN_RANDOM_RESTART_MOVEMENTS + Math.floor(
        Math.random() *
        (MAX_RANDOM_RESTART_MOVEMENTS - MIN_RANDOM_RESTART_MOVEMENTS + 1)
    );
}

function stopAnimation() {
    if (animationTimer !== null) {
        clearInterval(animationTimer);
        animationTimer = null;
    }

    animationTime = 0;

}

function setup() {
    stopAnimation();

    const size = CELL_SIZE;

    cols = Math.max(1, Math.floor(canvas.clientWidth / size));
    rows = Math.max(1, Math.floor(canvas.clientHeight / size));
    setupPanelBounds();

    canvas.width = cols;
    canvas.height = rows;

    if (RANDOM_INITIAL) {
        grid = randomState(cols);
    } else {
        grid = Array(cols).fill(0);
        grid[Math.floor(cols / 2)] = 1;
    }

    draw();
}

function applyRule(left, center, right, rule) {
    const index = (left << 2) | (center << 1) | right;
    return (rule >> index) & 1;
}

function evolve(state, step, width = cols, usePanelOffsets = false) {
    const next = Array(width).fill(0);

    const a = getRule(RULE_A);
    const b = getRule(RULE_B);
    const c = getRule(RULE_C);

    const interval = getInterval();

    const increment = Math.floor(step / interval);

    const sa = getSpacing(SPACING_A) + increment;
    const sb = getSpacing(SPACING_B) + increment;

    for (let x = 0; x < width; x++) {
        const left = state[(x - 1 + width) % width];
        const center = state[x];
        const right = state[(x + 1) % width];

        let rule;

        const panelStart = usePanelOffsets ? getPanelStart(x) : 0;
        const panelX = x - panelStart;

        if (panelX % sa === 0) {
            rule = a;
        } else if (panelX % sb === 0) {
            rule = b;
        } else {
            rule = c;
        }

        next[x] = applyRule(left, center, right, rule);
    }

    return next;
}

function draw() {
    stopAnimation();

    ctx.fillStyle = "#000";
    ctx.fillRect(0, 0, cols, rows);

    let state = grid.slice();

    const interval = getInterval();
    const baseA = getSpacing(SPACING_A);
    const baseB = getSpacing(SPACING_B);

    for (let y = 0; y < rows; y++) {
        for (let x = 0; x < cols; x++) {
            if (state[x]) {
                ctx.fillStyle = "#fff";
                ctx.fillRect(x, y, 1, 1);
            }
        }

        state = evolve(state, y, cols, true);
    }

    const finalIncrement = Math.floor((rows - 1) / interval);

}

function getPanelBounds(panel) {
    const start = panelBoundaries[panel];
    const end = panelBoundaries[panel + 1];

    return { start, width: end - start };
}

function getPanelStart(x) {
    for (let panel = 0; panel < panelBoundaries.length - 1; panel++) {
        if (x < panelBoundaries[panel + 1]) {
            return panelBoundaries[panel];
        }
    }

    return 0;
}

function setupPanelBounds() {
    if (cols < 3) {
        panelBoundaries = [0, Math.floor(cols / 3), Math.floor(2 * cols / 3), cols];
        return;
    }

    const minimumWidth = Math.max(1, Math.floor(cols * 0.1));
    const firstCut = minimumWidth + Math.floor(
        Math.random() * (cols - minimumWidth * 3 + 1)
    );
    const secondCut = firstCut + minimumWidth + Math.floor(
        Math.random() * (cols - firstCut - minimumWidth * 2 + 1)
    );

    panelBoundaries = [0, firstCut, secondCut, cols];
}

function drawAnimatedRow() {
    const elapsed = 0.05;
    animationTime += elapsed;
    let allPanelsStopped = true;

    for (let panel = 0; panel < 3; panel++) {
        const panelState = animationPanels[panel];
        const cycleLength =
            panelState.cycleInterval +
            STOP_DURATION +
            panelState.pauseDuration +
            RESTART_DURATION;
        const cycleTime =
            (animationTime + panelState.cycleOffset) % cycleLength;
        let speed = panelState.speed;

        if (cycleTime >= panelState.cycleInterval) {
            const stopTime = cycleTime - panelState.cycleInterval;

            if (stopTime < STOP_DURATION) {
                speed *= 1 - stopTime / STOP_DURATION;
            } else if (stopTime < STOP_DURATION + panelState.pauseDuration) {
                speed = 0;
            } else {
                const restartTime =
                    stopTime - STOP_DURATION - panelState.pauseDuration;
                speed *= Math.min(1, restartTime / RESTART_DURATION);
            }
        }

        if (speed > 0) {
            allPanelsStopped = false;
        }

        panelState.progress += speed * elapsed;

        const { start, width } = getPanelBounds(panel);

        while (panelState.progress >= 1) {
            panelState.progress--;

            ctx.drawImage(canvas, start, 0, width, rows, start, -1, width, rows);

            ctx.fillStyle = "#000";
            ctx.fillRect(start, rows - 1, width, 1);

            for (let x = 0; x < width; x++) {
                if (panelState.state[x]) {
                    ctx.fillStyle = "#fff";
                    ctx.fillRect(start + x, rows - 1, 1, 1);
                }
            }

            panelState.state = evolve(panelState.state, panelState.step, width);
            panelState.step++;
            panelState.movements++;
            playTone(panel);

            if (panelState.movements >= panelState.restartAfter) {
                addRandomLivingCells(panelState.state);
                panelState.step = 0;
                panelState.movements = 0;
                panelState.restartAfter = randomRestartAfter();
            }
        }
    }

    if (allPanelsStopped && !panelsWereStopped && Math.random() < 0.35) {
        setupPanelBounds();
        stopAnimation();
        startAnimation();
    }

    panelsWereStopped = allPanelsStopped;
}

function startAnimation() {
    let state = grid.slice();
    for (let y = 0; y < rows; y++) {
        state = evolve(state, y, cols, true);
    }

    animationStep = rows;
    animationTime = 0;
    animationPanels = [0, 1, 2].map(panel => {
        const { start, width } = getPanelBounds(panel);

        return {
            state: state.slice(start, start + width),
            step: animationStep,
            progress: 0,
            movements: 0,
            restartAfter: randomRestartAfter(),
            speed: BASE_SPEED + Math.random() * SPEED_INCREMENT,
            cycleInterval: MIN_ANIMATION_DURATION +
                Math.random() *
                (MAX_ANIMATION_DURATION - MIN_ANIMATION_DURATION),
            cycleOffset: Math.random() * 5,
            pauseDuration: MIN_PAUSE_DURATION +
                Math.random() * (MAX_PAUSE_DURATION - MIN_PAUSE_DURATION)
        };
    });

    animationTimer = setInterval(drawAnimatedRow, 50);
}

function setupAndAnimate() {
    setup();
    startAnimation();
}

window.addEventListener("resize", setupAndAnimate);

setupAndAnimate();
