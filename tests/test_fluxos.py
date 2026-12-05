"""Testes HTTP/WSGI com uma cópia temporária e dados fictícios."""
import importlib.util
import io
import json
import os
from html.parser import HTMLParser
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from urllib.parse import urlencode, urlsplit
from wsgiref.util import setup_testing_defaults
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]


class FluxosTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original_cwd = Path.cwd()
        cls.temp = tempfile.TemporaryDirectory()
        cls.folder = Path(cls.temp.name)
        shutil.copytree(ROOT / 'app', cls.folder / 'app',
                        ignore=shutil.ignore_patterns('*.json', '__pycache__'))
        shutil.copy(ROOT / 'route.py', cls.folder / 'route.py')
        sys.path.insert(0, str(cls.folder))
        spec = importlib.util.spec_from_file_location('test_route', cls.folder / 'route.py')
        cls.route = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.route)

    @classmethod
    def tearDownClass(cls):
        os.chdir(cls.original_cwd)
        sys.path.remove(str(cls.folder))
        cls.temp.cleanup()

    def setUp(self):
        # Cada teste começa com dados vazios dentro da cópia temporária.
        for data_file in (self.folder / 'app/controllers/db').glob('*.json'):
            data_file.unlink()
        self.route.ctl = self.route.Application()

    def request(self, path, method='GET', data=None, cookie='', as_json=False):
        body = (json.dumps(data) if as_json else urlencode(data or {})).encode()
        url = urlsplit(path)
        environ = {}
        setup_testing_defaults(environ)
        environ.update(PATH_INFO=url.path, QUERY_STRING=url.query,
                       REQUEST_METHOD=method, SERVER_PROTOCOL="HTTP/1.1",
                       CONTENT_LENGTH=str(len(body)),
                       CONTENT_TYPE='application/json' if as_json else 'application/x-www-form-urlencoded',
                       HTTP_COOKIE=cookie, **{'wsgi.input': io.BytesIO(body)})
        result = {}
        def start_response(status, headers, exc_info=None):
            result.update(status=int(status.split()[0]), headers=dict(headers))
        response = self.route.app(environ, start_response)
        try:
            result['body'] = b''.join(response).decode()
        finally:
            if hasattr(response, 'close'):
                response.close()
        return result

    def assert_page_links_work(self, page, cookie):
        class Links(HTMLParser):
            def __init__(self):
                super().__init__()
                self.paths = set()

            def handle_starttag(self, tag, attrs):
                href = dict(attrs).get('href', '')
                if tag == 'a' and href.startswith('/') and not href.startswith('//'):
                    self.paths.add(href)

        result = self.request(page, cookie=cookie)
        self.assertEqual(result['status'], 200, page)
        links = Links()
        links.feed(result['body'])
        for href in links.paths:
            with self.subTest(page=page, href=href):
                self.assertLess(self.request(href, cookie=cookie)['status'], 400)
        return result['body']

    def test_biblioteca(self):
        self.assertEqual(self.request('/portal')['status'], 200)
        self.assertEqual(self.request('/gerenciamento')['status'], 303)
        registration = dict(username='Aluno', email='aluno@example.com',
                            password='teste123', confirm_password='teste123')
        self.assertEqual(self.request('/register', 'POST', registration)['status'], 200)
        self.assertEqual(self.request('/register', 'POST', registration)['status'], 400)
        login = dict(email=registration['email'], password='teste123')
        self.assertEqual(self.request('/portal', 'POST', dict(email=login['email'], password='errada'))['status'], 401)
        result = self.request('/portal', 'POST', login)
        self.assertEqual(result['status'], 200)
        self.assertNotIn('; Secure', result['headers']['Set-Cookie'])
        cookie = result['headers']['Set-Cookie'].split(';')[0]
        for page in ['/gerenciamento', '/perfil', '/get_username', '/ver_livros',
                     '/ver_usuarios', '/emprestar_livro', '/ver_emprestimos',
                     '/cadastrar_livro', '/devolucao', '/historico_devolucoes',
                     '/register', '/helper', '/get_messages', '/static/css/portal.css']:
            with self.subTest(page=page):
                self.assertEqual(self.request(page, cookie=cookie)['status'], 200)
        book = dict(title='Dom Casmurro', author='Machado de Assis', publisher='Exemplo', year='1899', isbn='123')
        self.assertEqual(self.request('/cadastrar_livro', 'POST', {})['status'], 400)
        self.assertEqual(self.request('/cadastrar_livro', 'POST', book)['status'], 200)
        book_id = self.route.ctl.get_books()[0]['id']
        loan = dict(email=login['email'], book_id=book_id)
        self.assertEqual(self.request('/emprestar_livro', 'POST', loan, as_json=True)['status'], 200)
        self.assertEqual(self.request('/emprestar_livro', 'POST', loan, as_json=True)['status'], 400)
        loan_id = self.route.ctl.get_loans()[0]['loan_id']
        for page in ['/ver_livros', '/ver_emprestimos', '/devolucao']:
            self.assertEqual(self.request(page)['status'], 200)
        returned = dict(loan_id=loan_id, return_date='2026-12-05')
        self.assertEqual(self.request('/devolver_livro', 'POST', returned, as_json=True)['status'], 200)
        self.assertEqual(self.request('/devolver_livro', 'POST', returned, as_json=True)['status'], 400)
        self.assertEqual(len(self.route.ctl.get_loans()), 0)
        self.assertEqual(len(self.route.ctl.get_returned_loans()), 1)
        self.assertEqual(self.request('/historico_devolucoes')['status'], 200)
        profile = dict(username='Aluno Atualizado', email=login['email'], password='', confirm_password='')
        self.assertEqual(self.request('/perfil', 'POST', profile, cookie)['status'], 303)
        self.assertEqual(self.request('/logout', 'POST', cookie=cookie)['status'], 303)
        self.assertEqual(self.request('/gerenciamento', cookie=cookie)['status'], 303)
        result = self.request('/portal', 'POST', login)
        self.assertEqual(result['status'], 200, 'Senha deve permanecer após edição de nome')
        cookie = result['headers']['Set-Cookie'].split(';')[0]
        # Dados continuam disponíveis ao recarregar os controladores.
        from app.controllers.application import Application
        reloaded = Application()
        self.assertEqual(len(reloaded.get_books()), 1)
        self.assertEqual(len(reloaded.get_returned_loans()), 1)
        self.assertEqual(len(reloaded.get_users()), 1)
        self.assertEqual(self.request('/perfil/excluir', 'POST', cookie=cookie)['status'], 200)
        self.assertEqual(self.request('/portal', 'POST', login)['status'], 401)

    def test_chat_handlers(self):
        from app.controllers import websocket_server as chat
        with patch.object(chat.sio, 'emit') as emit:
            chat.connect('teste', {})
            chat.set_username('teste', 'Aluno')
            chat.send_message('teste', {'user': 'Aluno', 'message': 'Olá!'})
            self.assertEqual(chat.load_messages()[-1]['message'], 'Olá!')
            self.assertTrue(any(call.args[0] == 'receive_message' for call in emit.call_args_list))
            chat.disconnect('teste')
            self.assertNotIn('teste', chat.connected_users)

    def test_interface_unicode_e_navegacao(self):
        registration = dict(username='João Ficção', email='unicode@example.com',
                            password='senha-açúcar', confirm_password='senha-açúcar')
        self.assertEqual(self.request('/register', 'POST', registration)['status'], 200)
        self.assertEqual(self.route.ctl.get_users()[0]['username'], registration['username'])
        login = dict(email=registration['email'], password=registration['password'])
        result = self.request('/portal', 'POST', login)
        self.assertEqual(result['status'], 200)
        cookie = result['headers']['Set-Cookie'].split(';')[0]

        # Inclui links exibidos apenas quando as listas estão vazias.
        pages = ['/portal', '/register', '/gerenciamento', '/ver_livros',
                 '/ver_usuarios', '/emprestar_livro', '/ver_emprestimos',
                 '/devolucao', '/historico_devolucoes', '/perfil', '/cadastrar_livro']
        for page in pages:
            with self.subTest(empty_page=page):
                self.assert_page_links_work(page, cookie)

        book = dict(title='Introdução à Ciência', author='José Ficção',
                    publisher='Edição Acadêmica', year='2020', isbn='123456')
        result = self.request('/cadastrar_livro', 'POST', book)
        self.assertEqual(result['status'], 200, result['body'])
        saved = self.route.ctl.get_books()[0]
        for field in ['title', 'author', 'publisher']:
            self.assertEqual(saved[field], book[field])
        self.assertIn(book['title'], self.assert_page_links_work('/ver_livros', cookie))

        loan = dict(email=login['email'], book_id=saved['id'])
        self.assertEqual(self.request('/emprestar_livro', 'POST', loan, as_json=True)['status'], 200)
        for page in ['/ver_livros', '/ver_emprestimos', '/devolucao', '/gerenciamento']:
            with self.subTest(loan_page=page):
                self.assertIn(book['title'], self.assert_page_links_work(page, cookie))
        # Um exemplar emprestado deixa de aparecer no seletor de livros disponíveis.
        self.assertNotIn(book['title'], self.request('/emprestar_livro', cookie=cookie)['body'])
        loan_id = self.route.ctl.get_loans()[0]['loan_id']
        returned = dict(loan_id=loan_id, return_date='2026-12-05')
        self.assertEqual(self.request('/devolver_livro', 'POST', returned, as_json=True)['status'], 200)
        self.assertIn(book['title'], self.assert_page_links_work('/historico_devolucoes', cookie))
        self.assertIn(book['title'], self.request('/emprestar_livro', cookie=cookie)['body'])

        profile = dict(username='João Atualização', email=login['email'], password='', confirm_password='')
        self.assertEqual(self.request('/perfil', 'POST', profile, cookie)['status'], 303)
        self.assertIn(profile['username'], self.request('/perfil', cookie=cookie)['body'])


if __name__ == '__main__':
    unittest.main()
