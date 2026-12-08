"""
Lab 8 - Automated E2E test (Pytest + Selenium)

Validates the multi-tier user lifecycle:
  browser (frontend) -> Nginx reverse proxy -> FastAPI backend -> PostgreSQL

Prerequisites:
  - Frontend served at http://localhost (or set E2E_BASE_URL / --base-url)
  - Backend API reachable through the same origin (/events/, /participants/)
  - Chrome/Chromium + chromedriver available (or Selenium Manager capable environment)

Run:
  pytest -m e2e tests/test_e2e_selenium.py --base-url http://localhost
"""

import os
import time
import uuid

import pytest


@pytest.fixture
def driver():
    """Headless Chrome/Firefox driver fixture (Chrome default)."""
    from selenium import webdriver  # imported lazily so non-e2e collection works without browser deps

    browser = os.getenv("E2E_BROWSER", "chrome").lower()
    if browser == "firefox":
        options = webdriver.FirefoxOptions()
        options.add_argument("--headless")
        drv = webdriver.Firefox(options=options)
    else:
        options = webdriver.ChromeOptions()
        options.add_argument("--headless=new")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--window-size=1400,1000")
        drv = webdriver.Chrome(options=options)

    drv.set_page_load_timeout(30)
    yield drv
    drv.quit()


@pytest.mark.e2e
def test_create_event_workflow(driver, base_url):
    # Imported lazily to keep module import light.
    from selenium.webdriver.common.by import By
    from selenium.webdriver.support import expected_conditions as EC
    from selenium.webdriver.support.ui import WebDriverWait

    # 1) Open index.html and verify DOM title and headers.
    driver.get(f"{base_url}/index.html")
    WebDriverWait(driver, 10).until(EC.title_contains("Event Manager"))
    assert "Event Manager" in driver.title
    header = WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.TAG_NAME, "h1"))
    )
    assert "Event Manager" in header.text

    # 2) Navigate to create-event.html, enter title/location, and click Submit.
    driver.get(f"{base_url}/create-event.html")
    WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.ID, "createEventForm"))
    )

    unique_title = f"DevOps Summit 2026 {uuid.uuid4().hex[:6]}"
    title_input = driver.find_element(By.ID, "title")
    location_input = driver.find_element(By.ID, "location")
    capacity_input = driver.find_element(By.ID, "capacity")
    submit_btn = driver.find_element(By.ID, "submit-btn")

    title_input.clear()
    title_input.send_keys(unique_title)
    location_input.clear()
    location_input.send_keys("Constantine")
    capacity_input.clear()
    capacity_input.send_keys("150")
    submit_btn.click()

    # 3) Assert browser redirects to event-details.html and confirms persistence.
    WebDriverWait(driver, 15).until(EC.url_contains("event-details.html"))
    assert "event-details" in driver.current_url

    # Confirmation message/banner shown by frontend after successful POST+redirect.
    banner = WebDriverWait(driver, 10).until(
        EC.visibility_of_element_located((By.ID, "createdBanner"))
    )
    assert "persisted" in banner.text.lower()

    # Data persistence proof: details page loads event from API/DB and renders it.
    title_el = WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.ID, "eventTitle"))
    )
    # allow async fetch/render
    deadline = time.time() + 10
    while time.time() < deadline and title_el.text.strip() in ("", "Event"):
        time.sleep(0.25)
        title_el = driver.find_element(By.ID, "eventTitle")
    assert title_el.text.strip() == unique_title

    location_el = driver.find_element(By.ID, "eventLocation")
    assert location_el.text.strip() == "Constantine"
