from typing import Callable


class Solution:
    key = "03"

    def __init__(self, input: str):
        self.input = self.parse(input)

    def part_one(self) -> int:
        return self.count(
            lambda p1, p2: p2[0] == p1[0] and p2[1] > p1[1]
        )

    def part_two(self) -> int:
        return self.count(
            lambda p1, p2: p2[0] > p1[0] and p2[1] >= p1[1]
        )

    def count(
        self, validate: Callable[[tuple[int, int], tuple[int, int]], bool]
    ) -> int:
        forest = self.input
        squares = 0
        for p1 in forest:
            for p2 in forest:
                if not validate(p1, p2):
                    continue
                di, dj = self.rotate(p2[0] - p1[0], p2[1] - p1[1])
                p3 = (p2[0] + di, p2[1] + dj)
                if p3 in forest:
                    di, dj = self.rotate(di, dj)
                    p4 = (p3[0] + di, p3[1] + dj)
                    if p4 in forest:
                        squares += 1
        return squares

    def parse(self, input: str) -> set[tuple[int, int]]:
        return {
            (i, j)
            for i, row in enumerate(input.strip().split("\n"))
            for j, char in enumerate(row)
            if char == "#"
        }

    def rotate(self, di: int, dj: int) -> tuple[int, int]:
        return -dj, di


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
