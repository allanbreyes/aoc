Grid = dict[complex, frozenset[complex]]

N, E, S, W = -1, 1j, 1, -1j
ALL = frozenset({N, E, S, W})
NOTHING: frozenset[complex] = frozenset()

PIPES = {
    "|": (frozenset({N, S}), 2),
    "-": (frozenset({E, W}), 3),
    "F": (frozenset({E, S}), 5),
    "7": (frozenset({S, W}), 7),
    "L": (frozenset({N, E}), 11),
    "J": (frozenset({N, W}), 13),
}
TRACES = {tile: dirs for tile, (dirs, _) in PIPES.items()}
COSTS = {dirs: cost for dirs, cost in PIPES.values()}
TILES = {"#": NOTHING, ".": ALL, **TRACES}


class Solution:
    key = "09"

    def __init__(self, input: str):
        self.input = input

    def part_one(self) -> int:
        return self.score(self.deduce(self.parse()))

    def part_two(self) -> int:
        return self.score(self.deduce(self.parse(), loop=True))

    def walk(self, grid: Grid, p: complex, d: complex) -> complex:
        prev, curr = p, p + d
        while len(grid.get(curr, NOTHING)) == 2:
            (step,) = grid[curr] - {prev - curr}
            prev, curr = curr, curr + step
        return curr

    def candidates(self, grid: Grid, p: complex, loop: bool) -> frozenset[complex]:
        dirs = {d for d in grid[p] if -d in grid.get(p + d, NOTHING)}
        forced = {d for d in dirs if len(grid[p + d]) == 2}

        if len(forced) == 2:
            return frozenset(forced)
        if loop and len(forced) == 1 and len(dirs) > 2:
            (d,) = forced
            dirs.discard(self.walk(grid, p, d) - p)
        return frozenset(dirs)

    def deduce(self, grid: Grid, loop: bool = False) -> Grid:
        changed = True
        while changed:
            changed = False
            for p, dirs in grid.items():
                if len(dirs) <= 2:
                    continue
                new = self.candidates(grid, p, loop)
                if new != dirs:
                    grid[p] = new
                    changed = True
        return grid

    def score(self, grid: Grid) -> int:
        return sum(
            COSTS.get(dirs, 0) * (1 + int(p.real) + 1000 * int(p.imag))
            for p, dirs in grid.items()
        )

    def parse(self) -> Grid:
        return {
            complex(i, j): TILES[tile]
            for i, row in enumerate(self.input.splitlines())
            for j, tile in enumerate(row)
        }

    def draw(self, grid: Grid) -> None:
        rows = int(max(p.real for p in grid)) + 1
        cols = int(max(p.imag for p in grid)) + 1
        lookup = {dirs: tile for tile, dirs in TILES.items()}
        for i in range(rows):
            print("".join(lookup.get(grid[complex(i, j)], ".") for j in range(cols)))


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
