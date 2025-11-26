# AnimalGuardian Test Suite

This directory contains all tests for the AnimalGuardian project, organized by test type and component.

## Directory Structure

```
tests/
├── backend/          # Backend/Django unit tests
├── integration/      # Integration tests (API, USSD, etc.)
├── e2e/             # End-to-end tests
├── conftest.py      # Pytest configuration and fixtures
└── README.md        # This file
```

## Running Tests

### All Tests

```bash
pytest tests/
```

### Specific Test Categories

```bash
# Backend tests only
pytest tests/backend/

# Integration tests only
pytest tests/integration/

# Specific test file
pytest tests/integration/test_api_endpoints.py
```

### With Verbose Output

```bash
pytest tests/ -v
```

### With Coverage

```bash
pytest tests/ --cov=backend --cov-report=html
```

## Test Configuration

### Environment Variables

Set these environment variables for tests:

```bash
BACKEND_URL=http://localhost:8000/api
USSD_URL=http://localhost:5000
```

### Test Users

Test users are defined in `conftest.py`. These users should be created using:

```bash
python create_test_users.py
```

## Writing Tests

### Backend Tests

Backend tests use Django's TestCase:

```python
from django.test import TestCase

class MyTestCase(TestCase):
    def test_something(self):
        # Your test here
        pass
```

### Integration Tests

Integration tests use pytest and make actual API calls:

```python
import pytest
import requests

def test_endpoint(backend_url):
    response = requests.get(f"{backend_url}/health/")
    assert response.status_code == 200
```

## Test Data

Test users are created by `create_test_users.py` in the root directory. The test suite expects these users to exist:

- **Farmer 1**: +250780000001 / Test@123456
- **Farmer 2**: +250780000002 / Test@123456
- **Local Vet**: +250780000003 / Test@123456
- **Sector Vet**: +250780000004 / Test@123456
- **Field Officer**: +250780000005 / Test@123456
- **Admin**: mutesijosephine324@gmail.com / Admin@123456

## Continuous Integration

Tests can be run in CI/CD pipelines:

```yaml
# Example GitHub Actions
- name: Run tests
  run: |
    pip install -r backend/requirements.txt
    pip install pytest pytest-django
    pytest tests/
```

## Notes

- Backend tests require Django setup and database access
- Integration tests require the backend API to be running
- USSD tests require the USSD service to be running
- Some tests may be skipped if services are not available

