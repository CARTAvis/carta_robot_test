"""Show tests as skipped if their pixel checks are left out, because ${PIXEL_TESTING} is not True."""
from robot.api import logger
from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn

TAG = "pixel-checks-left-out"


@library(scope="GLOBAL", listener="SELF", auto_keywords=False)
class PixelTesting:
    ROBOT_LISTENER_API_VERSION = 3

    @keyword
    def leave_out_pixel_check(self):
        """Use this keyword in place of a check of pixels. The other checks of the test still run."""
        logger.info("Pixel testing is disabled.")
        BuiltIn().set_tags(TAG)

    def end_test(self, data, result):
        # a test without all of its checks did not pass, but a failure of the other checks is still a failure
        if result.passed and TAG in result.tags:
            result.status = "SKIP"
            result.message = "The checks of pixels were left out, because PIXEL_TESTING is not True. The other checks passed."
