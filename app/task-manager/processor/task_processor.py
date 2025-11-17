import boto3
import json
import logging
from typing import List, Dict, Any, Optional
from datetime import datetime
from config import AWS_REGION, DATA_BUCKET_NAME, EMR_SERVERLESS_APPLICATION_ID
logger = logging.getLogger(__name__)

class TaskProcessor:
    def __init__(self, event: Optional[Dict[str, Any]] = None):
        self.emr_serverless = boto3.client('emr-serverless', region_name=AWS_REGION)
        self.event = event or {}
    
    def __parse_event(self):
        messages = []
        for message in self.event.get('Records', []):
            body = json.loads(message['Body'])
            for record in body.get('Records', []):
                s3_info = record.get('s3', {})
                bucket_name = s3_info.get('bucket', {}).get('name')
                object_key = s3_info.get('object', {}).get('key')
                if bucket_name and object_key:
                    messages.append({
                        'bucket_name': bucket_name,
                        'object_key': object_key,
                        'messageId':  message.get("messageId")
                    })
        
        return messages
    
    def __group_messages_by_datetime(self, s3_notifications: List[Dict]) -> Dict[Any, List[Dict]]:
        message_partitions = {}
        for notification in s3_notifications:
            partition = "/".join(notification['object_key'].split('/')[3:7])
            partition_datetime = datetime.strptime(partition, "%Y/%m/%d/%H")
            if partition_datetime not in message_partitions:
                message_partitions[partition_datetime] = [notification]
            else:
                message_partitions[partition_datetime].append(notification)
        return message_partitions

    def process(self):
        s3_notifications = self.__parse_event()
        message_partitions = self.__group_messages_by_datetime(s3_notifications)
        response = {
            "total": len(message_partitions),
            "completed": 0,
            "failures":{
                "batchItemFailures": [],
                "partitions": []
            }
        }
        for partition, notifications in message_partitions.items():
            try:
                # TODO: Submit EMR Serverless jobs based on the notifications
                print(partition)
                response["completed"] +=1
            except Exception:
                logger.error(f"Failed to submit EMR job for partition {partition}")
                response['batchItemFailures'].append({"itemIdentifiers": notifications[0].get("messageId")})
                response["partitions"].append(partition)
        return response
    
    def submit_emr_job(self, partition: str, script_path: str) -> str:
        response = self.emr_serverless.start_job_run(
            applicationId=EMR_SERVERLESS_APPLICATION_ID,
            executionRoleArn='arn:aws:iam::123456789012:role/EMRServerlessExecutionRole',  # Replace with actual role ARN
            jobDriver={
                'sparkSubmitJobDriver': {
                    'entryPoint': f's3://{DATA_BUCKET_NAME}/{script_path}',  # Replace with actual path
                    'entryPointArguments': [partition],
                    'sparkSubmitParameters': '--conf spark.executor.memory=2G --conf spark.executor.cores=2'
                }
            },
            configurationOverrides={
                'applicationConfiguration': [
                    {
                        'classification': 'spark-defaults',
                        'properties': {
                            'spark.executor.instances': '2'
                        }
                    }
                ]
            }
        )
        logger.info(f"Submitted EMR job for partition {partition}: {response['jobRunId']}")
        return response['jobRunId']
            