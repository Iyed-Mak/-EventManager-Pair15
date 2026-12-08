import os
import pytest


def pytest_addoption(parser):
    parser.addoption(
        "--base-url",
        action="store",
        default=os.getenv("E2E_BASE_URL", "http://localhost"),
        help="Base URL for the Event Manager frontend (default: http://localhost or E2E_BASE_URL)",
    )


@pytest.fixture(scope="session")
def base_url(pytestconfig):
    return pytestconfig.getoption("--base-url").rstrip("/")
