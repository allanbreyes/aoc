import pytest

from d09 import Solution


@pytest.fixture
def example():
    return open(f"./examples/{Solution.key}.txt", "r").read().strip()


def test_part_one(example):
    assert Solution(example).part_one() == 1853455


def test_part_two(example):
    assert Solution(example).part_two() == 2663193
