import requests
import json
from datetime import datetime, timezone
import boto3

COINS = ["bitcoin", "ethereum", "solana", "dogecoin", "cardano"]
CURRENCY = "usd"

def fetch_prices():
    url = "https://api.coingecko.com/api/v3/simple/price"
    params = {"ids": ",".join(COINS), "vs_currencies": CURRENCY}
    response = requests.get(url, params=params)
    response.raise_for_status()
    data = response.json()
    timestamp = datetime.now(timezone.utc).isoformat()

    results = []
    for coin, info in data.items():
        results.append({
            "coin": coin,
            "price_usd": info[CURRENCY],
            "timestamp": timestamp
        })
    return results

def save_to_s3(data):
    s3 = boto3.client("s3")
    bucket = "your-team-bucket"  # Replace with your actual bucket
    key = f"raw/coinbase/{datetime.now(timezone.utc).strftime('%Y-%m-%d_%H-%M-%S')}.json"

    s3.put_object(
        Bucket=bucket,
        Key=key,
        Body=json.dumps(data),
        ContentType="application/json"
    )
    print(f"Uploaded data to s3://{bucket}/{key}")

def main():
    data = fetch_prices()
    print(json.dumps(data, indent=2))
    # Uncomment this when ready to upload:
    # save_to_s3(data)

if __name__ == "__main__":
    main()
