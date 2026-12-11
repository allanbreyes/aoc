import pytest

from d10 import Solution


@pytest.fixture
def example():
    return open(f"./examples/{Solution.key}.txt", "r").read().strip()


def test_part_one(example):
    assert Solution(example).part_one() == 48384


def test_part_two(example):
    assert Solution(example).part_two() == 11424
