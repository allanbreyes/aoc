from collections import Counter
from typing import Optional


class Solution:
    key = "02"
    pattern = "roygbv"
    waypoints = dict(zip(pattern, range(len(pattern))))

    def __init__(self, input: str):
        self.input = input

    def part_one(self) -> int:
        dist, _ = self.travel(self.input)
        return dist

    def part_two(self) -> int:
        counter = Counter(self.input)
        dist, pos = self.travel(self.pattern[0] * counter[self.pattern[0]])
        for c in reversed(self.pattern[1:]):
            delta, pos = self.travel(c * counter[c], pos)
            dist += delta
        return dist

    def travel(self, program: str, pos=0) -> tuple[int, int]:
        dist = 0
        for ins in program:
            last = pos
            pos = self.waypoints[ins]
            if pos <= last:
                dist += len(self.pattern)
            dist += pos - last

        return dist, pos



if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
