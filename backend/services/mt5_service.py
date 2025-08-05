# backend/services/mt5_service.py
import MetaTrader5 as mt5
import pandas as pd
from .config_service import load_config
from backend.utils.logger import logger
from typing import Dict, Any, Tuple, Optional
import asyncio

instrument_states = load_config()

def get_broker_symbol(instrument: str) -> Optional[str]:
    symbols = mt5.symbols_get()
    if not symbols:
        return None
    for s in symbols:
        if s.name == instrument:
            return s.name
    for s in symbols:
        if s.name.startswith(instrument):
            return s.name
    return None

def send_mt5_order(instrument: str, signal: str, volume: float, sl_pips: int, tp_pips: int):
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        logger.error(f"Símbolo no encontrado: {instrument}")
        return None
    symbol_info = mt5.symbol_info(broker_symbol)
    if not symbol_info:
        logger.error(f"No se pudo obtener info del símbolo: {broker_symbol}")
        return None
    point = symbol_info.point
    digits = symbol_info.digits
    pip_multiplier = 10 if digits in [5, 3] else 1
    price = mt5.symbol_info_tick(broker_symbol).ask if signal == "BUY" else mt5.symbol_info_tick(broker_symbol).bid
    sl_points = sl_pips * pip_multiplier
    tp_points = tp_pips * pip_multiplier
    sl = price - sl_points * point if signal == "BUY" else price + sl_points * point
    tp = price + tp_points * point if signal == "BUY" else price - tp_points * point
    request = {
        "action": mt5.TRADE_ACTION_DEAL,
        "symbol": broker_symbol,
        "volume": volume,
        "type": mt5.ORDER_TYPE_BUY if signal == "BUY" else mt5.ORDER_TYPE_SELL,
        "price": price,
        "sl": round(sl, digits),
        "tp": round(tp, digits),
        "deviation": 20,
        "magic": 234000,
        "comment": "Orden desde Python",
        "type_time": mt5.ORDER_TIME_GTC,
        "type_filling": mt5.ORDER_FILLING_IOC
    }
    result = mt5.order_send(request)
    if result.retcode != mt5.TRADE_RETCODE_DONE:
        logger.error(f"Error en orden: {result.retcode} - {result.comment}")
    else:
        logger.info(f"✅ Orden ejecutada: {signal} {volume} {instrument}")
    return result

def send_pending_mt5_order(instrument: str, order_type: str, volume: float, price: float, sl_pips: int = 0, tp_pips: int = 0):
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        logger.error(f"Símbolo no encontrado: {instrument}")
        return None
    symbol_info = mt5.symbol_info(broker_symbol)
    if not symbol_info:
        logger.error(f"No se pudo obtener info del símbolo: {broker_symbol}")
        return None
    point = symbol_info.point
    digits = symbol_info.digits
    pip_multiplier = 10 if digits in [5, 3] else 1
    order_type_map = {
        "BUY LIMIT": mt5.ORDER_TYPE_BUY_LIMIT,
        "SELL LIMIT": mt5.ORDER_TYPE_SELL_LIMIT,
        "BUY STOP": mt5.ORDER_TYPE_BUY_STOP,
        "SELL STOP": mt5.ORDER_TYPE_SELL_STOP,
    }
    if order_type not in order_type_map:
        logger.error(f"Tipo de orden no válido: {order_type}")
        return None
    mt5_order_type = order_type_map[order_type]
    sl_price = 0.0
    tp_price = 0.0
    if sl_pips > 0:
        sl_points = sl_pips * pip_multiplier
        sl_price = price - sl_points * point if mt5_order_type in [mt5.ORDER_TYPE_BUY_LIMIT, mt5.ORDER_TYPE_BUY_STOP] else price + sl_points * point
        sl_price = round(sl_price, digits)
    if tp_pips > 0:
        tp_points = tp_pips * pip_multiplier
        tp_price = price + tp_points * point if mt5_order_type in [mt5.ORDER_TYPE_BUY_LIMIT, mt5.ORDER_TYPE_BUY_STOP] else price - tp_points * point
        tp_price = round(tp_price, digits)
    request = {
        "action": mt5.TRADE_ACTION_PENDING,
        "symbol": broker_symbol,
        "volume": volume,
        "type": mt5_order_type,
        "price": round(price, digits),
        "sl": sl_price,
        "tp": tp_price,
        "deviation": 20,
        "magic": 234000,
        "comment": f"Orden pendiente {order_type}",
        "type_time": mt5.ORDER_TIME_GTC,
        "type_filling": mt5.ORDER_FILLING_RETURN,
    }
    result = mt5.order_send(request)
    if result.retcode != mt5.TRADE_RETCODE_DONE:
        logger.error(f"Error en orden pendiente: {result.retcode} - {result.comment}")
    else:
        logger.info(f"✅ Orden pendiente ejecutada: {order_type} en {price}")
    return result

def close_all_positions(instrument: str) -> bool:
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        return False
    positions = mt5.positions_get(symbol=broker_symbol)
    if not positions:
        return True
    for pos in positions:
        order_type = mt5.ORDER_TYPE_SELL if pos.type == mt5.ORDER_TYPE_BUY else mt5.ORDER_TYPE_BUY
        price = mt5.symbol_info_tick(broker_symbol).bid if order_type == mt5.ORDER_TYPE_SELL else mt5.symbol_info_tick(broker_symbol).ask
        request = {
            "action": mt5.TRADE_ACTION_DEAL,
            "position": pos.ticket,
            "symbol": broker_symbol,
            "volume": pos.volume,
            "type": order_type,
            "price": price,
            "deviation": 20,
            "magic": 234000,
            "comment": "Flatten",
            "type_time": mt5.ORDER_TIME_GTC,
            "type_filling": mt5.ORDER_FILLING_IOC
        }
        result = mt5.order_send(request)
        if result.retcode != mt5.TRADE_RETCODE_DONE:
            return False
    return True

# backend/services/mt5_service.py
def set_position_to_breakeven(instrument: str, extra_pips: int = 1):
    """
    Mueve el Stop Loss de la posición abierta al precio de entrada + extra_pips.
    """
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        logger.error(f"Símbolo no encontrado: {instrument}")
        return {"success": False, "message": "Símbolo no encontrado."}

    positions = mt5.positions_get(symbol=broker_symbol)
    if not positions:
        return {"success": False, "message": "No hay posición abierta."}

    pos = positions[0]
    symbol_info = mt5.symbol_info(broker_symbol)
    point = symbol_info.point
    digits = symbol_info.digits
    pip_multiplier = 10 if digits in [5, 3] else 1

    extra_points = extra_pips * pip_multiplier * point

    if pos.type == mt5.ORDER_TYPE_BUY:
        new_sl = pos.price_open + extra_points
        current_price = mt5.symbol_info_tick(broker_symbol).bid
        if current_price <= new_sl:
            return {"success": False, "message": "Precio actual <= nuevo SL (demasiado cerca)"}
    else:
        new_sl = pos.price_open - extra_points
        current_price = mt5.symbol_info_tick(broker_symbol).ask
        if current_price >= new_sl:
            return {"success": False, "message": "Precio actual >= nuevo SL (demasiado cerca)"}

    request = {
        "action": mt5.TRADE_ACTION_SLTP,
        "position": pos.ticket,
        "sl": round(new_sl, digits),
        "tp": pos.tp
    }

    result = mt5.order_send(request)
    if result.retcode == mt5.TRADE_RETCODE_DONE:
        logger.info(f"✅ BE +{extra_pips} aplicado a #{pos.ticket}")
        return {"success": True, "message": f"Breakeven +{extra_pips} aplicado."}
    else:
        logger.error(f"❌ Fallo en BE: {result.comment}")
        return {"success": False, "message": f"Fallo: {result.comment}"}


def trail_stop_loss(instrument: str, pips_to_add: int = 1):
    """
    Mueve el Stop Loss actual + pips_to_add (solo si el precio lo permite).
    """
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        logger.error(f"Símbolo no encontrado: {instrument}")
        return {"success": False, "message": "Símbolo no encontrado."}

    positions = mt5.positions_get(symbol=broker_symbol)
    if not positions:
        return {"success": False, "message": "No hay posición abierta."}

    pos = positions[0]
    if pos.sl == 0:
        return {"success": False, "message": "La posición no tiene SL."}

    symbol_info = mt5.symbol_info(broker_symbol)
    point = symbol_info.point
    digits = symbol_info.digits
    pip_multiplier = 10 if digits in [5, 3] else 1

    points_to_add = pips_to_add * pip_multiplier * point

    if pos.type == mt5.ORDER_TYPE_BUY:
        new_sl = pos.sl + points_to_add
        current_price = mt5.symbol_info_tick(broker_symbol).bid
        if current_price <= new_sl:
            return {"success": False, "message": "No se puede mover el SL (demasiado cerca)"}
    else:
        new_sl = pos.sl - points_to_add
        current_price = mt5.symbol_info_tick(broker_symbol).ask
        if current_price >= new_sl:
            return {"success": False, "message": "No se puede mover el SL (demasiado cerca)"}

    request = {
        "action": mt5.TRADE_ACTION_SLTP,
        "position": pos.ticket,
        "sl": round(new_sl, digits),
        "tp": pos.tp
    }

    result = mt5.order_send(request)
    if result.retcode == mt5.TRADE_RETCODE_DONE:
        logger.info(f"✅ Trailing Stop +{pips_to_add} aplicado a #{pos.ticket}")
        return {"success": True, "message": f"Trailing Stop +{pips_to_add} aplicado."}
    else:
        logger.error(f"❌ Fallo en TS: {result.comment}")
        return {"success": False, "message": f"Fallo: {result.comment}"}
    
def cancel_all_pending_orders(instrument: str) -> bool:
    """
    Cancela todas las órdenes pendientes del instrumento.
    """
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        logger.error(f"Símbolo no encontrado: {instrument}")
        return False

    pending_orders = mt5.orders_get(symbol=broker_symbol)
    if pending_orders is None or len(pending_orders) == 0:
        logger.info(f"No hay órdenes pendientes para {instrument}")
        return True

    cancelled_count = 0
    for order in pending_orders:
        request = {
            "action": mt5.TRADE_ACTION_REMOVE,
            "order": order.ticket,
            "order_type": order.type,
        }
        result = mt5.order_send(request)
        if result.retcode != mt5.TRADE_RETCODE_DONE:
            logger.error(f"Fallo al cancelar orden #{order.ticket}: {result.comment}")
        else:
            logger.info(f"✅ Orden pendiente #{order.ticket} cancelada")
            cancelled_count += 1

    logger.info(f"Se cancelaron {cancelled_count} órdenes pendientes para {instrument}")
    return True

def get_position_data(instrument: str) -> dict | None:
    broker_symbol = get_broker_symbol(instrument)
    if not broker_symbol:
        return None
    positions = mt5.positions_get(symbol=broker_symbol)
    if not positions:
        return None
    pos = positions[0]
    return {
        "ticket": pos.ticket,
        "type": "BUY" if pos.type == 0 else "SELL",
        "volume": pos.volume,
        "price_open": pos.price_open,
        "sl": pos.sl,
        "tp": pos.tp,
        "profit": pos.profit
    }