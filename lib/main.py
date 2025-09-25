from fastapi import FastAPI
from pydantic import BaseModel
from transformers import AutoTokenizer, AutoModelForSequenceClassification
import torch

# Load model & tokenizer
MODEL_NAME = "unitary/toxic-bert"
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSequenceClassification.from_pretrained(MODEL_NAME)

# FastAPI app
app = FastAPI()

# Request body format
class TextIn(BaseModel):
    text: str

@app.post("/predict")
async def predict(payload: TextIn):
    inputs = tokenizer(payload.text, return_tensors="pt")

    with torch.no_grad():
        outputs = model(**inputs)

    scores = torch.sigmoid(outputs.logits)[0].tolist()
    labels = model.config.id2label  # class names

    results = {labels[i]: float(scores[i]) for i in range(len(labels))}
    return {"text": payload.text, "toxicity_scores": results}
