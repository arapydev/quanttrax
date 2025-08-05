# backend/utils/logger.py
import logging

def setup_logger():
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(levelname)s - %(message)s',
        filename='trading_log.log',
        filemode='a'
    )
    return logging.getLogger(__name__)

logger = setup_logger()