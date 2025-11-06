from fetchers.coingecko import fetch_prices
from utils.s3_utils import save_to_s3

def handle(event, context):
    data = fetch_prices()

    # Save per-coin files
    for entry in data:
        coin_name = entry["coin"]
        save_to_s3(entry, source_name=f"coingecko/{coin_name}")

    return {
        "statusCode": 200,
        "body": "Data extracted and saved successfully!"
    }
