# Use an image with Python
FROM python:3.12-slim

# Set working directory
WORKDIR /recsys

# Copy & install dependencies
COPY requirements.txt .
RUN pip install -r requirements.txt 

# Copy main from repo to container
COPY main.py .
 
# Spin up server and establish adress and default port
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]


