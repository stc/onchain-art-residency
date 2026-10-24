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
    const normalized = -Math.log(1 - Math.random() * (1 - Math.exp(-4))) / 4;
    return min + Math.floor(normalized * (max - min + 1));
}

const RULE_A_DOWN = curatedRule();
const RULE_B_DOWN = curatedRule();
const RULE_A_UP = curatedRule();
const RULE_B_UP = curatedRule();
const SPACING_DOWN = 3;
const SPACING_UP = 3;
const DOWN_CELL_SIZE = 1;
const UP_CELL_SIZE = 1;
const CELL_SIZE_GROWTH_INTERVAL = 10;
const RANDOM_INITIAL = true;
const STEP_INTERVAL_DOWN = randomInterval(2, 20);
const STEP_INTERVAL_UP = randomInterval(2, 20);
const MIN_STEP_DELAY_DOWN = 4;
const MAX_STEP_DELAY_DOWN = 5;
const MIN_STEP_DELAY_UP = 10;
const MAX_STEP_DELAY_UP = 11;
const MIN_RESTART_DELAY = 2000;
const MAX_RESTART_DELAY = 5000;

const canvas = document.getElementById("canvas");
const ctx = canvas.getContext("2d");

let grid = [];
let cols = 0;
let upwardState = [];
let downwardState = [];
let upwardRow = 0;
let downwardRow = 0;
let upwardTime = 0;
let downwardTime = 0;
let previousTime = 0;
let animationFrame;
let stepDelay_DOWN;
let stepDelay_UP;
let hasInitialGrid = false;
let restartAt = null;

function clampInt(value, min, max) {
    return Math.max(min, Math.min(max, Number.isFinite(value) ? Math.floor(value) : min));
}

function getRule(value) {
    return clampInt(value, 0, 255);
}

function getInterval(value) {
    return clampInt(value, 1, 1000000);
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

function randomStepDelay(min, max) {
    return min + Math.random() * (max - min);
}

function randomRestartDelay() {
    return randomStepDelay(MIN_RESTART_DELAY, MAX_RESTART_DELAY);
}

function getCellSize(step, baseSize) {
    return baseSize + Math.floor(step / CELL_SIZE_GROWTH_INTERVAL);
}

function setup() {
    cancelAnimationFrame(animationFrame);

    const pixelWidth = canvas.clientWidth;
    const pixelHeight = canvas.clientHeight;

    canvas.width = pixelWidth;
    canvas.height = pixelHeight;

    cols = Math.max(1, Math.floor(pixelWidth / DOWN_CELL_SIZE));
    hasInitialGrid = false;

    resetAnimation();
}

function applyRule(left, center, right, rule) {
    const index = (left << 2) | (center << 1) | right;
    return (rule >> index) & 1;
}

function evolve(state, step, width, ruleA, ruleB, spacing, interval) {
    const next = Array(width).fill(0);
    const a = getRule(ruleA);
    const b = getRule(ruleB);
    const increment = Math.floor(step / getInterval(interval));
    const sa = getSpacing(spacing) + increment;

    for (let x = 0; x < width; x++) {
        const left = state[(x - 1 + width) % width];
        const center = state[x];
        const right = state[(x + 1) % width];

        let rule;
        if (x % sa === 0) {
            rule = a;
        } else {
            rule = b;
        }
        next[x] = applyRule(left, center, right, rule);
    }
    return next;
}

function resetAnimation() {
    restartAt = null;
    stepDelay_DOWN = randomStepDelay(
        MIN_STEP_DELAY_DOWN,
        MAX_STEP_DELAY_DOWN,
    );
    stepDelay_UP = randomStepDelay(
        MIN_STEP_DELAY_UP,
        MAX_STEP_DELAY_UP,
    );

    grid = RANDOM_INITIAL
        ? randomState(cols)
        : Array(cols).fill(0);

    if (!RANDOM_INITIAL) grid[Math.floor(cols / 2)] = 1;

    const horizon = Math.floor(canvas.height / 2);

    if (!hasInitialGrid) {
        drawState(grid, horizon, DOWN_CELL_SIZE);

    let previewDownState = grid.slice();
    const previewDownRows = Math.floor(
        (canvas.height - horizon - DOWN_CELL_SIZE) / DOWN_CELL_SIZE
    );
    for (let row = 0; row < previewDownRows; row++) {
        previewDownState = evolve(
            previewDownState,
            row,
            cols,
            RULE_A_DOWN,
            RULE_B_DOWN,
            SPACING_DOWN,
            STEP_INTERVAL_DOWN,
        );
            drawState(
                previewDownState,
                horizon + (row + 1) * DOWN_CELL_SIZE,
                getCellSize(row + 1, DOWN_CELL_SIZE),
        );
    }

        let previewUpState = grid.slice();
        const previewUpRows = Math.floor(horizon / UP_CELL_SIZE);
        for (let row = 0; row < previewUpRows; row++) {
            previewUpState = evolve(
                previewUpState,
                row,
                cols,
                RULE_A_UP,
                RULE_B_UP,
                SPACING_UP,
                STEP_INTERVAL_UP,
            );
            drawState(
                previewUpState,
                horizon - (row + 1) * UP_CELL_SIZE,
                getCellSize(row + 1, UP_CELL_SIZE),
            );
        }

        hasInitialGrid = true;
    }

    // Start the animated evolution from a new line over the completed preview.
    grid = RANDOM_INITIAL
        ? randomState(cols)
        : Array(cols).fill(0);
    if (!RANDOM_INITIAL) grid[Math.floor(cols / 2)] = 1;

    downwardState = grid.slice();
    upwardState = grid.slice();
    upwardRow = 0;
    downwardRow = 0;
    upwardTime = 0;
    downwardTime = 0;

    drawState(grid, horizon, DOWN_CELL_SIZE, true);
    previousTime = performance.now();
    animationFrame = requestAnimationFrame(animate);
}

function animate(time) {
    const elapsed = time - previousTime;
    previousTime = time;
    upwardTime += elapsed;
    downwardTime += elapsed;

    const horizon = Math.floor(canvas.height / 2);
    const upwardRows = Math.floor(horizon / UP_CELL_SIZE);
    const downwardRows = Math.floor(
        (canvas.height - horizon - DOWN_CELL_SIZE) / DOWN_CELL_SIZE
    );

    if (upwardRow < upwardRows && upwardTime >= stepDelay_UP) {
        upwardTime = 0;
        upwardState = evolve(
            upwardState,
            upwardRow,
            cols,
            RULE_A_UP,
            RULE_B_UP,
            SPACING_UP,
            STEP_INTERVAL_UP,
        );
        upwardRow++;
        drawState(
            upwardState,
            horizon - upwardRow * UP_CELL_SIZE,
            getCellSize(upwardRow, UP_CELL_SIZE),
            true,
        );
    }

    if (downwardRow < downwardRows && downwardTime >= stepDelay_DOWN) {
        downwardTime = 0;
        downwardState = evolve(
            downwardState,
            downwardRow,
            cols,
            RULE_A_DOWN,
            RULE_B_DOWN,
            SPACING_DOWN,
            STEP_INTERVAL_DOWN,
        );
        downwardRow++;
        drawState(
            downwardState,
            horizon + downwardRow * DOWN_CELL_SIZE,
            getCellSize(downwardRow, DOWN_CELL_SIZE),
            true,
        );
    }

    if (upwardRow >= upwardRows && downwardRow >= downwardRows) {
        if (restartAt === null) {
            restartAt = time + randomRestartDelay();
        }

        if (time >= restartAt) {
            resetAnimation();
            return;
        }
    } else {
        restartAt = null;
    }

    if (restartAt !== null) {
        animationFrame = requestAnimationFrame(animate);
        return;
    }

    animationFrame = requestAnimationFrame(animate);
}

function drawState(state, pixelY, cellSize, overwrite = false) {
    if (overwrite) {
        ctx.fillStyle = "#000";
        ctx.fillRect(0, pixelY, state.length * cellSize, cellSize);
    }

    ctx.fillStyle = "#fff";

    for (let x = 0; x < state.length; x++) {
        if (state[x]) {
            ctx.fillRect(x * cellSize, pixelY, cellSize, cellSize);
        }
    }
}

window.addEventListener("resize", setup);
setup();
