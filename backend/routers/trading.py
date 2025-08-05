# backend/routers/trading.py
import asyncio
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from backend.services.mt5_service import (
    send_mt5_order,
    close_all_positions,
    set_position_to_breakeven,
    trail_stop_loss,
    cancel_all_pending_orders,
    instrument_states
)

router = APIRouter(prefix="/api", tags=["trading"])

# --- Modelos ---
class ManualTrade(BaseModel):
    instrument: str
    side: str  # "BUY" o "SELL"
    volume: float

class FlattenRequest(BaseModel):
    instrument: str

class BreakevenRequest(BaseModel):
    instrument: str
    extra_pips: int = 1

class TrailRequest(BaseModel):
    instrument: str
    pips_to_add: int = 1


# --- Endpoints ---
@router.post("/manual_trade")
async def execute_manual_trade(trade: ManualTrade):
    state = instrument_states.get(trade.instrument, {})
    sl_pips = state.get("sl_pips", 10)
    tp_pips = state.get("tp_pips", 30)

    result = await asyncio.to_thread(
        send_mt5_order,
        trade.instrument,
        trade.side,
        trade.volume,
        sl_pips,
        tp_pips
    )

    if result and result.retcode == 10009:  # TRADE_RETCODE_DONE
        return {"message": f"Orden manual {trade.side} ejecutada"}
    else:
        error_msg = getattr(result, 'comment', 'Error desconocido')
        raise HTTPException(status_code=500, detail=f"Fallo al ejecutar orden: {error_msg}")


@router.post("/flatten")
async def flatten_positions(request: FlattenRequest):
    # Cerrar posiciones
    close_success = await asyncio.to_thread(close_all_positions, request.instrument)
    # Cancelar órdenes pendientes
    cancel_success = await asyncio.to_thread(cancel_all_pending_orders, request.instrument)

    if close_success or cancel_success:
        return {"message": f"Flatten completo: posiciones cerradas y órdenes pendientes canceladas para {request.instrument}"}
    else:
        raise HTTPException(status_code=500, detail="Fallo al hacer Flatten")


@router.post("/breakeven")
async def move_to_breakeven(request: BreakevenRequest):
    result = await asyncio.to_thread(
        set_position_to_breakeven,
        request.instrument,
        request.extra_pips
    )
    if result["success"]:
        return {"message": result["message"]}
    else:
        raise HTTPException(status_code=400, detail=result["message"])


@router.post("/trail_stop")
async def trail_sl(request: TrailRequest):
    result = await asyncio.to_thread(
        trail_stop_loss,
        request.instrument,
        request.pips_to_add
    )
    if result["success"]:
        return {"message": result["message"]}
    else:
        raise HTTPException(status_code=400, detail=result["message"])
    
class CancelPendingRequest(BaseModel):
    instrument: str

@router.post("/cancel_all_pending")
async def cancel_all_pending(request: CancelPendingRequest):
    success = await asyncio.to_thread(cancel_all_pending_orders, request.instrument)
    if success:
        return {"message": f"Órdenes pendientes para {request.instrument} canceladas"}
    else:
        raise HTTPException(status_code=500, detail="Fallo al cancelar órdenes pendientes")