from collections import Counter
from functools import cached_property
import math
from operator import itemgetter
from typing import Optional


class Solution:
    key = "01"

    def __init__(self, input: str):
        self.input = input

    @cached_property
    def counts(self) -> Counter[int]:
        return Counter(map(int, self.input.splitlines()))

    def part_one(self) -> Optional[int]:
        return math.prod(key for key, _ in self.counts.most_common(3))

    def part_two(self) -> Optional[int]:
        return math.prod(
            key for key, _ in sorted(self.counts.items(), key=itemgetter(1))[:3]
        )


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
