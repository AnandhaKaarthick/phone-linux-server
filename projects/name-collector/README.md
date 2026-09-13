# Visitor Log & Interactive Guestbook

An interactive, responsive full-stack guestbook service running directly on the Samsung Galaxy J7 Prime smartphone server.

## Stack Overview
- **Backend**: Python 3 / Flask
- **ORM & Database**: Flask-SQLAlchemy / SQLite3 (`names.db`)
- **Production WSGI**: Gunicorn (2 workers)
- **Reverse Proxy**: Nginx (handling port 8080 and proxying to 5000)
- **Frontend**: Single-page modern responsive dark-mode UI with vanilla JavaScript and CSS variables

## API Endpoints

### 1. Web Interface
- `GET /`: Loads the web application where visitors can submit their names and read recent guest records.

### 2. Fetch Visitors
- `GET /api/names`: Returns a JSON array of all visitor entries, newest first.
```json
[
  {
    "id": 1,
    "name": "Anandha Kaarthick",
    "message": "Testing from college via Cloudflare Tunnel!",
    "timestamp": "2026-07-23 18:45:12 UTC"
  }
]
```

### 3. Add Visitor
- `POST /api/names`: Submits a new visitor entry.
- Request Body:
```json
{
  "name": "Friend Name",
  "message": "Awesome phone server!"
}
```
- Response: Status `201 Created` with the newly inserted object.

## Running the Application

### Under Development
```bash
python3 app.py
```

### Under Production (Gunicorn)
```bash
gunicorn --bind 0.0.0.0:5000 --workers 2 --daemon app:app
```
