# backend/models/trading_models.py
from pydantic import BaseModel
from typing import Optional

class InstrumentRequest(BaseModel):
    instrument: str

class TradingMode(BaseModel):
    instrument: str
    enabled: bool

class LotSize(BaseModel):
    instrument: str
    volume: float

class SlTpConfig(BaseModel):
    instrument: str
    sl_pips: int
    tp_pips: int

class ManualTrade(BaseModel):
    instrument: str
    side: str
    volume: float

class BreakevenRequest(BaseModel):
    instrument: str
    extra_pips: int = 1

class TrailRequest(BaseModel):
    instrument: str
    pips_to_add: int = 1

class FlattenRequest(BaseModel):
    instrument: str

class PendingOrder(BaseModel):
    instrument: str
    order_type: str  # "BUY LIMIT", "BUY STOP", etc.
    volume: float
    price: float
    sl_pips: int = 0
    tp_pips: int = 0