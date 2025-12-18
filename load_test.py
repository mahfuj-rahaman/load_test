"""
Comprehensive Locust Load Testing Script

This script provides multiple user types and scenarios for load testing websites.

Installation:
    pip install locust

Usage:
    # Web UI mode (interactive):
    locust -f load_test.py --host https://example.com
    # Then open http://localhost:8089

    # Headless mode (automated):
    locust -f load_test.py --host https://example.com --users 100 --spawn-rate 10 --run-time 5m --headless

    # With HTML report:
    locust -f load_test.py --host https://example.com --users 100 --spawn-rate 10 --run-time 5m --headless --html report.html

    # With CSV export:
    locust -f load_test.py --host https://example.com --users 100 --spawn-rate 10 --run-time 5m --headless --csv results
"""

from locust import HttpUser, task, between, events
import random
import json
import time


class WebsiteUser(HttpUser):
    """
    Standard website user simulating typical browsing behavior.

    This user class represents a normal visitor browsing different pages
    with realistic wait times between requests.
    """

    wait_time = between(1, 5)  # Wait 1-5 seconds between tasks

    def on_start(self):
        """Called when a simulated user starts."""
        print(f"User {id(self)} starting...")

    def on_stop(self):
        """Called when a simulated user stops."""
        print(f"User {id(self)} stopping...")

    @task(3)
    def view_homepage(self):
        """
        Visit the homepage (weight: 3 - most common).
        Validates response status and content.
        """
        with self.client.get("/", catch_response=True) as response:
            if response.status_code == 200:
                response.success()
            else:
                response.failure(f"Homepage returned {response.status_code}")

    @task(2)
    def view_about_page(self):
        """Visit the about page (weight: 2)."""
        self.client.get("/about")

    @task(2)
    def view_products(self):
        """Visit the products page (weight: 2)."""
        self.client.get("/products")

    @task(1)
    def view_contact(self):
        """Visit the contact page (weight: 1)."""
        self.client.get("/contact")

    @task(1)
    def search(self):
        """
        Perform a search with random search terms (weight: 1).
        """
        search_terms = ["product", "service", "pricing", "help", "documentation", "api", "tutorial"]
        term = random.choice(search_terms)
        self.client.get(f"/search?q={term}", name="/search?q=[term]")

    @task(1)
    def view_blog(self):
        """
        Visit the blog page with a longer read time (weight: 1).
        Simulates user reading content.
        """
        self.client.get("/blog")
        time.sleep(random.uniform(2, 5))  # Simulate reading time


class MobileUser(HttpUser):
    """
    Mobile user with longer wait times and mobile-specific headers.

    Simulates mobile device traffic with appropriate User-Agent.
    """

    wait_time = between(2, 8)  # Mobile users tend to browse slower

    def on_start(self):
        """Set mobile user agent headers."""
        self.client.headers.update({
            "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15"
        })

    @task
    def mobile_browse(self):
        """Browse homepage with mobile headers."""
        self.client.get("/", headers={
            "Accept": "text/html,application/xhtml+xml",
            "Accept-Language": "en-US,en;q=0.9",
        })


class HeavyUser(HttpUser):
    """
    Heavy user that generates high request volume with minimal wait time.

    Simulates power users or automated tools that browse rapidly.
    """

    wait_time = between(0.5, 2)  # Very short wait times

    @task(5)
    def rapid_browsing(self):
        """
        Rapidly visit multiple random pages (weight: 5).
        Simulates aggressive browsing behavior.
        """
        pages = ["/", "/about", "/products", "/contact", "/blog", "/pricing", "/faq"]
        # Visit 3 random pages in quick succession
        for _ in range(3):
            page = random.choice(pages)
            self.client.get(page)


class CustomScenario(HttpUser):
    """
    Custom user scenario simulating a complete user journey.

    Represents a realistic end-to-end user flow through the application.
    """

    wait_time = between(1, 3)

    @task
    def complete_user_journey(self):
        """
        Simulate a complete user journey through the site.

        Steps:
        1. Visit homepage
        2. Browse products
        3. View specific product
        4. Optionally add to cart and checkout
        """
        # Step 1: Homepage
        self.client.get("/")
        time.sleep(random.uniform(1, 2))

        # Step 2: Products page
        self.client.get("/products")
        time.sleep(random.uniform(2, 4))

        # Step 3: Specific product (simulated ID)
        product_id = random.randint(1, 100)
        self.client.get(f"/products/{product_id}", name="/products/[id]")
        time.sleep(random.uniform(2, 3))

        # Step 4: 30% chance to proceed to cart
        if random.random() < 0.3:
            self.client.get("/cart")
            time.sleep(random.uniform(1, 2))

            # 50% of cart visitors proceed to checkout
            if random.random() < 0.5:
                self.client.get("/checkout")


# Event hooks for test lifecycle management
@events.test_start.add_listener
def on_test_start(environment, **kwargs):
    """
    Event handler called when the load test starts.

    Args:
        environment: Locust environment object with test configuration
    """
    print("\n" + "="*60)
    print("LOAD TEST STARTING")
    print("="*60)
    print(f"Host: {environment.host}")
    print(f"Number of users (target): {getattr(environment.runner, 'target_user_count', 'N/A')}")
    print("="*60 + "\n")


@events.test_stop.add_listener
def on_test_stop(environment, **kwargs):
    """
    Event handler called when the load test stops.

    Args:
        environment: Locust environment object with test results
    """
    print("\n" + "="*60)
    print("LOAD TEST COMPLETED")
    print("="*60)

    stats = environment.stats
    print(f"Total requests: {stats.total.num_requests}")
    print(f"Total failures: {stats.total.num_failures}")

    if stats.total.num_requests > 0:
        failure_rate = (stats.total.num_failures / stats.total.num_requests) * 100
        print(f"Failure rate: {failure_rate:.2f}%")
        print(f"Average response time: {stats.total.avg_response_time:.2f}ms")
        print(f"Min response time: {stats.total.min_response_time:.2f}ms")
        print(f"Max response time: {stats.total.max_response_time:.2f}ms")
        print(f"Requests per second: {stats.total.total_rps:.2f}")

    print("="*60 + "\n")
