# backend/main.py
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import MetaTrader5 as mt5

# ✅ Importaciones absolutas
from backend.routers.market_data import router as market_data_router
from backend.routers.trading import router as trading_router
from backend.routers.pending_orders import router as pending_orders_router
from backend.utils.logger import logger

@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("🚀 Iniciando Supertrax v2...")
    
    # ✅ Inicializar MT5
    if not mt5.initialize():
        logger.error("❌ Fallo al conectar con MetaTrader 5.")
        raise RuntimeError("No se pudo conectar con MT5")
    else:
        logger.info("✅ Conexión con MetaTrader 5 establecida.")
    
    yield
    
    # ✅ Cerrar MT5
    mt5.shutdown()
    logger.info("🛑 Supertrax v2 detenido.")

app = FastAPI(lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    allow_origin_regex=".*",
)

app.include_router(market_data_router)
app.include_router(trading_router)
app.include_router(pending_orders_router)

@app.get("/")
def root():
    return {"status": "Supertrax v2 backend corriendo"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("backend.main:app", host="127.0.0.1", port=8000, reload=True)