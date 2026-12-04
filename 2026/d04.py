from itertools import batched


class Solution:
    key = "04"

    def __init__(self, input: str):
        self.input = input.strip().split("\n")

    def part_one(self) -> int:
        return sum(len(self.shortest(barcode)) for barcode in self.input)

    def part_two(self) -> int:
        return len(self.shortest("".join(self.input)))

    def sequence(self, barcode: str, length: int) -> str | None:
        result = list(barcode[:length])
        for chunk in batched(barcode[length:], length):
            for i, code in enumerate(chunk):
                if code == "?" or result[i] == code:
                    continue
                if result[i] == "?":
                    result[i] = code
                else:
                    return None
        return "".join(result)

    def shortest(self, barcode: str) -> str:
        for length in range(1, len(barcode) + 1):
            if result := self.sequence(barcode, length):
                return result
        raise ValueError("no solution found")


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
