from collections.abc import Callable, Iterable
from typing import TypeVar

Grid = dict[complex, str]
GridDict = dict[str, Grid]
Links = dict[tuple[complex, complex], int]
LinksDict = dict[str, Links]

N, E, S, W = -1, 1j, 1, -1j
SIDES = (N, E, S, W)

T = TypeVar("T")


class Solution:
    key = "12"

    def __init__(self, input: str):
        self.input = input

    def part_one(self) -> int:
        templates, shapes = self.parse()
        links: LinksDict = {
            name: self.mundane_links(layout) for name, layout in shapes.items()
        }
        for _ in range(8):
            links = {
                name: self.recursive_links(template, links)
                for name, template in templates.items()
            }

        workshop = templates["T"]
        n = int(max(p.real for p in workshop)) + 1
        starts = [(self.edge(n, W, y), W) for y in range(n)]
        best = self.shortest_paths(workshop, links, starts)
        last = n - 1
        return min(
            cost for (pos, side), cost in best.items() if pos.imag == last and side == E
        )

    def part_two(self) -> str:
        return "⭐"

    def edge(self, n: int, side: complex, offset: int) -> complex:
        fixed = n - 1 if side in (S, E) else 0
        return fixed + offset * 1j if side in (N, S) else offset + fixed * 1j

    def link_table(
        self, doors: dict[complex, T], reach: Callable[[T], dict[T, int]]
    ) -> Links:
        return {
            (from_side, to_side): dist[end]
            for from_side, start in doors.items()
            for dist in [reach(start)]
            for to_side, end in doors.items()
            if to_side != from_side and end in dist
        }

    def dijkstra(
        self, starts: Iterable[T], neighbors: Callable[[T], Iterable[tuple[T, int]]]
    ) -> dict[T, int]:
        dist = {start: 0 for start in starts}
        frontier = dict(dist)
        while frontier:
            state = min(frontier, key=lambda s: frontier[s])
            cost = frontier.pop(state)
            for next_state, weight in neighbors(state):
                new_cost = cost + weight
                if new_cost < dist.get(next_state, new_cost + 1):
                    dist[next_state] = new_cost
                    frontier[next_state] = new_cost
        return dist

    def mundane_links(self, layout: Grid) -> Links:
        def neighbors(pos: complex) -> Iterable[tuple[complex, int]]:
            for d in SIDES:
                if layout.get(pos + d) == ".":
                    yield pos + d, 1

        n = int(max(p.real for p in layout)) + 1
        doors = {
            side: next(
                pos for k in range(n) if layout[(pos := self.edge(n, side, k))] == "."
            )
            for side in SIDES
        }

        return self.link_table(doors, lambda start: self.dijkstra([start], neighbors))

    def recursive_links(self, template: Grid, links: LinksDict) -> Links:
        n = int(max(p.real for p in template)) + 1
        mid = n // 2
        doors = {side: (self.edge(n, side, mid), side) for side in SIDES}
        return self.link_table(
            doors, lambda start: self.shortest_paths(template, links, [start])
        )

    def shortest_paths(
        self, template: Grid, links: LinksDict, starts: list[tuple[complex, complex]]
    ) -> dict[tuple[complex, complex], int]:
        def neighbors(
            state: tuple[complex, complex],
        ) -> Iterable[tuple[tuple[complex, complex], int]]:
            pos, side = state
            for (from_side, to_side), dist in links[template[pos]].items():
                if from_side == side:
                    yield (pos, to_side), dist
            step = pos + side
            if step in template:
                yield (step, -side), 1

        return self.dijkstra(starts, neighbors)

    def parse(self) -> tuple[GridDict, GridDict]:
        templates = {}
        shapes = {}
        for section in self.input.split("\n\n\n"):
            header, template, shape = section.split("\n\n")
            _, label, _ = header.split('"')
            grids = [
                {
                    i + j * 1j: c
                    for i, row in enumerate(spec.splitlines())
                    for j, c in enumerate(row)
                }
                for spec in [template, shape]
            ]
            templates[label], shapes[label] = grids
        return templates, shapes


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
