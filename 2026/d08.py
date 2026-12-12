import math


class Solution:
    key = "08"

    def __init__(self, input: str):
        seed, start, length = self.parse(input)
        self.seed: str = seed
        self.start: int = start
        self.length: int = length

    def part_one(self) -> str:
        return self.password_at(self.start)

    def part_two(self) -> str:
        return self.password_at(self.start + 10**14)

    def password_at(self, i: int) -> str:
        return "".join(self.char_at(j) for j in range(i, i + self.length))

    def char_at(self, i: int) -> str:
        while i > len(self.seed):
            offset = i - len(self.seed)
            step = math.isqrt(2 * offset)
            if step * (step + 1) // 2 < offset:
                step += 1
            i = step * (step + 3) // 2 - offset
        return self.seed[i - 1]

    def parse(self, input) -> tuple:
        output = []
        for line in input.splitlines():
            last = line.split()[-1]
            output.append(int(last) if last.isdigit() else last)
        return tuple(output)


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
