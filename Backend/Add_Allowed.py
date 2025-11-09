import os
import boto3
from pathlib import Path
from flask import Flask, request, jsonify

app = Flask(__name__)

# --- Configuration ─────────────────────────────────────────────────────────────
AWS_REGION = "us-east-2"
BUCKET = os.environ.get('BUCKET_NAME') # bucket name
# ────────────────────────────────────────────────────────────────────────────────

# --- AWS Client ─────────────────────────────────────────────────────────────────
s3 = boto3.client("s3", region_name=AWS_REGION)
# ────────────────────────────────────────────────────────────────────────────────

@app.route('/upload', methods=['POST'])
def upload_file():
    if 'file' not in request.files:
        return jsonify({'error': 'No file part'}), 400

    file = request.files['file']

    if file.filename == '':
        return jsonify({'error': 'No selected file'}), 400

    if file:
        try:
            key = os.path.basename(file.filename)
            s3.put_object(
                Bucket=BUCKET,
                Key=key,
                Body=file, 
                ContentType=file.content_type 
            )

            return jsonify({'message': f"File '{key}' uploaded to S3 bucket '{BUCKET}' successfully"}), 200

        except Exception as e:
            print(f"Error uploading to S3: {e}")
            return jsonify({'error': f"Failed to upload file to S3: {str(e)}"}), 500
    
    return jsonify({'error': 'An unexpected error occurred during file processing'}), 500


if __name__ == "__main__":
    # Listen on all interfaces so your Mac’s LAN IP is reachable
    app.run(
      host="0.0.0.0",
      port=5001,
      debug=False,           # turn off reloader loops
      use_reloader=False
    )