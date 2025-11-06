import os

COINS = ["bitcoin", "ethereum", "solana", "dogecoin", "cardano"]
CURRENCY = "usd"

S3_BUCKET = os.getenv("S3_BUCKET", "sparkling-water-dev-data-bucket")
PREFIX = "raw/crypto"
COMPRESS = True
