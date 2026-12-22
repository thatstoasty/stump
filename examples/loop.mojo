import stump
from stump import get_logger


def main():
    var logger = stump.get_logger()
    comptime for i in range(10):
        comptime if i < 5:
            logger.warning("", iteration=i)
        else:
            logger.info("", iteration=i)
