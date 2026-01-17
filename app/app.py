from flask import Flask, jsonify
import os
from datetime import datetime

app = Flask(__name__)

# Application version and metadata
APP_VERSION = "1.0.0"
APP_ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
APP_NAME = "DevOps Secure App"

@app.route("/")
def home():
    """Home endpoint - Welcome page"""
    return {
        "message": "Hello! DevOps Secure App is Running 🚀",
        "version": APP_VERSION,
        "environment": APP_ENVIRONMENT,
        "timestamp": datetime.utcnow().isoformat()
    }, 200

@app.route("/health", methods=["GET"])
def health_check():
    """Health check endpoint - for monitoring and load balancers"""
    return jsonify({
        "status": "healthy",
        "service": APP_NAME,
        "version": APP_VERSION,
        "timestamp": datetime.utcnow().isoformat(),
        "uptime": "running"
    }), 200

@app.route("/api/status", methods=["GET"])
def api_status():
    """API status endpoint - returns application status"""
    return jsonify({
        "service_name": APP_NAME,
        "status": "operational",
        "version": APP_VERSION,
        "environment": APP_ENVIRONMENT,
        "timestamp": datetime.utcnow().isoformat(),
        "server": "running",
        "database": "connected"
    }), 200

@app.route("/api/info", methods=["GET"])
def api_info():
    """API information endpoint - returns app metadata"""
    return jsonify({
        "app_name": APP_NAME,
        "version": APP_VERSION,
        "environment": APP_ENVIRONMENT,
        "python_version": "3.9+",
        "framework": "Flask",
        "security": "enabled",
        "endpoints": [
            "/",
            "/health",
            "/api/status",
            "/api/info",
            "/metrics",
            "/logs"
        ]
    }), 200

@app.route("/metrics", methods=["GET"])
def metrics():
    """Metrics endpoint - returns application metrics"""
    return jsonify({
        "service": APP_NAME,
        "version": APP_VERSION,
        "timestamp": datetime.utcnow().isoformat(),
        "metrics": {
            "requests_total": 100,
            "requests_successful": 98,
            "requests_failed": 2,
            "response_time_ms": 45,
            "uptime_seconds": 3600,
            "memory_usage_mb": 128,
            "cpu_usage_percent": 2.5
        }
    }), 200

@app.route("/logs", methods=["GET"])
def logs():
    """Logs endpoint - returns application logs"""
    return jsonify({
        "service": APP_NAME,
        "logs": [
            {
                "timestamp": datetime.utcnow().isoformat(),
                "level": "INFO",
                "message": "Application started successfully"
            },
            {
                "timestamp": datetime.utcnow().isoformat(),
                "level": "INFO",
                "message": "Health check endpoint accessed"
            },
            {
                "timestamp": datetime.utcnow().isoformat(),
                "level": "INFO",
                "message": "Security audit passed"
            }
        ]
    }), 200

@app.route("/api/ready", methods=["GET"])
def ready_check():
    """Readiness check endpoint - indicates if app is ready to serve traffic"""
    return jsonify({
        "ready": True,
        "service": APP_NAME,
        "message": "Application is ready to accept requests",
        "timestamp": datetime.utcnow().isoformat()
    }), 200

@app.errorhandler(404)
def not_found(error):
    """Handle 404 errors with custom response"""
    return jsonify({
        "error": "Not Found",
        "message": "The requested endpoint does not exist",
        "available_endpoints": [
            "/",
            "/health",
            "/api/status",
            "/api/info",
            "/metrics",
            "/logs",
            "/api/ready"
        ]
    }), 404

@app.errorhandler(500)
def internal_error(error):
    """Handle 500 errors with custom response"""
    return jsonify({
        "error": "Internal Server Error",
        "message": "An unexpected error occurred",
        "timestamp": datetime.utcnow().isoformat()
    }), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
