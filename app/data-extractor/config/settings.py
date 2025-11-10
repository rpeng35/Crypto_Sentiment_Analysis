import os

COINS = ["bitcoin", "ethereum", "solana", "dogecoin", "cardano"]
CURRENCY = "usd"

S3_BUCKET = os.getenv("S3_BUCKET", "sparkling-water-dev-data-bucket")
PREFIX = "raw/crypto"
COMPRESS = True

# Reddit settings
SUBREDDITS = ["CryptoCurrency", "Bitcoin", "Ethereum"]
POST_LIMIT = 50
REDDIT_CLIENT_ID = os.getenv("REDDIT_CLIENT_ID", "dt_dYKxw1DB7AmfonkwhUg")
REDDIT_CLIENT_SECRET = os.getenv("REDDIT_CLIENT_SECRET", "b2s54neEcI0H9y4XdLOrKLv8y8HB3Q")
REDDIT_USER_AGENT = os.getenv("REDDIT_USER_AGENT", "sparkling-water-bot")