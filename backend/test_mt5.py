import MetaTrader5 as mt5

print("MetaTrader5 package imported successfully")

if mt5.initialize():
    print("MT5 connection established")
    print(mt5.account_info())
    mt5.shutdown()
else:
    print("Failed to connect to MT5")