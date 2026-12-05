# Usar a imagem base do Python
FROM python:3.12-slim

# Definir o diretório de trabalho
WORKDIR /bmeta

# Atualizar o pip e instalar as bibliotecas necessárias
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV APP_HOST=0.0.0.0

# Expor a porta que o aplicativo usa
EXPOSE 8080 5000

# Comando para executar a aplicação
CMD ["python3", "route.py"]

