# 1. Use Python 3.12 slim image
FROM python:3.12-slim

# 2. Set working directory
WORKDIR /app

# 3. Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4. Copy application
COPY app.py .

# Create a non-root user
RUN useradd --uid 10001 --create-home --shell /bin/bash appuser
RUN chown -R appuser:appuser /app
USER appuser

# 5. Set application port
ENV PORT=5000

# 6. Expose application port
EXPOSE 5000

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=3)"

# 7. Start using production WSGI server
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "1", "--access-logfile", "-", "--error-logfile", "-", "app:app"]

