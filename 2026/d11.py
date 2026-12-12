from collections import defaultdict
from collections.abc import Callable
from operator import gt, lt
from typing import NamedTuple
import math


class Range(NamedTuple):
    lo: float
    hi: float

    @property
    def empty(self) -> bool:
        return self.lo > self.hi

    def within(self, value: int) -> bool:
        return self.lo <= value <= self.hi


class Cond(NamedTuple):
    sym: str
    y: int

    @property
    def cmp(self) -> Callable[[int, int], bool]:
        return {"<": lt, ">": gt}[self.sym]


class Op(NamedTuple):
    add: bool
    x: int
    cond: Cond | None = None


class Solution:
    key = "11"

    def __init__(self, input: str):
        self.input = input

    def part_one(self) -> int:
        return self.run(self.parse(), 2026)

    def part_two(self) -> int:
        return self.tally(self.parse(), 2026)

    def run(self, program: list[Op], acc: int) -> int:
        for op in program:
            cond = op.cond
            if cond is None or cond.cmp(acc, cond.y):
                acc = acc + op.x if op.add else op.x - acc
        return acc

    def tally(self, program: list[Op], target: int) -> int:
        ranges: dict[Range, int] = {Range(-math.inf, math.inf): 1}
        for op in program:
            newranges: dict[Range, int] = defaultdict(int)
            for bounds, count in ranges.items():
                lo, hi = bounds
                if op.cond is None:
                    splits = [(bounds, True)]
                else:
                    sym, y = op.cond
                    if sym == "<":
                        apply, skip = Range(lo, min(hi, y - 1)), Range(max(lo, y), hi)
                    else:
                        apply, skip = Range(max(lo, y + 1), hi), Range(lo, min(hi, y))
                    splits = [
                        (sub, applied)
                        for sub, applied in ((apply, True), (skip, False))
                        if not sub.empty
                    ]

                for sub, applied in splits:
                    if applied:
                        if op.add:
                            sub = Range(sub.lo + op.x, sub.hi + op.x)
                        else:
                            sub = Range(op.x - sub.hi, op.x - sub.lo)
                    newranges[sub] += count

            ranges = newranges

        return sum(count for bounds, count in ranges.items() if bounds.within(target))

    def parse(self) -> list[Op]:
        program = []
        for line in self.input.splitlines():
            acc, eq, *rest = line.split()
            if acc != "acc" or eq != "=":
                raise ValueError("unknown intstruction:", acc, eq, *line)
            tokens = [int(t) if t.replace("-", "").isdigit() else t for t in rest]
            op = Op(True, 0)
            match tokens:
                case ["acc", "+", int(x)]:
                    op = Op(True, x)
                case ["acc", "+", int(x), "if", "acc", "<" | ">" as sym, int(y)]:
                    op = Op(True, x, Cond(sym, y))
                case [int(x), "-", "acc"]:
                    op = Op(False, x)
                case [int(x), "-", "acc", "if", "acc", "<" | ">" as sym, int(y)]:
                    op = Op(False, x, Cond(sym, y))
                case _:
                    raise ValueError("unknown intstruction:", "acc =", *rest)
            program.append(op)
        return program


if __name__ == "__main__":
    with open(f"./inputs/{Solution.key}.txt", "r") as fh:
        input = fh.read().strip()
    print("Part 1:", Solution(input).part_one())
    print("Part 2:", Solution(input).part_two())
