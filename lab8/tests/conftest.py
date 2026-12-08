import os

import pytest


def pytest_addoption(parser):
    # pytest-selenium may also register --base-url; avoid argparse conflict.
    try:
        parser.addoption(
            "--base-url",
            action="store",
            default=os.getenv("E2E_BASE_URL", "http://localhost"),
            help="Base URL for the Event Manager frontend (default: http://localhost or E2E_BASE_URL)",
        )
    except ValueError:
        # Already registered (e.g. by pytest-selenium plugin)
        pass


@pytest.fixture(scope="session")
def base_url(request):
    """Base URL for E2E tests.

    Works both standalone and when pytest-selenium is installed (this conftest
    fixture overrides plugin fixture in this test tree).
    """
    try:
        val = request.config.getoption("--base-url", default=None)
    except Exception:
        val = None
    return (val or os.getenv("E2E_BASE_URL", "http://localhost")).rstrip("/")
