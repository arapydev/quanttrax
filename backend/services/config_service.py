# backend/services/config_service.py
import json
import os
from typing import Dict

CONFIG_FILE = "trading_config.json"

def load_config() -> Dict[str, Dict]:
    if os.path.exists(CONFIG_FILE):
        with open(CONFIG_FILE, 'r') as f:
            return json.load(f)
    return {
        "EURUSD": {
            "auto_trading": False,
            "lot_size": 0.01,
            "sl_pips": 10,
            "tp_pips": 30,
            "strategy": "FractalBreakout"
        }
    }

def save_config(config: Dict[str, Dict]):
    with open(CONFIG_FILE, 'w') as f:
        json.dump(config, f, indent=4)