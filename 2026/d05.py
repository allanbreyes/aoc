from collections import deque
from typing import Callable


class Solution:
    key = "05"

    def __init__(self, input: str):
        self.input = input.strip().split()

    def part_one(self) -> int:
        return sum(self.reachable(lambda value, depth: depth <= 3))

    def part_two(self) -> int:
        return sum(self.reachable(lambda value, depth: value < 10_000))

    def reachable(self, keep: Callable[[int, int], bool]) -> set[int]:
        seen = {0}
        queue = deque([(0, 0)])
        while queue:
            value, depth = queue.popleft()
            for button in self.input:
                candidate = self.press(button, value)
                if candidate not in seen and keep(candidate, depth + 1):
                    seen.add(candidate)
                    queue.append((candidate, depth + 1))
        return seen

    def press(self, button: str, value: int) -> int:
        match label := button[1:-1]:
            case s if s.isdigit():
                return value * (10 ** len(label)) + int(s)
            case s if s.startswith("*"):
                return value * int(s[1:])
            case s if s.startswith("/"):
                return value // int(s[1:])
            case s if "->" in s:
                a, b = s.split("->")
                return int(str(value).replace(a, b))
            case "oct":
                return int(format(value, "o"))
            case "bksp":
                return value // 10
            case _:
                raise ValueError("invalid button")


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
