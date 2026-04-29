import requests
import time
import random
import os
from dotenv import load_dotenv

load_dotenv()
url = os.getenv("LAMBDA_URL")

i = 1
while True:
    payload = {
        "order_id": f"{i}",
        "amount": random.randint(-50, 500)
    }

    try:
        requests.post(url, json=payload)
        print(f"Sent request for order {i} with amount {payload['amount']}")
        i += 1
    except Exception as e:
        print(f"Error sending request for order {i}: {str(e)}")
    time.sleep(0.5)