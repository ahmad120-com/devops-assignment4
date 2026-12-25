#!/bin/sh
# Wait for MySQL and create the table, then start the web server
python -c "from app import init_db; init_db()" || exit 1
exec gunicorn --bind 0.0.0.0:5000 --workers 2 --threads 8 --timeout 60 app:app
