#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from app.controllers.application import Application
from bottle import Bottle, route, run, request, static_file
from bottle import redirect, template, response
import json
import threading
import eventlet
from app.controllers.websocket_server import start_websocket 
import eventlet
from app.controllers.websocket_server  import app as ws_app
 # Importa o WebSocket

app = Bottle()
ctl = Application()

# Iniciar WebSocket em uma thread separada
# websocket_thread = threading.Thread(target=start_websocket, daemon=True)
# websocket_thread.start()

import threading
from app.controllers.websocket_server import start_websocket

websocket_thread = threading.Thread(target=start_websocket, daemon=True)
websocket_thread.start()

#-----------------------------------------------------------------------------
# Rotas:

@app.route('/static/<filepath:path>')
def serve_static(filepath):
    return static_file(filepath, root='./app/static')

@app.route('/helper')
def helper(info=None):
    return ctl.render('helper')

@app.route('/register', method='POST')
def register():
    username = request.forms.get('username')
    email = request.forms.get('email')  # Captura o e-mail
    password = request.forms.get('password')
    confirm_password = request.forms.get('confirm_password')

    # Verifica se as senhas coincidem
    if password != confirm_password:
        response.status = 400
        return json.dumps({"success": False, "message": "As senhas não coincidem!"})

    # Verifica se o e-mail já está cadastrado
    if ctl.is_user_registered(email):
        response.status = 400
        return json.dumps({"success": False, "message": "E-mail já cadastrado!"})

    # Registra o novo usuário
    resultado = ctl.register_user(username, email, password)
    if resultado["success"]:
        # Retorna uma resposta JSON com a URL de redirecionamento
        return json.dumps({"success": True, "redirect": "/portal"})
    else:
        response.status = 400
        return json.dumps({"success": False, "message": resultado["message"]})
    
@app.route('/register', method='GET')
def show_register():
    return template('app/views/html/register')

@app.route('/')
def root():
#Redireciona para a página de portal (login)
    redirect('/portal')

@app.route('/portal', method='GET')
def login():
    return ctl.render('portal')

@app.route('/portal', method='POST')
def action_portal():
    email = request.forms.get('email')
    password = request.forms.get('password')

    result = ctl.authenticate_user(email, password)
    if result:
        session_id, username = result
        response.set_cookie('session_id', session_id, httponly=True, secure=True, max_age=3600)
        return json.dumps({"success": True, "redirect": "/gerenciamento"})
    else:
        response.status = 401  
        return json.dumps({"success": False, "message": "Usuário ou senha incorretos!"})

@app.route('/logout', method='POST')
def logout():
    ctl.logout_user()
    response.delete_cookie('session_id')
    redirect('/portal')


@app.route('/cadastrar_livro', method=['GET', 'POST'])
def cadastrar_livro():
    if request.method == 'GET':
        return template("app/views/html/cadastrar_livro")  # Sem extensão ".tpl"

    elif request.method == 'POST':
        response.content_type = 'application/json'

        title = request.forms.get('title')
        author = request.forms.get('author')
        publisher = request.forms.get('publisher')
        year = request.forms.get('year')
        isbn = request.forms.get('isbn')

        new_book = ctl.register_book(title, author, publisher, year, isbn)

        if new_book["success"]:
            return json.dumps({"success": True, "message": "Livro cadastrado com sucesso!"})
        else:
            response.status = 400
            return json.dumps({"success": False, "message": new_book["message"]})


@app.route('/ver_livros', method='GET')
def ver_livros():
    books = ctl.get_books()
    return template("app/views/html/ver_livros", books=books)  # Renderiza o template

@app.route('/ver_usuarios', method='GET')
def ver_usuarios():
    usuarios = ctl.get_users()
    return template("app/views/html/ver_usuarios", usuarios=usuarios)  # Renderiza o template


@app.route('/gerenciamento', method='GET')
def gerenciamento():
    session_id = ctl.get_session_id()
    
    if not session_id or not ctl.validate_session(session_id):
        redirect('/portal')  # Redireciona para login se a sessão não for válida

    # Obter o usuário logado
    current_user = ctl.get_current_user(session_id)
    if not current_user:
        redirect('/portal')  # Redireciona se o usuário não for encontrado

    books = ctl.get_books()
    usuarios = ctl.get_users()

    # Passar o usuário logado para o template
    return template('app/views/html/gerenciamento', books=books, usuarios=usuarios, current_user=current_user)


@app.route('/emprestar_livro', method=['GET', 'POST'])
def emprestar_livro():
    if request.method == 'GET':
        return template("app/views/html/emprestar_livro")  # Renderiza o template

    try:
        data = request.json
        email = data.get('email') if data else None
        book_id = data.get('book_id') if data else None
    except Exception as e:
        book_id = None

    if not email:  # Tenta pegar do formulário se JSON não funcionar
        form_data = request.forms.decode()  # Decodifica corretamente os valores
        email = form_data.get('user_email')  # Confirme o nome do campo no HTML
        book_id = form_data.get('book_id')

    if not email or not book_id:
        response.status = 400
        return json.dumps({"success": False, "message": "Email ou livro inválido!"})

    resultado = ctl.register_loan(email, book_id)

    if resultado["success"]:
        return json.dumps({"success": True, "message": resultado["message"]})
    else:
        response.status = 400
        return json.dumps({"success": False, "message": resultado["message"]})


@app.route('/ver_emprestimos')
def ver_emprestimos():
    emprestimos = ctl.get_loans()  # Certifique-se de estar chamando o método correto
    return template('app/views/html/emprestimos', emprestimos=emprestimos)


@app.route('/devolver_livro', method='POST')
def devolver_livro():
    try:
        data = request.json
        loan_id = data.get('loan_id') if data else None
        return_date = data.get('return_date') if data else None
    except Exception as e:
        loan_id = None
        return_date = None

    if not loan_id or not return_date:
        response.status = 400
        return json.dumps({"success": False, "message": "ID do empréstimo ou data de devolução inválidos!"})

    resultado = ctl.return_book(loan_id, return_date)

    if resultado["success"]:
        return json.dumps({"success": True, "message": resultado["message"]})
    else:
        response.status = 400
        return json.dumps({"success": False, "message": resultado["message"]})

@app.route('/devolucao', method='GET')
def devolucao():
    emprestimos = ctl.get_loans()  # Pegando os empréstimos
    return template('app/views/html/devolucao', emprestimos=emprestimos)
    

@app.route('/historico_devolucoes', method='GET')
def historico_devolucoes():
    historico = ctl.get_returned_loans()
    return template('app/views/html/historico_devolucoes', historico=historico)


@app.route('/perfil', method='GET')
def perfil():
    session_id = ctl.get_session_id()
    user = ctl.get_current_user(session_id)
    if not user:
        redirect('/portal')
    return template('app/views/html/perfil', user=user)

@app.route('/perfil', method='POST')
def atualizar_perfil():
    session_id = ctl.get_session_id()
    user = ctl.get_current_user(session_id)
    if not user:
        redirect('/portal')

    new_username = request.forms.get('username')
    new_email = request.forms.get('email')
    new_password = request.forms.get('password')
    confirm_password = request.forms.get('confirm_password')
    
    if new_password and new_password != confirm_password:
        response.status = 400
        return template('app/views/html/perfil', user=user, error="As senhas não coincidem!")

    result = ctl.update_user(session_id, new_username, new_email, new_password)
    if result["success"]:
        redirect('/gerenciamento')
    else:
        response.status = 400
        return template('app/views/html/perfil', user=user, error=result["message"])

@app.route('/perfil/excluir', method='POST')
def excluir_perfil():
    session_id = ctl.get_session_id()
    
    if not session_id or not ctl.validate_session(session_id):
        response.status = 401
        return json.dumps({"success": False, "message": "Usuário não autenticado!"})

    resultado = ctl.delete_user(session_id)

    if resultado["success"]:
        response.delete_cookie('session_id')
        return json.dumps({"success": True, "message": "Conta excluída com sucesso!", "redirect": "/portal"})
    else:
        response.status = 400
        return json.dumps({"success": False, "message": resultado["message"]})

@app.route('/get_username', method='GET')
def get_username():
    session_id = ctl.get_session_id()
    if not session_id or not ctl.validate_session(session_id):
        return json.dumps({"success": False, "message": "Usuário não autenticado!"})

    username = ctl.getUserName(session_id)
    return json.dumps({"success": True, "username": username})
@app.route('/get_messages', method='GET')
def get_messages():
    try:
        with open("app/controllers/db/websocket.json", "r") as file:
            messages = json.load(file)
            return json.dumps(messages)
    except (FileNotFoundError, json.JSONDecodeError):
        return json.dumps([])  # Retorna uma lista vazia se o arquivo não existir ou estiver vazio
#-----------------------------------------------------------------------------



if __name__ == '__main__':
    run(app, host='localhost', port=8080, debug=True)
