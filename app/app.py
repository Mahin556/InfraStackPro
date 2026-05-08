import os
import json
import boto3
from flask import Flask, jsonify, request
from sqlalchemy import create_engine, Column, Integer, String, text
from sqlalchemy.orm import sessionmaker, declarative_base
from dotenv import load_dotenv

# --------------------------------------------------
# Load .env (local/dev only)
# --------------------------------------------------
load_dotenv()

AWS_REGION = os.getenv("AWS_REGION", "ap-south-1")
DB_BOOTSTRAP = os.getenv("DB_BOOTSTRAP", "false").lower() == "true"

# --------------------------------------------------
# AWS Clients (reuse – IMPORTANT)
# --------------------------------------------------
ssm = boto3.client("ssm", region_name=AWS_REGION)
secrets = boto3.client("secretsmanager", region_name=AWS_REGION)

# --------------------------------------------------
# Helpers
# --------------------------------------------------
def get_param(name):
    return ssm.get_parameter(
        Name=name,
        WithDecryption=False
    )["Parameter"]["Value"]

def get_db_password():
    secret_arn = get_param("/prod/flaskapp/db/secret_arn")
    response = secrets.get_secret_value(SecretId=secret_arn)
    secret = json.loads(response["SecretString"])
    return secret["password"]

# --------------------------------------------------
# SQLAlchemy Base & Model
# --------------------------------------------------
Base = declarative_base()

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True)
    name = Column(String(50), nullable=False)
    email = Column(String(100), nullable=False, unique=True)

# --------------------------------------------------
# Bootstrap DB + Tables (RUN ONCE)
# --------------------------------------------------
def bootstrap_database(user, password, host, port, dbname):
    print("⚠️ Running DB bootstrap")

    server_engine = create_engine(
        f"mysql+pymysql://{user}:{password}@{host}:{port}/",
        isolation_level="AUTOCOMMIT"
    )

    with server_engine.connect() as conn:
        conn.execute(text(f"CREATE DATABASE IF NOT EXISTS {dbname}"))

    app_engine = create_engine(
        f"mysql+pymysql://{user}:{password}@{host}:{port}/{dbname}"
    )

    Base.metadata.create_all(bind=app_engine)

# --------------------------------------------------
# Flask App Factory
# --------------------------------------------------
def create_app():
    # Non-secret config from SSM
    DB_USER = get_param("/prod/flaskapp/db/user_name")
    DB_HOST = get_param("/prod/flaskapp/db/host_name")
    DB_NAME = get_param("/prod/flaskapp/db/db_name")
    DB_PORT = get_param("/prod/flaskapp/db/port")

    # Secret from Secrets Manager
    DB_PASSWORD = get_db_password()

    if not all([DB_USER, DB_PASSWORD, DB_HOST, DB_NAME]):
        raise RuntimeError("Database configuration incomplete")

    if DB_BOOTSTRAP:
        bootstrap_database(
            DB_USER,
            DB_PASSWORD,
            DB_HOST,
            DB_PORT,
            DB_NAME
        )

    engine = create_engine(
        f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}",
        pool_pre_ping=True,
        pool_size=5,
        max_overflow=10
    )

    SessionLocal = sessionmaker(bind=engine)
    app = Flask(__name__)

    # ---------------- Routes ----------------
    @app.route("/")
    def root():
        return "Flask production app running"

    @app.route("/health")
    def health():
        try:
            db = SessionLocal()
            db.execute(text("SELECT 1"))
            db.close()
            return jsonify(status="ok")
        except Exception as e:
            return jsonify(status="error", error=str(e)), 500

    @app.route("/users", methods=["GET"])
    def get_users():
        db = SessionLocal()
        users = db.query(User).all()
        db.close()
        return jsonify([
            {"id": u.id, "name": u.name, "email": u.email}
            for u in users
        ])

    @app.route("/users", methods=["POST"])
    def create_user():
        data = request.json
        if not data or not data.get("name") or not data.get("email"):
            return jsonify(error="Name and email required"), 400

        db = SessionLocal()
        user = User(name=data["name"], email=data["email"])
        db.add(user)
        db.commit()
        db.refresh(user)
        db.close()

        return jsonify(
            id=user.id,
            name=user.name,
            email=user.email
        ), 201

    return app

# --------------------------------------------------
# Gunicorn Entry Point
# --------------------------------------------------
app = create_app()

# --------------------------------------------------
# Local Dev Only
# --------------------------------------------------
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
