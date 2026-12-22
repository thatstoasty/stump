from std.logger import Level

from stump import BoundLogger, PrintLogger


def main():
    var logger = BoundLogger(
        PrintLogger[Level.debug](),
        processors=[],
    )
    logger.info("Information is good.")
    logger.warning("Warnings can be good too.")
    logger.error("An error!", erroring=True)
    logger.debug("Debugging...")
    logger.critical("uh oh...")
