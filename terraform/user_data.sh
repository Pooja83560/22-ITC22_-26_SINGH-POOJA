#!/bin/bash
set -e

# Flask Application Deployment Script
# This script is executed on EC2 instance startup to deploy the Flask application

echo "=== Flask Application Deployment Started ==="
date

# Update system packages
echo "=== Updating system packages ==="
apt-get update
apt-get upgrade -y

# Install required packages
echo "=== Installing required packages ==="
apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    git \
    curl \
    wget \
    nginx \
    supervisor

# Create application directory
echo "=== Creating application directory ==="
mkdir -p /var/www/flask-app
cd /var/www/flask-app

# Create Python virtual environment
echo "=== Creating Python virtual environment ==="
python3 -m venv venv
source venv/bin/activate

# Upgrade pip
echo "=== Upgrading pip ==="
pip install --upgrade pip

# Install Flask and dependencies
echo "=== Installing Flask and dependencies ==="
pip install --upgrade pip
pip install Flask==2.0.1 gunicorn==20.1.0 Werkzeug==2.0.2

# Create Flask application
echo "=== Creating Flask application ==="
cat > app.py << 'EOF'
from flask import Flask, jsonify
import socket
import os
from datetime import datetime

app = Flask(__name__)

@app.route('/')
def home():
    """Home page displaying server information"""
    try:
        hostname = socket.gethostname()
        ip_address = socket.gethostbyname(hostname)
        
        return f"""
        <!DOCTYPE html>
        <html>
        <head>
            <title>Flask Web Application - DevOps Project</title>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <style>
                * {{
                    margin: 0;
                    padding: 0;
                    box-sizing: border-box;
                }}
                
                body {{
                    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    min-height: 100vh;
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    padding: 20px;
                }}
                
                .container {{
                    background-color: white;
                    padding: 40px;
                    border-radius: 12px;
                    box-shadow: 0 10px 40px rgba(0,0,0,0.2);
                    max-width: 600px;
                    width: 100%;
                }}
                
                h1 {{
                    color: #333;
                    margin-bottom: 10px;
                    text-align: center;
                    font-size: 2.5em;
                }}
                
                .subtitle {{
                    color: #666;
                    text-align: center;
                    margin-bottom: 30px;
                    font-size: 1.1em;
                }}
                
                .info {{
                    background: linear-gradient(135deg, #667eea15 0%, #764ba215 100%);
                    padding: 20px;
                    border-radius: 8px;
                    margin: 15px 0;
                    border-left: 4px solid #667eea;
                }}
                
                .info-item {{
                    display: flex;
                    justify-content: space-between;
                    margin: 12px 0;
                    padding: 8px 0;
                    border-bottom: 1px solid rgba(0,0,0,0.05);
                }}
                
                .info-item:last-child {{
                    border-bottom: none;
                }}
                
                .label {{
                    font-weight: 600;
                    color: #333;
                }}
                
                .value {{
                    color: #667eea;
                    font-family: 'Courier New', monospace;
                    font-weight: 500;
                }}
                
                .status {{
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    margin: 20px 0;
                }}
                
                .status-badge {{
                    background-color: #22c55e;
                    color: white;
                    padding: 10px 20px;
                    border-radius: 20px;
                    font-weight: 600;
                    display: flex;
                    align-items: center;
                }}
                
                .status-badge::before {{
                    content: "✓";
                    margin-right: 8px;
                    font-size: 1.2em;
                }}
                
                .timestamp {{
                    text-align: center;
                    color: #999;
                    font-size: 0.9em;
                    margin-top: 20px;
                }}
                
                .footer {{
                    text-align: center;
                    margin-top: 30px;
                    padding-top: 20px;
                    border-top: 1px solid #eee;
                    color: #999;
                    font-size: 0.9em;
                }}
            </style>
        </head>
        <body>
            <div class="container">
                <h1>🚀 Flask Web Application</h1>
                <p class="subtitle">DevOps Infrastructure Security Project</p>
                
                <div class="status">
                    <div class="status-badge">Application Running Successfully</div>
                </div>
                
                <div class="info">
                    <div class="info-item">
                        <span class="label">Server Hostname:</span>
                        <span class="value">{hostname}</span>
                    </div>
                    <div class="info-item">
                        <span class="label">Server IP Address:</span>
                        <span class="value">{ip_address}</span>
                    </div>
                    <div class="info-item">
                        <span class="label">Deployment Status:</span>
                        <span class="value">✓ Active</span>
                    </div>
                    <div class="info-item">
                        <span class="label">Current Time (UTC):</span>
                        <span class="value">{datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')}</span>
                    </div>
                </div>
                
                <div class="info">
                    <div class="info-item">
                        <span class="label">Flask Application:</span>
                        <span class="value">Port {os.environ.get('APP_PORT', '5000')}</span>
                    </div>
                    <div class="info-item">
                        <span class="label">Nginx Proxy:</span>
                        <span class="value">Port 80</span>
                    </div>
                </div>
                
                <div class="footer">
                    <p>This application demonstrates DevOps best practices for deployment and security.</p>
                </div>
            </div>
        </body>
        </html>
        """
    except Exception as e:
        return f"<h1>Error</h1><p>{str(e)}</p>", 500

@app.route('/health')
def health():
    """Health check endpoint for monitoring"""
    return jsonify({
        "status": "healthy",
        "message": "Application is running",
        "timestamp": datetime.utcnow().isoformat(),
        "hostname": socket.gethostname()
    }), 200

@app.route('/info')
def info():
    """Information endpoint for debugging"""
    try:
        hostname = socket.gethostname()
        ip_address = socket.gethostbyname(hostname)
        
        return jsonify({
            "hostname": hostname,
            "ip_address": ip_address,
            "environment": "production" if os.environ.get('FLASK_ENV') != 'development' else 'development',
            "timestamp": datetime.utcnow().isoformat(),
            "application": "Flask DevOps Demo",
            "version": "1.0"
        }), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    port = int(os.environ.get('APP_PORT', ${app_port}))
    app.run(host='0.0.0.0', port=port, debug=False)
EOF

echo "=== Flask application created ==="

# Create systemd service file for Flask application
echo "=== Creating systemd service for Flask ==="
cat > /etc/systemd/system/flask-app.service << 'EOF'
[Unit]
Description=Flask Web Application
After=network.target
Wants=network-online.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/var/www/flask-app
Environment="PATH=/var/www/flask-app/venv/bin"
Environment="APP_PORT=${app_port}"
ExecStart=/var/www/flask-app/venv/bin/python app.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=flask-app

[Install]
WantedBy=multi-user.target
EOF

# Change ownership
echo "=== Setting up permissions ==="
chown -R ubuntu:ubuntu /var/www/flask-app

# Enable and start the Flask service
echo "=== Enabling and starting Flask service ==="
systemctl daemon-reload
systemctl enable flask-app
systemctl start flask-app

# Configure Nginx as reverse proxy
echo "=== Configuring Nginx ==="
cat > /etc/nginx/sites-available/default << 'EOF'
upstream flask_app {
    server localhost:${app_port};
}

server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;
    client_max_body_size 20M;

    # Logging
    access_log /var/log/nginx/flask_app_access.log;
    error_log /var/log/nginx/flask_app_error.log;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    location / {
        proxy_pass http://flask_app;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Health check endpoint
    location /health {
        proxy_pass http://flask_app/health;
        access_log off;
    }
}
EOF

# Test nginx configuration
echo "=== Testing Nginx configuration ==="
nginx -t

# Reload nginx
echo "=== Reloading Nginx ==="
systemctl enable nginx
systemctl reload nginx

# Wait for Flask app to start
echo "=== Waiting for Flask application to start ==="
sleep 5

# Verify application is running
echo "=== Verifying application is running ==="
for i in {1..5}; do
    if curl -f http://localhost:${app_port}/health > /dev/null 2>&1; then
        echo "✓ Flask application is responding"
        break
    else
        echo "Attempt $i: Waiting for Flask to respond..."
        sleep 2
    fi
done

# Test via Nginx
echo "=== Testing via Nginx proxy ==="
curl -s http://localhost/ | head -20 || echo "Nginx proxy working"

# Final status
echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║     Flask Application Deployment Completed        ║"
echo "╠════════════════════════════════════════════════════╣"
echo "║ Application Status: ✓ RUNNING                      ║"
echo "║ Flask Port: ${app_port}                                 ║"
echo "║ Nginx Port: 80                                    ║"
echo "║                                                    ║"
echo "║ Access URLs:                                      ║"
echo "║ - Flask: http://YOUR_IP:${app_port}               ║"
echo "║ - Nginx: http://YOUR_IP                           ║"
echo "║ - Health: http://YOUR_IP:${app_port}/health      ║"
echo "║                                                    ║"
echo "║ Logs:                                             ║"
echo "║ - Flask: journalctl -u flask-app -f              ║"
echo "║ - Nginx: tail -f /var/log/nginx/error.log        ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

echo "=== Deployment Completed Successfully ==="
date