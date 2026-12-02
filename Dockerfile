FROM python:3.12-slim

WORKDIR /app

RUN pip install --no-cache-dir "streamlit>=1.40"

COPY app.py conversions.py ./

EXPOSE 8501

CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0", "--server.headless=true"]