import boto3
import os
import json
import logging

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

ec2 = boto3.client('ec2')

def lambda_handler(event, context):
    logger.info(f"Received event: {json.dumps(event)}")
    
    action = event.get('action')
    tag_key = event.get('tag_key')
    tag_value = event.get('tag_value')
    
    if not all([action, tag_key, tag_value]):
        logger.error("Missing required parameters: action, tag_key, tag_value")
        return {
            'statusCode': 400,
            'body': 'Missing required parameters'
        }

    # Load exclusions from environment variables
    exclude_types = json.loads(os.environ.get('EXCLUDE_INSTANCE_TYPES', '[]'))
    exclude_tags_map = json.loads(os.environ.get('EXCLUDE_TAGS', '{}'))

    # filter instances by the target tag
    filters = [
        {'Name': f'tag:{tag_key}', 'Values': [tag_value]},
        {'Name': 'instance-state-name', 'Values': ['running', 'stopped']} # Only operate on running or stopped instances
    ]
    
    # 1. List instances with pagination
    instances_to_process = []
    
    paginator = ec2.get_paginator('describe_instances')
    page_iterator = paginator.paginate(Filters=filters)

    try:
        for page in page_iterator:
            for reservation in page['Reservations']:
                for instance in reservation['Instances']:
                    instance_id = instance['InstanceId']
                    instance_type = instance['InstanceType']
                    instance_tags = {tag['Key']: tag['Value'] for tag in instance.get('Tags', [])}
                    
                    # Check exclusions
                    if instance_type in exclude_types:
                        logger.info(f"Skipping instance {instance_id} (Type: {instance_type}) due to exclusion.")
                        continue
                    
                    # Check tag exclusions
                    skip = False
                    for ex_key, ex_val in exclude_tags_map.items():
                        if instance_tags.get(ex_key) == ex_val:
                            logger.info(f"Skipping instance {instance_id} due to tag exclusion ({ex_key}={ex_val}).")
                            skip = True
                            break
                    if skip:
                        continue
                    
                    # Additional check: Don't start if already running, don't stop if already stopped
                    state = instance['State']['Name']
                    if action == 'start' and state == 'running':
                        logger.info(f"Instance {instance_id} is already running.")
                        continue
                    if action == 'stop' and state == 'stopped':
                        logger.info(f"Instance {instance_id} is already stopped.")
                        continue

                    instances_to_process.append(instance_id)

    except Exception as e:
        logger.error(f"Error describing instances: {e}")
        raise e

    if not instances_to_process:
        logger.info("No instances matched criteria for action.")
        return {
            'statusCode': 200,
            'body': 'No instances to process'
        }

    logger.info(f"Performing '{action}' on instances: {instances_to_process}")

    try:
        if action == 'start':
            ec2.start_instances(InstanceIds=instances_to_process)
        elif action == 'stop':
            ec2.stop_instances(InstanceIds=instances_to_process)
            
        logger.info("Action completed successfully.")
        return {
            'statusCode': 200,
            'body': f'Action {action} completed on {len(instances_to_process)} instances.'
        }

    except Exception as e:
        logger.error(f"Error performing action {action}: {e}")
        raise e
