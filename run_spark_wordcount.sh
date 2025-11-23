#!/bin/bash


# --- Configuration ---
# Set the path to your large dataset file INSIDE the Spark container's volume mount
DATASET_FILE="/data/large_text_data.txt"
# Result directory (will be created in /tmp/spark-events)
OUTPUT_DIR="file:///tmp/wordcount_output"
# Kubernetes master URL (MicroK8s default)
K8S_MASTER_URL="k8s://https://127.0.0.1:16443"


# Check if MicroK8s is running (adjust if using K3s)
if ! command -v microk8s &> /dev/null; then
    echo "Error: microk8s command not found. Please ensure it is installed and in your PATH."
    exit 1
fi


echo "--- Starting Spark WordCount Benchmark ---"
echo "Dataset: $DATASET_FILE"


# --- Authentication and Context ---
# Ensure Spark can access the cluster's API server. 
# We'll use the default MicroK8s service account for simplicity in this lab environment.
# For production, you'd use a dedicated Spark ServiceAccount token.
KUBE_CONFIG_FILE="$HOME/.kube/config"


# --- Submission Command ---
# We use the time command to capture total execution time.
# The `spark-submit` tool is run inside a container that talks to the K8s API.


time microk8s kubectl run spark-submit-job-$$ --rm -i --tty --restart=Never \
  --image bitnami/spark:3.5.1-debian-11-r0 \
  --namespace default \
  --serviceaccount spark \
  --env SPARK_DRIVER_HOST="$(hostname -I | awk '{print $1}')" \
  --command -- /opt/bitnami/spark/bin/spark-submit \
    --master $K8S_MASTER_URL \
    --deploy-mode cluster \
    --class org.apache.spark.examples.JavaWordCount \
    --conf spark.kubernetes.container.image=bitnami/spark:3.5.1-debian-11-r0 \
    --conf spark.executor.instances=4 \
    --conf spark.executor.memory=512m \
    --conf spark.executor.cores=1 \
    --conf spark.driver.memory=1024m \
    local:///opt/bitnami/spark/examples/jars/spark-examples_*.jar \
    $DATASET_FILE $OUTPUT_DIR
    
# Adjust executor instances, memory, and driver memory based on your hardware.
# OptiPlex: Can handle higher values (e.g., 8 instances, 2GB driver memory).
# PiSphere: Must be constrained to match Pi limits (e.g., 2 instances per 8GB node).




echo "--- Benchmark Finished ---"
echo "Check /tmp/wordcount_output for results."
echo "Cleanup: Remove the job and associated pods."
kubectl delete job spark-wordcount-template-$(date +%s) --ignore-not-found=true
