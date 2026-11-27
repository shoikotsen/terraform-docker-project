"""Simple Flask application behind an Nginx reverse proxy."""
from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/")
def home():
    return jsonify(
        project="Terraform & Docker Infrastructure as Code",
        app="Secure Web Application",
        status="running",
        service="Flask behind Nginx",
    )


@app.get("/health")
def health():
    return jsonify(status="ok", service="flask"), 200
