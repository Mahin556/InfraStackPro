#!/bin/bash
set -e

# -----------------------------
# Install system packages (ROOT)
# -----------------------------
sudo yum update -y
sudo amazon-linux-extras enable python3.8
sudo yum install -y python38 python38-venv git 


# -----------------------------
# Copy app code
# -----------------------------
sudo mkdir -p /opt/app
sudo cp -r /tmp/app/* /opt/app/

# -----------------------------
# Set ownership to ec2-user
# -----------------------------
sudo chown -R ec2-user:ec2-user /opt/app

# -----------------------------
# Setup Python virtualenv (NON-ROOT)
# -----------------------------
python3.8 -m venv /opt/app/venv
source /opt/app/venv/bin/activate

pip install --upgrade pip
pip install -r /opt/app/requirement.txt
pip install gunicorn 

# -----------------------------
# Create systemd service
# -----------------------------
sudo tee /etc/systemd/system/flask-app.service > /dev/null <<EOF
[Unit]
Description=Gunicorn service for Flask App
After=network.target

[Service]
User=ec2-user
Group=ec2-user

WorkingDirectory=/opt/app

EnvironmentFile=/opt/app/app.env

Environment="PATH=/opt/app/venv/bin"
Environment="PYTHONPATH=/opt/app"
ExecStart=/opt/app/venv/bin/gunicorn \
          --workers 3 \
          --bind 0.0.0.0:5000 \
          app:app

Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# -----------------------------
# Enable & start service
# -----------------------------
sudo systemctl daemon-reexec
sudo systemctl daemon-reload
sudo systemctl enable flask-app
sudo systemctl start flask-app

echo "Flask Gunicorn service installed and started"

# -----------------------------
# Cleanup
# -----------------------------
sudo rm -rf /tmp/app


