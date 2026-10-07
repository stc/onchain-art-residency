const source = `
                    . . . . . . .
              >>>>>>>>>>>>>       *
                         /
                        /
                       /
              *       /
              |      /
              |     /
              |    /
@------------/-----/
             \\
              \\
               <<<<<<<<<<<
                    . . . . . *
`;

const grid = source
    .trim()
    .split("\n")
    .map(row => [...row]);

const H = grid.length;
const W = Math.max(...grid.map(row => row.length));

function get(x, y) {
    if (y < 0 || y >= H) return " ";
    if (x < 0 || x >= grid[y].length) return " ";
    return grid[y][x];
}

function findOrigin() {
    for (let y = 0; y < H; y++) {
        for (let x = 0; x < grid[y].length; x++) {
            if (grid[y][x] === "@") {
                return { x, y };
            }
        }
    }

    throw new Error("No origin @ found");
}

function interpret() {
    const origin = findOrigin();

    let x = origin.x;
    let y = origin.y;

    let dx = 1;
    let dy = 0;

    let time = 0;

    const path = [];
    const events = [];

    const visited = new Set();

    for (let step = 0; step < 10000; step++) {

        const key = `${x},${y}`;

        if (visited.has(key)) {
            break;
        }

        visited.add(key);

        const glyph = get(x, y);

        if (glyph === " ") {
            break;
        }

        path.push({
            x,
            y,
            glyph,
            time
        });

        // Direction
        if (glyph === ">") {
            dx = 1;
            dy = 0;
        }

        if (glyph === "<") {
            dx = -1;
            dy = 0;
        }

        if (glyph === "^") {
            dx = 0;
            dy = -1;
        }

        if (glyph === "v") {
            dx = 0;
            dy = 1;
        }

        // Right turn
        if (glyph === "/") {
            [dx, dy] = [-dy, dx];
        }

        // Left turn
        if (glyph === "\\") {
            [dx, dy] = [dy, -dx];
        }

        // Time
        if (glyph === ".") {
            time++;
        }

        // Event
        if (glyph === "*") {
            events.push({
                type: "emit",
                x,
                y,
                time
            });
        }

        x += dx;
        y += dy;
    }

    return {
        path,
        events,
        duration: time
    };
}

const program = interpret();

console.log("PATH");
console.table(program.path);

console.log("EVENTS");
console.table(program.events);

console.log("DURATION");
console.log(program.duration);