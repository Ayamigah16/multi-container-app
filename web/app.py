from flask import Flask, jsonify, request
import mysql.connector
import os
import time
import sys
import json
import logging
from datetime import datetime

app = Flask(__name__)

# Configure structured JSON logging
class JSONFormatter(logging.Formatter):
    """Custom JSON formatter for structured logging"""
    def format(self, record):
        log_obj = {
            'timestamp': datetime.utcnow().isoformat() + 'Z',
            'level': record.levelname,
            'message': record.getMessage(),
            'module': record.module,
            'function': record.funcName,
            'line': record.lineno
        }
        if record.exc_info:
            log_obj['exception'] = self.formatException(record.exc_info)
        return json.dumps(log_obj)

# Setup logging
handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JSONFormatter())
app.logger.addHandler(handler)
app.logger.setLevel(os.getenv('LOG_LEVEL', 'INFO'))

# Remove default handlers
app.logger.handlers = [handler]

# Database configuration from environment variables
db_config = {
    'host': os.getenv('MYSQL_HOST', 'db'),
    'database': os.getenv('MYSQL_DATABASE', 'appdb'),
    'user': os.getenv('MYSQL_USER', 'appuser'),
    'password': os.getenv('MYSQL_PASSWORD', 'apppassword')
}

app.logger.info("Application starting with database host: " + db_config['host'])

def get_db_connection():
    """Create a database connection with retry logic"""
    retries = 5
    for i in range(retries):
        try:
            connection = mysql.connector.connect(**db_config)
            app.logger.info(f"Database connection successful on attempt {i+1}")
            return connection
        except mysql.connector.Error as err:
            if i < retries - 1:
                app.logger.warning(f"Database connection attempt {i+1} failed: {err}")
                time.sleep(2)
            else:
                app.logger.error(f"Failed to connect to database after {retries} attempts: {err}")
                raise

@app.route('/')
def home():
    """Home endpoint with basic info"""
    return jsonify({
        'message': 'Welcome to Flask + MySQL Multi-Container App',
        'endpoints': {
            '/': 'This help message',
            '/health': 'Health check',
            '/users': 'GET - List all users',
            '/users': 'POST - Create a user (JSON: {name, email})',
            '/users/<id>': 'GET - Get user by ID'
        }
    })

@app.route('/health')
def health():
    """Health check endpoint"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT 1")
        cursor.fetchone()
        cursor.close()
        conn.close()
        return jsonify({
            'status': 'healthy',
            'database': 'connected'
        }), 200
    except Exception as e:
        return jsonify({
            'status': 'unhealthy',
            'database': 'disconnected',
            'error': str(e)
        }), 503

@app.route('/users', methods=['GET'])
def get_users():
    """Get all users from database"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT id, name, email, created_at FROM users")
        users = cursor.fetchall()
        cursor.close()
        conn.close()
        return jsonify({
            'success': True,
            'count': len(users),
            'users': users
        }), 200
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/users/<int:user_id>', methods=['GET'])
def get_user(user_id):
    """Get a specific user by ID"""
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT id, name, email, created_at FROM users WHERE id = %s", (user_id,))
        user = cursor.fetchone()
        cursor.close()
        conn.close()
        
        if user:
            return jsonify({
                'success': True,
                'user': user
            }), 200
        else:
            return jsonify({
                'success': False,
                'error': 'User not found'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

@app.route('/users', methods=['POST'])
def create_user():
    """Create a new user"""
    try:
        data = request.get_json()
        
        if not data or 'name' not in data or 'email' not in data:
            return jsonify({
                'success': False,
                'error': 'Missing required fields: name and email'
            }), 400
        
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO users (name, email) VALUES (%s, %s)",
            (data['name'], data['email'])
        )
        conn.commit()
        user_id = cursor.lastrowid
        cursor.close()
        conn.close()
        
        return jsonify({
            'success': True,
            'message': 'User created successfully',
            'user_id': user_id
        }), 201
    except Exception as e:
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500

if __name__ == '__main__':
    app.logger.info("Starting Flask application...")
    app.logger.info(f"Connecting to database at {db_config['host']}")
    
    # Wait for database to be ready
    app.logger.info("Waiting for database to be ready...")
    time.sleep(5)
    
    try:
        conn = get_db_connection()
        app.logger.info("Initial database connection successful!")
        conn.close()
    except Exception as e:
        app.logger.warning(f"Warning: Could not connect to database on startup: {e}")
    
    # Use environment variable for debug mode (default: False for production)
    debug_mode = os.getenv('FLASK_DEBUG', '0') == '1'
    app.logger.info(f"Starting Flask server on 0.0.0.0:5000 (debug={debug_mode})")
    app.run(host='0.0.0.0', port=5000, debug=debug_mode)
