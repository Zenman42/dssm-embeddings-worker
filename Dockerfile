FROM runpod/worker-infinity-embedding:1.1.4

# Pre-download the model into the image so cold starts are fast (~15s instead of 20min)
ENV MODEL_NAMES="deepvk/USER-bge-m3"
ENV BATCH_SIZES="32"
ENV BACKEND="torch"
ENV DTYPES="fp16"

# Download model weights at build time using huggingface_hub
RUN python3 -c "\
from huggingface_hub import snapshot_download; \
snapshot_download('deepvk/USER-bge-m3'); \
print('Model downloaded successfully')"
