"""
Interactive Name Collector & Visitor Log
Full-stack web application running directly on an Android smartphone server.
Features:
- Responsive modern dark-mode UI
- SQLite3 file-based persistence via Flask-SQLAlchemy
- RESTful JSON API endpoints (GET, POST)
- Real-time polling updates
- Designed for production execution under Gunicorn + Nginx
"""

import os
from datetime import datetime, timezone
from flask import Flask, request, jsonify, render_template_string
from flask_sqlalchemy import SQLAlchemy

# Base application setup
app = Flask(__name__)

# Determine database path relative to project root
basedir = os.path.abspath(os.path.dirname(__file__))
db_path = os.path.join(basedir, 'names.db')

app.config['SQLALCHEMY_DATABASE_URI'] = f'sqlite:///{db_path}'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db = SQLAlchemy(app)

# -----------------------------------------------------------------------------
# Database Models
# -----------------------------------------------------------------------------
class Visitor(db.Model):
    __tablename__ = 'visitors'

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    message = db.Column(db.String(255), nullable=True, default='')
    timestamp = db.Column(db.DateTime, default=lambda: datetime.now(timezone.utc))

    def to_dict(self):
        return {
            'id': self.id,
            'name': self.name,
            'message': self.message,
            'timestamp': self.timestamp.strftime('%Y-%m-%d %H:%M:%S UTC')
        }

# Initialize database schema safely
with app.app_context():
    db.create_all()

# -----------------------------------------------------------------------------
# Embedded Single-Page Application (HTML/CSS/JS)
# -----------------------------------------------------------------------------
HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>J7 Prime Server - Visitor Log</title>
    <style>
        :root {
            --bg-color: #0f172a;
            --card-bg: #1e293b;
            --card-border: #334155;
            --accent-color: #10b981;
            --accent-hover: #059669;
            --text-primary: #f8fafc;
            --text-secondary: #94a3b8;
            --danger-color: #ef4444;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
            background-color: var(--bg-color);
            color: var(--text-primary);
            min-height: 100vh;
            padding: 2rem 1rem;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .container {
            width: 100%;
            max-width: 680px;
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }

        header {
            text-align: center;
            padding: 1.5rem;
            background: var(--card-bg);
            border-radius: 12px;
            border: 1px solid var(--card-border);
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.2);
        }

        .server-badge {
            display: inline-block;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            color: var(--accent-color);
            background: rgba(16, 185, 129, 0.15);
            padding: 0.25rem 0.75rem;
            border-radius: 9999px;
            margin-bottom: 0.5rem;
        }

        h1 {
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            color: #ffffff;
        }

        .subtitle {
            font-size: 0.9rem;
            color: var(--text-secondary);
        }

        .card {
            background: var(--card-bg);
            border-radius: 12px;
            padding: 1.5rem;
            border: 1px solid var(--card-border);
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        .input-row {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        input[type="text"] {
            flex: 1;
            min-width: 220px;
            padding: 0.75rem 1rem;
            background: #0f172a;
            border: 1px solid var(--card-border);
            border-radius: 8px;
            color: var(--text-primary);
            font-size: 0.95rem;
            outline: none;
            transition: border-color 0.2s;
        }

        input[type="text"]:focus {
            border-color: var(--accent-color);
        }

        button.btn-primary {
            padding: 0.75rem 1.5rem;
            background: var(--accent-color);
            color: #041f14;
            font-weight: 700;
            font-size: 0.95rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: background 0.2s, transform 0.1s;
        }

        button.btn-primary:hover {
            background: var(--accent-hover);
        }

        button.btn-primary:active {
            transform: scale(0.98);
        }

        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }

        .count-badge {
            background: var(--card-border);
            color: var(--accent-color);
            font-size: 0.85rem;
            font-weight: bold;
            padding: 0.2rem 0.6rem;
            border-radius: 999px;
        }

        .visitors-list {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
            max-height: 420px;
            overflow-y: auto;
            padding-right: 0.25rem;
        }

        .visitor-item {
            background: #0f172a;
            border-left: 4px solid var(--accent-color);
            border-radius: 6px;
            padding: 0.75rem 1rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            animation: fadeIn 0.3s ease-in-out;
        }

        .visitor-details {
            display: flex;
            flex-direction: column;
            gap: 0.25rem;
        }

        .visitor-name {
            font-weight: 600;
            color: #ffffff;
            font-size: 1rem;
        }

        .visitor-msg {
            font-size: 0.85rem;
            color: var(--text-secondary);
        }

        .visitor-time {
            font-size: 0.75rem;
            color: var(--text-secondary);
            white-space: nowrap;
        }

        .empty-state {
            text-align: center;
            color: var(--text-secondary);
            padding: 2rem 1rem;
            font-style: italic;
        }

        footer {
            text-align: center;
            font-size: 0.8rem;
            color: var(--text-secondary);
            margin-top: 1rem;
            line-height: 1.5;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(6px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <div class="server-badge">Live Hardware Server</div>
            <h1>Samsung Galaxy J7 Prime</h1>
            <p class="subtitle">Kali NetHunter Rootless &bull; Nginx &bull; Gunicorn &bull; SQLite</p>
        </header>

        <div class="card">
            <div class="form-group">
                <label for="nameInput" style="font-size:0.9rem; font-weight:600;">Leave Your Mark</label>
                <div class="input-row">
                    <input type="text" id="nameInput" placeholder="Your name or handle..." autocomplete="off">
                    <input type="text" id="msgInput" placeholder="Optional short message..." autocomplete="off">
                    <button class="btn-primary" onclick="submitEntry()">Submit</button>
                </div>
            </div>
        </div>

        <div class="card">
            <div class="section-header">
                <h3>Guestbook Records</h3>
                <span class="count-badge" id="visitorCount">0</span>
            </div>
            <div class="visitors-list" id="visitorsList">
                <div class="empty-state">Loading visitors from database...</div>
            </div>
        </div>

        <footer>
            Hosted locally on an Android Smartphone (SM-G611F)<br>
            Connected to the Web via Cloudflare Tunnels &bull; Zero Open Router Ports
        </footer>
    </div>

    <script>
        async function fetchVisitors() {
            try {
                const res = await fetch('/api/names');
                if (!res.ok) throw new Error('API fetch failed');
                const data = await res.json();
                
                const countBadge = document.getElementById('visitorCount');
                const listElem = document.getElementById('visitorsList');
                countBadge.textContent = data.length;

                if (data.length === 0) {
                    listElem.innerHTML = '<div class="empty-state">No visitors logged yet. Be the first!</div>';
                    return;
                }

                listElem.innerHTML = data.map(v => `
                    <div class="visitor-item">
                        <div class="visitor-details">
                            <span class="visitor-name">👤 ${escapeHtml(v.name)}</span>
                            ${v.message ? `<span class="visitor-msg">"${escapeHtml(v.message)}"</span>` : ''}
                        </div>
                        <span class="visitor-time">${v.timestamp}</span>
                    </div>
                `).join('');
            } catch (err) {
                console.error('Error fetching visitors:', err);
            }
        }

        async function submitEntry() {
            const nameInput = document.getElementById('nameInput');
            const msgInput = document.getElementById('msgInput');
            const name = nameInput.value.trim();
            const message = msgInput.value.trim();

            if (!name) {
                alert('Please provide your name.');
                nameInput.focus();
                return;
            }

            try {
                const res = await fetch('/api/names', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ name, message })
                });

                if (res.ok) {
                    nameInput.value = '';
                    msgInput.value = '';
                    fetchVisitors();
                } else {
                    const err = await res.json();
                    alert('Submission error: ' + (err.error || 'Server error'));
                }
            } catch (err) {
                alert('Failed to connect to phone server.');
            }
        }

        function escapeHtml(str) {
            return str
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;")
                .replace(/'/g, "&#039;");
        }

        // Allow pressing Enter key to submit
        document.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                submitEntry();
            }
        });

        // Initialize and poll every 5 seconds
        fetchVisitors();
        setInterval(fetchVisitors, 5000);
    </script>
</body>
</html>
"""

# -----------------------------------------------------------------------------
# HTTP Routes & API
# -----------------------------------------------------------------------------
@app.route('/')
def index():
    """Serves the interactive web interface."""
    return render_template_string(HTML_TEMPLATE)

@app.route('/api/names', methods=['GET'])
def get_names():
    """Returns list of all visitors ordered by most recent."""
    visitors = Visitor.query.order_by(Visitor.timestamp.desc()).all()
    return jsonify([v.to_dict() for v in visitors])

@app.route('/api/names', methods=['POST'])
def add_name():
    """Accepts JSON payload to log a new visitor."""
    data = request.get_json()
    if not data or not data.get('name', '').strip():
        return jsonify({'error': 'Name field is required'}), 400

    clean_name = data.get('name').strip()
    clean_msg = data.get('message', '').strip()

    new_visitor = Visitor(name=clean_name, message=clean_msg)
    db.session.add(new_visitor)
    db.session.commit()

    return jsonify(new_visitor.to_dict()), 201

if __name__ == '__main__':
    # Local dev server
    app.run(host='0.0.0.0', port=5000, debug=False)
