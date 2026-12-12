import pytest

from d08 import Solution


@pytest.fixture
def example():
    return open(f"./examples/{Solution.key}.txt", "r").read().strip()


def test_part_one(example):
    assert Solution(example).part_one() == "dceacbed"


def test_part_two(example):
    assert Solution(example).part_two() == "edebcaac"
