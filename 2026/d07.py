import numpy as np


class Solution:
    key = "07"

    def __init__(self, input: str):
        self.index, A, bx, by = self.parse(input)
        self.x, *_ = np.linalg.lstsq(A, bx, rcond=None)
        self.y, *_ = np.linalg.lstsq(A, by, rcond=None)

    def part_one(self) -> tuple[int, int]:
        return self.solve("SHOVEL")

    def part_two(self) -> tuple[int, int]:
        return self.solve("X")

    def solve(self, label: str) -> tuple[int, int]:
        i = self.index[label]
        return round(self.x[i]), round(self.y[i])

    def parse(
        self, input: str
    ) -> tuple[dict[str, int], np.ndarray, np.ndarray, np.ndarray]:
        rows: list[tuple[str, dict[str, float], int, int]] = []
        for line in input.splitlines():
            match line.split():
                case [label, "is", "at", pos]:
                    i, j = (int(n) for n in pos.split(","))
                    rows.append((label, {}, i, j))
                case [label, "is", offset, "from", p]:
                    di, dj = (int(n) for n in offset.split(","))
                    rows.append((label, {p: 1}, di, dj))
                case [label, "is", "between", a, "and", b]:
                    rows.append((label, {a: 0.5, b: 0.5}, 0, 0))
                case _:
                    raise RuntimeError("unhandled expression")

        cols = sorted(
            {label for label, _, _, _ in rows}
            | {dep for _, deps, _, _ in rows for dep in deps}
        )
        index = {label: i for i, label in enumerate(cols)}

        A = np.zeros((len(rows), len(cols)))
        bx = np.zeros(len(rows))
        by = np.zeros(len(rows))
        for r, (label, deps, cx, cy) in enumerate(rows):
            A[r, index[label]] = 1
            for dep, coeff in deps.items():
                A[r, index[dep]] = -coeff
            bx[r], by[r] = cx, cy

        return index, A, bx, by


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
