from textwrap import dedent
import pytest

from d01 import Solution


@pytest.fixture
def example():
    return open(f"./examples/{Solution.key}.txt", "r").read().strip()


def test_part_one(example):
    assert Solution(example).part_one() == 186276


def test_part_two(example):
    assert Solution(example).part_two() == 193050
