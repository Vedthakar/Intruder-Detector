#!/usr/bin/env python3
import os
import time
import logging
from io import BytesIO

from flask import Flask, request, jsonify
import boto3

# ─── Configuration ─────────────────────────────────────────────────────────────
S3_BUCKET  = os.getenv("S3_BUCKET")
AWS_REGION = os.getenv("AWS_REGION")
# ────────────────────────────────────────────────────────────────────────────────

# ─── AWS Clients ───────────────────────────────────────────────────────────────
session = boto3.Session(region_name=AWS_REGION)
s3      = session.client("s3")
# ────────────────────────────────────────────────────────────────────────────────

# ─── Logging Setup ─────────────────────────────────────────────────────────────
logging.basicConfig(
    level=logging.INFO,
    format="[%(asctime)s] %(levelname)s %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S"
)
# ────────────────────────────────────────────────────────────────────────────────

app = Flask(__name__)

def upload_raw_image_to_s3(image_data: bytes, content_type: str, filename_prefix: str):
    """
    Uploads raw image bytes to S3 with a specified content type.
    """
    # Determine file extension based on content_type
    ext = "png" if content_type == "image/png" else "jpeg" if content_type == "image/jpeg" else "bin"
    key = f"{filename_prefix}_{int(time.time())}_{os.urandom(4).hex()}.{ext}"

    try:
        s3.put_object(
            Bucket=S3_BUCKET,
            Key=key,
            Body=image_data,
            ContentType=content_type
        )
        logging.info("Uploaded image as %s to S3 bucket %s (Content-Type: %s)", key, S3_BUCKET, content_type)
        return True, key
    except Exception as e:
        logging.error("S3 upload failed for %s: %s", key, e)
        return False, str(e)

@app.route('/upload', methods=['POST'])
def handle_upload():
    """
    Receives image data and uploads it directly to S3.
    """
    image_bytes = None
    content_type = request.headers.get('Content-Type', 'application/octet-stream')

    if request.data:
        image_bytes = request.data
        logging.info("Received image data as raw bytes. Size: %d bytes", len(image_bytes))
    elif 'image' in request.files:
        image_file = request.files['image']
        image_bytes = image_file.read()
        content_type = image_file.content_type or content_type # Use file's content-type if available
        logging.info("Received image data as a file. Size: %d bytes", len(image_bytes))
    else:
        logging.error("No image data found in request.")
        return jsonify({"error": "No image data found. Send raw image bytes or a file named 'image'."}), 400

    if not image_bytes:
        logging.error("Received empty image data.")
        return jsonify({"error": "Empty image data"}), 400

    # Ensure content_type is appropriate for S3 if it's not set correctly by client
    if "image/" not in content_type:
        # Attempt to infer common image types, or default to png/jpeg if typical.
        # For Swift UIImage.pngData(), it will typically send 'image/png'.
        # If sending from your FrameHandler, ensure Content-Type is 'image/png' or 'image/jpeg'
        logging.warning("Unspecified or generic Content-Type: %s. Defaulting to image/png.", content_type)
        content_type = "image/png" # Default to PNG if unsure and expecting from Swift

    # Upload the raw bytes to S3
    upload_success, s3_response = upload_raw_image_to_s3(image_bytes, content_type, "captured_frame")

    if upload_success:
        return jsonify({"message": "Image received and uploaded successfully", "s3_key": s3_response}), 200
    else:
        return jsonify({"error": "Failed to upload image to S3", "details": s3_response}), 500

if __name__ == "__main__":
    logging.info("Starting Flask server for direct image upload...")
    app.run(host='0.0.0.0', port=5001, debug=True)