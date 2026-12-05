# -*- coding: utf-8 -*-

import os
# O chat local não precisa do resolvedor DNS que conflita com Trio/httpcore.
os.environ.setdefault("EVENTLET_NO_GREENDNS", "yes")
import eventlet
import eventlet.wsgi
import socketio
from bottle import Bottle
import json
import uuid
from datetime import datetime

sio = socketio.Server(async_mode="eventlet", cors_allowed_origins="*")
app = Bottle()

# Envolver o WebSocket com WSGI corretamente
websocket_app = socketio.WSGIApp(sio, app)

# Lista de usuários conectados
connected_users = {}

# Função para carregar mensagens do arquivo JSON
def load_messages():
    try:
        with open("app/controllers/db/websocket.json", "r") as file:
            return json.load(file)
    except (FileNotFoundError, json.JSONDecodeError):
        return []  # Retorna uma lista vazia se o arquivo não existir ou estiver vazio

# Função para salvar mensagens no arquivo JSON
def save_messages(messages):
    with open("app/controllers/db/websocket.json", "w") as file:
        json.dump(messages, file, indent=4)

def start_websocket():
    """Inicia o servidor WebSocket"""
    print("Iniciando WebSocket na porta 5000...")
    eventlet.wsgi.server(eventlet.listen((os.environ.get('APP_HOST', 'localhost'), 5000)), websocket_app)

@sio.event
def connect(sid, environ):
    print(f"Usuário {sid} conectado")
    # Adicionar o usuário à lista de conectados
    connected_users[sid] = {"username": "Anônimo"}  # Inicialmente, o nome do usuário é "Anônimo"
    update_connected_users()  # Atualizar a lista de usuários conectados para todos os clientes

@sio.event
def disconnect(sid):
    print(f"Usuário {sid} desconectado")
    # Remover o usuário da lista de conectados
    if sid in connected_users:
        del connected_users[sid]
    update_connected_users()  # Atualizar a lista de usuários conectados para todos os clientes

@sio.event
def set_username(sid, username):
    """Define o nome do usuário conectado"""
    if sid in connected_users:
        connected_users[sid]["username"] = username
    update_connected_users()  # Atualizar a lista de usuários conectados para todos os clientes

@sio.event
def send_message(sid, data):
    print(f"Dados recebidos: {data}")  # Debug: verifique os dados recebidos

    # Verifica se o campo 'user' está presente nos dados
    if "user" not in data:
        print("Erro: Campo 'user' não encontrado nos dados recebidos.")
        return

    # Carregar mensagens existentes
    messages = load_messages()

    # Adicionar a nova mensagem com o nome do usuário e a data/hora
    new_message = {
        "id": str(uuid.uuid4()),  # ID único para a mensagem
        "user": data["user"],  # Nome do usuário (obrigatório)
        "message": data.get("message", ""),  # Conteúdo da mensagem
        "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S")  # Data e hora
    }

    messages.append(new_message)

    # Salvar as mensagens no arquivo JSON
    save_messages(messages)

    # Reenviar a mensagem para todos os clientes, incluindo o nome do usuário
    sio.emit("receive_message", new_message)
    print(f"Mensagem enviada para todos os clientes: {new_message}")  # Debug

def update_connected_users():
    """Envia a lista de usuários conectados para todos os clientes"""
    users_list = [user["username"] for user in connected_users.values()]
    sio.emit("update_users", users_list)
    print(f"Usuários conectados atualizados: {users_list}")  # Debug

if __name__ == '__main__':
    start_websocket()
