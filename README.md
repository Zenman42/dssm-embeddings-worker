# RunPod Serverless Worker for DSSM Embeddings

Deploys `deepvk/USER-bge-m3` as a serverless GPU endpoint on RunPod.

## Quick Deploy (без Docker)

Самый простой вариант — использовать готовый образ RunPod напрямую:

1. Зайти на https://www.runpod.io/console/serverless
2. Create Endpoint → New Template:
   - Container Image: `runpod/worker-infinity-embedding:0.0.4`
   - Environment Variables:
     - `MODEL_NAMES` = `deepvk/USER-bge-m3`
     - `BATCH_SIZES` = `32`
     - `BACKEND` = `torch`
     - `DTYPES` = `fp16`
3. Create Endpoint:
   - Template: выбрать созданный
   - GPU: RTX A4000 (16 GB) или RTX 3090 (24 GB)
   - Active Workers: 0
   - Max Workers: 1
   - Idle Timeout: 5 sec
   - Flash Boot: ON (если доступно)
4. Скопировать Endpoint ID и API Key в `.env` бэкенда

## Custom Docker (для быстрого cold start)

Если cold start ~30 сек неприемлем, собрать образ с предзагруженной моделью:

```bash
docker build -t your-registry/dssm-worker:latest .
docker push your-registry/dssm-worker:latest
```

Затем использовать этот образ в RunPod Template.

## API формат

```bash
curl -X POST "https://api.runpod.ai/v2/${ENDPOINT_ID}/runsync" \
  -H "Authorization: Bearer ${RUNPOD_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "input": {
      "model": "deepvk/USER-bge-m3",
      "input": ["текст 1", "текст 2"]
    }
  }'
```

Ответ:
```json
{
  "output": {
    "data": [
      {"embedding": [0.01, -0.02, ...], "index": 0},
      {"embedding": [0.03, 0.04, ...], "index": 1}
    ]
  }
}
```

## Стоимость

При 5-10 задачах/день: ~$0.50/мес (A4000 flex, $0.00016/sec).
