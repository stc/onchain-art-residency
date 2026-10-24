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
const RULE_D = curatedRule();
const RULE_E = curatedRule();
const SPACING_A = 2;
const UP_SPACING = 3;
const STEP_INTERVAL = randomInterval(2, 20);
const DOWN_CELL_SIZE = 1;
const UP_CELL_SIZE = 1;
const RANDOM_INITIAL = false;

const canvas = document.getElementById("canvas");
const ctx = canvas.getContext("2d");

let grid = [];
let cols = 0;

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

function setup() {
    const pixelWidth = canvas.clientWidth;
    const pixelHeight = canvas.clientHeight;

    canvas.width = pixelWidth;
    canvas.height = pixelHeight;

    cols = Math.max(1, Math.floor(pixelWidth / DOWN_CELL_SIZE));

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

function evolve(state, step, width, ruleA, ruleB, spacing) {
    const next = Array(width).fill(0);

    const a = getRule(ruleA);
    const b = getRule(ruleB);

    const interval = getInterval();

    const increment = Math.floor(step / interval);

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

function draw() {
    ctx.fillStyle = "#000";
    ctx.fillRect(0, 0, canvas.width, canvas.height);

    const horizon = Math.floor(canvas.height / 2);

    let downwardState = grid.slice();
    const downwardRows = Math.floor(
        (canvas.height - horizon) / DOWN_CELL_SIZE
    );
    for (let row = 0; row < downwardRows; row++) {
        drawState(
            downwardState,
            horizon + row * DOWN_CELL_SIZE,
            DOWN_CELL_SIZE,
        );
        downwardState = evolve(
            downwardState,
            row,
            cols,
            RULE_A,
            RULE_B,
            SPACING_A,
        );
    }

    const upwardCols = Math.max(1, Math.floor(canvas.width / UP_CELL_SIZE));
    const upwardRows = Math.floor(horizon / UP_CELL_SIZE);
    let upwardState = RANDOM_INITIAL
        ? randomState(upwardCols)
        : Array(upwardCols).fill(0);
    if (!RANDOM_INITIAL) upwardState[Math.floor(upwardCols / 2)] = 1;

    for (let row = 0; row < upwardRows; row++) {
        drawState(
            upwardState,
            horizon - (row + 1) * UP_CELL_SIZE,
            UP_CELL_SIZE,
        );
        upwardState = evolve(
            upwardState,
            row,
            upwardCols,
            RULE_D,
            RULE_E,
            UP_SPACING,
        );
    }
}

function drawState(state, pixelY, cellSize) {
    ctx.fillStyle = "#fff";

    for (let x = 0; x < state.length; x++) {
        if (state[x]) {
            ctx.fillRect(x * cellSize, pixelY, cellSize, cellSize);
        }
    }
}

setup();
