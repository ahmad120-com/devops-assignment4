# Web server image: Python + Flask (gunicorn) + Student Records app code
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY app/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ .
# Delay (seconds) for the home page, taken from the repo root at build time
COPY RESPONSE_DELAY /app/RESPONSE_DELAY

EXPOSE 5000
CMD ["sh", "/app/start.sh"]
