import json
import random
from typing import List, Dict, Optional

class TarotEngine:
    def __init__(self, data_path: str):
        with open(data_path, 'r') as f:
            self.data = json.load(f)
        self.cards = self.data['cards']

    def draw_cards(self, count: int = 3, indices: Optional[List[int]] = None) -> List[Dict]:
        if indices and len(indices) >= count:
            # Use specific cards from the deck based on indices
            selected = []
            for i in indices[:count]:
                # Ensure index is within range
                idx = i % len(self.cards)
                selected.append(self.cards[idx])
            return selected
        return random.sample(self.cards, count)

    def get_card_by_name(self, name: str) -> Optional[Dict]:
        for card in self.cards:
            if card['name'].lower() == name.lower():
                return card
        return None
    def get_zodiac_sign(self, birth_date_str: str) -> str:
        """
        Calculates the zodiac sign from an ISO birth date string.
        """
        try:
            from datetime import datetime
            dt = datetime.fromisoformat(birth_date_str.replace('Z', '+00:00'))
            day = dt.day
            month = dt.month

            if (month == 3 and day >= 21) or (month == 4 and day <= 19): return "Aries (Bạch Dương)"
            if (month == 4 and day >= 20) or (month == 5 and day <= 20): return "Taurus (Kim Ngưu)"
            if (month == 5 and day >= 21) or (month == 6 and day <= 20): return "Gemini (Song Tử)"
            if (month == 6 and day >= 21) or (month == 7 and day <= 22): return "Cancer (Cự Giải)"
            if (month == 7 and day >= 23) or (month == 8 and day <= 22): return "Leo (Sư Tử)"
            if (month == 8 and day >= 23) or (month == 9 and day <= 22): return "Virgo (Xử Nữ)"
            if (month == 9 and day >= 23) or (month == 10 and day <= 22): return "Libra (Thiên Bình)"
            if (month == 10 and day >= 23) or (month == 11 and day <= 21): return "Scorpio (Thiên Yết)"
            if (month == 11 and day >= 22) or (month == 12 and day <= 21): return "Sagittarius (Nhân Mã)"
            if (month == 12 and day >= 22) or (month == 1 and day <= 19): return "Capricorn (Ma Kết)"
            if (month == 1 and day >= 20) or (month == 2 and day <= 18): return "Aquarius (Bảo Bình)"
            return "Pisces (Song Ngư)"
        except Exception:
            return "Unknown"
