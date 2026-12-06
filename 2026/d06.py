from collections import defaultdict, deque
from functools import reduce
from itertools import permutations, product
import math


class Solution:
    key = "06"

    def __init__(self, input: str):
        self.conn = self.parse(input)

    def part_one(self) -> int:
        dim = int(math.sqrt(len(self.conn))) - 1
        tgt = (dim // 2) * 2
        sets = (
            {node for node, d in self.dist(corner).items() if d == tgt}
            for corner in self.corners()
        )
        pool = reduce(set.intersection, sets)

        if len(pool) != 1:
            raise RuntimeError("did not converge")
        return next(iter(pool))

    def part_two(self, test: bool = False) -> tuple[int, int]:
        dim = int(math.sqrt(len(self.conn))) - 1
        spec = {1: (47, 30), 2: (29, 59), 3: (56, 35)}
        tgt = 2026
        if test:
            spec = {1: (11, 20), 2: (10, 22), 3: (12, 20)}
            tgt = 7

        a, *rest = self.corners()
        dist_a = self.dist(a)
        b = min(rest, key=lambda c: dist_a[c])
        dist_b = self.dist(b)

        pos = {
            c: ((dist_a[c] - dist_b[c] + dim) // 2, (dist_a[c] + dist_b[c] - dim) // 2)
            for c in [*spec.keys(), tgt]
        }

        transforms = (
            (ai, aj, si, sj)
            for ai, aj in permutations([0, 1])
            for si, sj in product([-1, 1], repeat=2)
        )
        for ai, aj, si, sj in transforms:
            pool = {
                (
                    i + si * (pos[tgt][ai] - pos[c][ai]),
                    j + sj * (pos[tgt][aj] - pos[c][aj]),
                )
                for c, (i, j) in spec.items()
            }
            if len(pool) == 1:
                return next(iter(pool))
        raise RuntimeError("did not converge")

    def corners(self) -> list[int]:
        return [node for node, neighbors in self.conn.items() if len(neighbors) == 2]

    def dist(self, origin: int) -> dict[int, int]:
        dist = {origin: 0}
        queue = deque([origin])
        while queue:
            src = queue.popleft()
            for dst in self.conn[src]:
                if dst not in dist:
                    dist[dst] = dist[src] + 1
                    queue.append(dst)
        return dist

    def parse(self, input: str) -> dict[int, set[int]]:
        conn: defaultdict[int, set[int]] = defaultdict(set)
        for line in input.splitlines():
            src_str, dsts_str = line.split("-")
            src, dsts = int(src_str), map(int, dsts_str.split(","))
            for dst in dsts:
                conn[src].add(dst)
                conn[dst].add(src)
        return conn


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
