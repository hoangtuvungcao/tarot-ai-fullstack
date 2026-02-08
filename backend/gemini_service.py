from google import genai
import os
from typing import List, Dict, Optional
from dotenv import load_dotenv

load_dotenv()

class GeminiService:
    def __init__(self):
        api_key = os.getenv("GEMINI_API_KEY")
        if not api_key:
            raise ValueError("GEMINI_API_KEY not found in environment variables")
        self.client = genai.Client(api_key=api_key)
        self.model_id = 'gemma-3-12b-it'

    async def interpret_reading(self, question: str, cards: List[Dict], birth_date: Optional[str] = None, zodiac_sign: Optional[str] = None, user_name: Optional[str] = None) -> str:
        card_names = [card['name'] for card in cards]
        # Optimized for brevity and depth
        system_instruction = (
            "Bạn là một Tarot Reader huyền bí, chuyên nghiệp với 30 năm kinh nghiệm. "
            f"Hãy xưng hô với khách hàng là {'bạn' if not user_name else user_name}. "
            "Nhiệm vụ: Giải mã 3 lá bài cho câu hỏi của khách hàng bằng tiếng Việt. "
            "Phong cách: Dẫn dắt tâm lý, uyên thâm, sử dụng Markdown. "
            "Cấu trúc: 1. Thông điệp từ các vì sao (Dựa trên cung hoàng đạo), 2. Ý nghĩa từng lá (Quá khứ - Hiện tại - Vị lai), 3. Lời khuyên vàng."
        )
        
        user_prompt = f"Câu hỏi: {question}\nLá bài: {', '.join(card_names)}"
        if user_name:
            user_prompt += f"\nTên khách hàng: {user_name}"
        if zodiac_sign:
            user_prompt += f"\nCung hoàng đạo của khách hàng: {zodiac_sign}"
        elif birth_date:
            user_prompt += f"\nNgày sinh khách hàng: {birth_date}"
        
        # New SDK uses client.models.generate_content (async via client.aio.models.generate_content)
        response = await self.client.aio.models.generate_content(
            model=self.model_id,
            contents=f"{system_instruction}\n\n{user_prompt}"
        )
        return response.text
