from fastapi import FastAPI, HTTPException
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
from typing import List, Optional
import os
import json
import shutil
from tarot_engine import TarotEngine
from gemini_service import GeminiService
from dotenv import load_dotenv

load_dotenv()

from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Tarot API")

# Setup CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Base directory for the backend script
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# Setup static files for images
static_dir = os.path.join(BASE_DIR, "static")
os.makedirs(static_dir, exist_ok=True)
app.mount("/images", StaticFiles(directory=static_dir), name="images")

# Persistent cache for readings
CACHE_FILE = os.path.join(BASE_DIR, "reading_cache.json")

def load_cache():
    if os.path.exists(CACHE_FILE):
        try:
            with open(CACHE_FILE, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception as e:
            print(f"Error loading cache: {e}")
    return {}

def save_cache(cache_data):
    try:
        with open(CACHE_FILE, "w", encoding="utf-8") as f:
            json.dump(cache_data, f, ensure_ascii=False, indent=2)
    except Exception as e:
        print(f"Error saving cache: {e}")

reading_cache = load_cache()

# Logic to find the tarot data file
tarot_data_env = os.getenv("CARD_DATA_PATH", "static/tarot-images.json")
# If it's a relative path, make it relative to BASE_DIR
if not os.path.isabs(tarot_data_env):
    tarot_data_path = os.path.abspath(os.path.join(BASE_DIR, tarot_data_env))
else:
    tarot_data_path = tarot_data_env

# Initialize engine and service
if not os.path.exists(tarot_data_path):
    # Try one more place: maybe in the root beside the backend folder
    root_data_path = os.path.abspath(os.path.join(BASE_DIR, "..", "tarot-images.json"))
    if os.path.exists(root_data_path):
        tarot_data_path = root_data_path
    else:
        print(f"CRITICAL: Tarot data not found at {tarot_data_path}")

engine = TarotEngine(tarot_data_path)
gemini = None

class TarotReadingRequest(BaseModel):
    question: str
    card_count: int = 3
    birth_date: Optional[str] = None
    selected_cards: Optional[List[int]] = None
    user_name: Optional[str] = None

class CardModel(BaseModel):
    name: str
    number: str
    arcana: str
    suit: Optional[str]
    img: str

class TarotReadingResponse(BaseModel):
    cards: List[CardModel]
    interpretation: str

@app.get("/")
async def root():
    return {
        "message": "Welcome to Tarot API", 
        "status": "online",
        "data_loaded": os.path.exists(tarot_data_path)
    }

@app.post("/read", response_model=TarotReadingResponse)
async def get_reading(request: TarotReadingRequest):
    global gemini
    
    # Granular cache key
    cache_key = f"{request.question.strip().lower()}_{request.birth_date}_{request.selected_cards}_{request.user_name}"
    if cache_key in reading_cache:
        return reading_cache[cache_key]

    if gemini is None:
        try:
            gemini = GeminiService()
        except Exception as e:
            if "429" in str(e) or "RESOURCE_EXHAUSTED" in str(e):
                raise HTTPException(
                    status_code=429, 
                    detail="Giới hạn câu hỏi của Gemini đã hết (Free Tier). Vui lòng thử lại sau 1 phút."
                )
            raise HTTPException(status_code=500, detail=str(e))
    
    # Use selected cards if provided
    cards = engine.draw_cards(request.card_count, indices=request.selected_cards)
    
    # Calculate zodiac if birth_date is provided
    zodiac_sign = None
    if request.birth_date:
        zodiac_sign = engine.get_zodiac_sign(request.birth_date)
        
    interpretation = await gemini.interpret_reading(
        request.question, 
        cards, 
        birth_date=request.birth_date,
        zodiac_sign=zodiac_sign,
        user_name=request.user_name
    )
    
    # Map image paths to point to the /images/ static mount
    for card in cards:
        if 'img' in card:
            card['img'] = f"/images/{os.path.basename(card['img'])}"
            
    response_data = {
        "cards": cards,
        "interpretation": interpretation
    }
    
    reading_cache[cache_key] = response_data
    save_cache(reading_cache)
    return response_data

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8000))
    host = os.getenv("HOST", "0.0.0.0")
    print(f"Starting server on {host}:{port}")
    print(f"Static directory: {static_dir}")
    print(f"Tarot data path: {tarot_data_path}")
    uvicorn.run(app, host=host, port=port)
