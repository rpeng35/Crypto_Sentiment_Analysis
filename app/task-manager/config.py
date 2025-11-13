import os

DATA_BUCKET_NAME = os.getenv("DATA_BUCKET_NAME", "sparkling-water-data-bucket")
EMR_SERVERLESS_APPLICATION_ID = os.getenv("EMR_SERVERLESS_APPLICATION_ID", "")
SQS_QUEUE_URL = os.getenv("SQS_QUEUE_URL", "")
AWS_REGION = os.getenv("AWS_REGION", "us-east-1")