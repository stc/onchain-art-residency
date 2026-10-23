const canvas = document.getElementById("canvas");
const ctx = canvas.getContext("2d");

const ruleA = document.getElementById("ruleA");
const ruleB = document.getElementById("ruleB");
const ruleC = document.getElementById("ruleC");

const spacingA = document.getElementById("spacingA");
const spacingB = document.getElementById("spacingB");
const stepInterval = document.getElementById("stepInterval");
const cellSize = document.getElementById("cellSize");

const info = document.getElementById("info");

let grid = [];
let cols = 0;
let rows = 0;
let panelBoundaries = [0, 0, 0, 0];
let randomInitial = false;
let animationTimer = null;
let animationPanels = [];
let animationStep = 0;
let animationTime = 0;

const STOP_DURATION = 0.4;
const RESTART_DURATION = 0.02;
const MIN_PAUSE_DURATION = 1;
const MAX_PAUSE_DURATION = 10;
const MIN_ANIMATION_DURATION = 1;
const MAX_ANIMATION_DURATION = 3;
const MIN_RANDOM_RESTART_MOVEMENTS = 10;
const MAX_RANDOM_RESTART_MOVEMENTS = 200;
const BASE_SPEED = 16;
const SPEED_INCREMENT = 50;

const filteredRules = new Set([
    0, 8, 32, 40, 64, 72, 96, 104,
    128, 136, 160, 168, 192, 200, 224, 232
]);

function randomRule() {
    let rule;

    do {
        rule = Math.floor(Math.random() * 256);
    } while (filteredRules.has(rule));

    return rule;
}

function clampInt(input, min, max) {
    const value = Math.floor(Number(input.value));

    return Math.max(
        min,
        Math.min(max, Number.isFinite(value) ? value : min)
    );
}

function getRule(input) {
    return clampInt(input, 0, 255);
}

function getSpacing(input) {
    return clampInt(input, 1, 1000000);
}

function getInterval() {
    return clampInt(stepInterval, 1, 1000000);
}

function randomState(width) {
    return Array.from(
        { length: width },
        () => Math.random() < 0.5 ? 1 : 0
    );
}

function stopAnimation() {
    if (animationTimer !== null) {
        clearInterval(animationTimer);
        animationTimer = null;
    }

    animationTime = 0;

    document.getElementById("animate").textContent = "Animate";
}

function setup() {
    stopAnimation();

    const size = Number(cellSize.value);

    cols = Math.max(1, Math.floor(canvas.clientWidth / size));
    rows = Math.max(1, Math.floor(650 / size));
    setupPanelBounds();

    canvas.width = cols;
    canvas.height = rows;

    if (randomInitial) {
        grid = Array.from(
            { length: cols },
            () => Math.random() < 0.5 ? 1 : 0
        );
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

function evolve(state, step, width = cols) {
    const next = Array(width).fill(0);

    const a = getRule(ruleA);
    const b = getRule(ruleB);
    const c = getRule(ruleC);

    const interval = getInterval();

    // Increase spacing once per interval generations.
    const increment = Math.floor(step / interval);

    const sa = getSpacing(spacingA) + increment;
    const sb = getSpacing(spacingB) + increment;

    for (let x = 0; x < width; x++) {
        const left = state[(x - 1 + width) % width];
        const center = state[x];
        const right = state[(x + 1) % width];

        let rule;

        // Rule A has priority at overlapping positions.
        if (x % sa === 0) {
            rule = a;
        } else if (x % sb === 0) {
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
    const baseA = getSpacing(spacingA);
    const baseB = getSpacing(spacingB);

    for (let y = 0; y < rows; y++) {
        // Draw current generation.
        for (let x = 0; x < cols; x++) {
            if (state[x]) {
                ctx.fillStyle = "#fff";
                ctx.fillRect(x, y, 1, 1);
            }
        }

        // Evolve into the next generation.
        state = evolve(state, y);
    }

    const finalIncrement = Math.floor((rows - 1) / interval);

    info.textContent =
        `RULES: ${getRule(ruleA)} / ${getRule(ruleB)} / ${getRule(ruleC)} | ` +
        `SPACING A: ${baseA} → ${baseA + finalIncrement} | ` +
        `SPACING B: ${baseB} → ${baseB + finalIncrement} | ` +
        `STEP INTERVAL: ${interval} | ` +
        `INITIAL: ${randomInitial ? "RANDOM" : "SINGLE CELL"}`;
}

function getPanelBounds(panel) {
    const start = panelBoundaries[panel];
    const end = panelBoundaries[panel + 1];

    return { start, width: end - start };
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

            if (panelState.movements >= panelState.restartAfter) {
                panelState.state = randomState(width);
                panelState.movements = 0;
                panelState.restartAfter = MIN_RANDOM_RESTART_MOVEMENTS +
                    Math.floor(
                        Math.random() *
                        (MAX_RANDOM_RESTART_MOVEMENTS -
                            MIN_RANDOM_RESTART_MOVEMENTS + 1)
                    );
            }
        }
    }
}

document.getElementById("animate").onclick = () => {
    if (animationTimer !== null) {
        stopAnimation();
        return;
    }

    // Continue from the generation immediately after the currently drawn scene.
    let state = grid.slice();
    for (let y = 0; y < rows; y++) {
        state = evolve(state, y);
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
            restartAfter: MIN_RANDOM_RESTART_MOVEMENTS +
                Math.floor(
                    Math.random() *
                    (MAX_RANDOM_RESTART_MOVEMENTS -
                        MIN_RANDOM_RESTART_MOVEMENTS + 1)
                ),
            // Different base speeds make the three panels visibly distinct.
            speed: BASE_SPEED + panel * SPEED_INCREMENT,
            cycleInterval: MIN_ANIMATION_DURATION +
                Math.random() *
                (MAX_ANIMATION_DURATION - MIN_ANIMATION_DURATION),
            cycleOffset: Math.random() * 5,
            pauseDuration: MIN_PAUSE_DURATION +
                Math.random() * (MAX_PAUSE_DURATION - MIN_PAUSE_DURATION)
        };
    });

    animationTimer = setInterval(drawAnimatedRow, 50);
    document.getElementById("animate").textContent = "Stop";
};

document.getElementById("randomRules").onclick = () => {
    ruleA.value = randomRule();
    ruleB.value = randomRule();
    ruleC.value = randomRule();

    draw();
};

document.getElementById("randomize").onclick = () => {
    randomInitial = true;

    grid = Array.from(
        { length: cols },
        () => Math.random() < 0.5 ? 1 : 0
    );

    draw();
};

document.getElementById("reset").onclick = () => {
    randomInitial = false;
    setup();
};

[ruleA, ruleB, ruleC].forEach(input => {
    input.addEventListener("change", () => {
        input.value = getRule(input);
        draw();
    });
});

[spacingA, spacingB].forEach(input => {
    input.addEventListener("change", () => {
        input.value = getSpacing(input);
        draw();
    });
});

stepInterval.addEventListener("change", () => {
    stepInterval.value = getInterval();
    draw();
});

cellSize.addEventListener("input", setup);

window.addEventListener("resize", setup);

setup();
