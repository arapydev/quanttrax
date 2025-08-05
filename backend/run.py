# run.py
if __name__ == "__main__":
    try:
        import uvicorn
        from main import app
        print("🚀 Iniciando servidor...")
        uvicorn.run(app, host="127.0.0.1", port=8000)
    except Exception as e:
        print(f"❌ Error al iniciar: {e}")
        input("Presiona Enter para salir...")