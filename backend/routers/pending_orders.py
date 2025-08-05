# backend/routers/pending_orders.py
import asyncio
import MetaTrader5 as mt5
from fastapi import APIRouter, HTTPException

# ✅ Importaciones absolutas
from backend.models.trading_models import PendingOrder
from backend.services.mt5_service import send_pending_mt5_order, instrument_states

router = APIRouter(prefix="/api", tags=["pending_orders"])

@router.post("/pending_order")
async def create_pending_order(order: PendingOrder):
    state = instrument_states.get(order.instrument, {})
    sl_pips = order.sl_pips or state.get("sl_pips", 0)
    tp_pips = order.tp_pips or state.get("tp_pips", 0)

    result = await asyncio.to_thread(
        send_pending_mt5_order,
        order.instrument,
        order.order_type,
        order.volume,
        order.price,
        sl_pips,
        tp_pips
    )

    if result and result.retcode == mt5.TRADE_RETCODE_DONE:
        return {"message": f"Orden pendiente {order.order_type} colocada en {order.price}"}
    else:
        raise HTTPException(status_code=500, detail="Fallo al colocar orden pendiente")