import os

from flask import Flask, jsonify,  render_template

app = Flask(__name__)

@app.get("/")
def index():
    return render_template("index.html")

@app.get("/healthz")
def health():
    return jsonify(
        status="healthy",
        service="portfolio"
    ), 200

@app.get("/readyz")
def ready():
    return jsonify(
        status="ready",
        service="portfolio"
    ), 200

if __name__ == "__main__":
    port = int(os.getenv("PORT", 8080))
    app.run(host="0.0.0.0", port=port, debug=False)