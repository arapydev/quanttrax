# backend/routers/market_data.py
from fastapi import APIRouter, WebSocket
import MetaTrader5 as mt5
import asyncio
from backend.services.mt5_service import get_broker_symbol, get_position_data, instrument_states

router = APIRouter(prefix="/api", tags=["market_data"])

@router.websocket("/ws/market_data")
async def websocket_endpoint(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:
            all_data = {}
            for instrument in instrument_states:
                broker_symbol = get_broker_symbol(instrument)
                if not broker_symbol:
                    continue
                tick = mt5.symbol_info_tick(broker_symbol)
                if not tick:
                    continue
                position = get_position_data(instrument)
                all_data[instrument] = {
                    "bid": tick.bid,
                    "ask": tick.ask,
                    "position": position,
                    "auto_trading": instrument_states[instrument].get("auto_trading"),
                    "lot_size": instrument_states[instrument].get("lot_size"),
                }
            account = mt5.account_info()
            if account:
                all_data["account"] = {
                    "balance": float(account.balance),
                    "equity": float(account.equity),
                    "profit": float(account.profit)
                }
            await websocket.send_json(all_data)
            await asyncio.sleep(1)
    except Exception as e:
        print(f"Error en WebSocket: {e}")
    finally:
        print("Conexión WebSocket cerrada")