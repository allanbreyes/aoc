from collections import deque
from collections.abc import Callable, Iterable
from itertools import combinations, product
from typing import NamedTuple, TypeVar
import heapq
import math

DIRS = (-1, 1j, 1, -1j)
WALL = "#"
Region = dict[complex, str]

T = TypeVar("T")


class Route(NamedTuple):
    start: complex
    goal: complex
    length: int


class Robot(NamedTuple):
    start: int
    goal: int
    moves: list[list[int]]


class Solution:
    key = "10"

    def __init__(self, input: str):
        self.input = input

    def part_one(self) -> int:
        return math.prod(
            sum(route.length for route in self.routes(region))
            for region in self.parse()
        )

    def part_two(self) -> int:
        return math.prod(
            self.shortest_broadcast(self.routes(region), region)
            for region in self.parse()
        )

    def find(self, tile: str, region: Region) -> list[complex]:
        return [p for p, t in region.items() if t == tile]

    def routes(self, region: Region) -> list[Route]:
        free = self.find("S", region)
        matches = []
        for robot in self.find("@", region):
            dist = self.flood(robot, region)
            reachable = [s for s in free if s in dist]
            if not reachable:
                raise ValueError("no route")
            shelter = min(reachable, key=lambda s: dist[s])
            free.remove(shelter)
            matches.append(Route(robot, shelter, dist[shelter]))
        return matches

    def bfs(self, start: T, step: Callable[[T], Iterable[T]]) -> dict[T, int]:
        dist: dict[T, int] = {start: 0}
        queue = deque([start])
        while queue:
            p = queue.popleft()
            for np in step(p):
                if np not in dist:
                    dist[np] = dist[p] + 1
                    queue.append(np)
        return dist

    def flood(self, start: complex, region: Region) -> dict[complex, int]:
        return self.bfs(
            start, lambda p: (p + d for d in DIRS if region.get(p + d, WALL) != WALL)
        )

    def compile(self, route: Route, region: Region) -> Robot:
        cells = list(self.flood(route.start, region))
        index = {p: i for i, p in enumerate(cells)}
        moves = [[index.get(p + d, i) for i, p in enumerate(cells)] for d in DIRS]
        return Robot(index[route.start], index[route.goal], moves)

    def predecessors(self, moves: list[list[int]]) -> list[list[list[int]]]:
        before: list[list[list[int]]] = [[[] for _ in table] for table in moves]
        for d, table in enumerate(moves):
            for i, j in enumerate(table):
                before[d][j].append(i)
        return before

    def pair_distances(
        self,
        a: Robot,
        b: Robot,
        preds_a: list[list[list[int]]],
        preds_b: list[list[list[int]]],
    ) -> tuple[list[float], int]:
        back = list(zip(preds_a, preds_b))
        dist = self.bfs(
            (a.goal, b.goal),
            lambda s: (pair for pa, pb in back for pair in product(pa[s[0]], pb[s[1]])),
        )
        width = len(b.moves[0])
        flat: list[float] = [math.inf] * (len(a.moves[0]) * width)
        for (i, j), steps in dist.items():
            flat[i * width + j] = steps
        return flat, width

    def shortest_broadcast(self, routes: list[Route], region: Region) -> int:
        robots = [self.compile(route, region) for route in routes]
        start = tuple(r.start for r in robots)
        goal = tuple(r.goal for r in robots)
        moves = list(zip(*(r.moves for r in robots)))
        preds = [self.predecessors(r.moves) for r in robots]
        pairs = list(combinations(range(len(robots)), 2)) or [(0, 0)]
        tables = [
            (i, j, *self.pair_distances(robots[i], robots[j], preds[i], preds[j]))
            for i, j in pairs
        ]

        def heuristic(state: tuple[int, ...]) -> float:
            return max(
                dist[state[i] * width + state[j]] for i, j, dist, width in tables
            )

        best: dict[tuple[int, ...], int] = {start: 0}
        heap: list[tuple[float, int, tuple[int, ...]]] = [(heuristic(start), 0, start)]
        while heap:
            f, g, state = heapq.heappop(heap)
            if f == math.inf:
                raise ValueError("no broadcast reaches every goal")
            if state == goal:
                return g
            if g > best[state]:
                continue
            for move in moves:
                np = tuple(table[cell] for table, cell in zip(move, state))
                if g + 1 < best.get(np, math.inf):
                    f = g + 1 + heuristic(np)
                    if f < math.inf:
                        best[np] = g + 1
                        heapq.heappush(heap, (f, g + 1, np))
        raise ValueError("no broadcast reaches every goal")

    def parse(self) -> list[Region]:
        return [
            {
                complex(i, j): tile
                for i, row in enumerate(block.splitlines())
                for j, tile in enumerate(row)
            }
            for block in self.input.split("\n\n")
        ]


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
