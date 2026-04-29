import json
import logging
import time
import random
from datadog import initialize, statsd

options = {
    'statsd_host': 'localhost',
    'statsd_port': 8125,
    'statsd_namespace': 'ecommerce'
}
initialize(**options)

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    start_time = time.time()
    try:
        body = json.loads(event.get('body', '{}'))
        order_id = body.get('order_id', 'unknown')
        amount = body.get('amount', 0)
    except json.JSONDecodeError:
        logger.error("Invalid JSON in request body")
        statsd.increment('order.failed', tags=["env:prod", "reason:invalid_json"])
        return {
            'statusCode': 400,
            'body': json.dumps({'message': 'Invalid JSON'})
        }

    try:
        statsd.increment('order.processed', tags=["env:prod"])

        if amount > 0:
            statsd.distribution('order.revenue.value', amount, tags=["env:prod"])
            status = 'success'
        else:
            statsd.increment('order.failed', tags=["env:prod", "reason:invalid_amount"])
            status = 'failed'
        statsd.gauge('order.value', amount, tags=["env:prod", f"order_type:{'prime' if amount > 100 else 'standard'}"])

        log_data = {
            "message": f"Processed order {order_id} with amount {amount}",
            "order_id": order_id,
            "amount": amount,
            "timestamp": int(time.time()),
            "duration_ms": int((time.time() - start_time) * 1000),
            "status": status
        }

        print(json.dumps(log_data))

        return {
            'statusCode': 200,
            'body': json.dumps({'message': f'Order {order_id} processed successfully'})
        }
    except Exception as e:
        logger.error(f"Error processing order {order_id}: {str(e)}")
        statsd.increment('order.failed', tags=["env:prod", "reason:exception"])
        return {
            'statusCode': 500,
            'body': json.dumps({'message': 'Internal Server Error'})
        }