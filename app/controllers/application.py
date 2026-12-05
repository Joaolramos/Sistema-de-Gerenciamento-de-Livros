from bottle import template, redirect, request
from app.controllers.data_record import DataRecord
from app.controllers.books_data_record import BookDataRecord
class Application:

    def __init__(self):
        self.pages = {
            'pagina': self.pagina,
            'helper': self.helper,
            'portal': self.portal,
     


        }
        #adaptador de banco de dados
        self.__model = DataRecord()
        self.__book_model = BookDataRecord()
        self.__current_username= None
        

    def render(self, page, parameter=None):
        content = self.pages.get(page, self.helper)
        if not parameter:
            return content()
        else:
            return content(parameter)
        
    def get_session_id(self):
        return request.get_cookie('session_id')

    def helper(self):
        return template('app/views/html/helper')
    
    def is_user_registered(self, email):
        """Verifica se o e-mail já está cadastrado no banco de dados."""
        return self.__model.user_exists(email)



    def register_user(self, username, email, password):
        """Registra um novo usuário no sistema."""
        return self.__model.cadastrar_usuario(username, email, password)


    def portal(self):
        return template('app/views/html/portal')

    def pagina(self,username=None):
        if self.is_authenticated(username):
            session_id = self.get_session_id()
            user = self.__model.getCurrentUser(session_id) or {}
            return template('app/views/html/pagina', current_user=user)
        else:
            return template('app/views/html/pagina', current_user=None)

    
    def is_authenticated(self, email):
        session_id = self.get_session_id()
        current_email = self.__model.getUserEmail(session_id)  # Chamando o método correto
        return email == current_email  # Comparação agora é entre e-mails


    def authenticate_user(self, email, password):
        session_id = self.__model.checkUser(email, password)
        if session_id:
            self.logout_user()
            self.__current_username = self.__model.getUserName(session_id)
            return session_id, self.__current_username
        return None

    def logout_user(self):
        self.__current_username= None
        session_id = self.get_session_id()
        if session_id:
            self.__model.logout(session_id)

    def register_book(self, title, author, publisher, year, isbn):
        result = self.__book_model.cadastrar_livro(title, author, publisher, year, isbn)
        return result  # Retorna o dicionário com "success" e "message"

    def get_books(self):
        return self.__book_model.listar_livros()
    
    def get_users(self):
        return self.__model.get_all_users()  # Método para listar todos os usuários

    def validate_session(self, session_id):
        return self.__model.getUserName(session_id) is not None

    def register_loan(self, user_id, book_id):
        """Registra um novo empréstimo no sistema."""
        return self.__book_model.cadastrar_emprestimo(user_id, book_id)

    def get_loans(self):
        #Retorna a lista de livros emprestados.
        return self.__book_model.listar_emprestimos()
    
    def return_book(self, loan_id, return_date):
        return self.__book_model.devolver_livro(loan_id, return_date)

    def get_returned_loans(self):
        return self.__book_model.listar_historico_devolucoes()

    def get_current_user(self, session_id):
        """Retorna os dados do usuário autenticado."""
        return self.__model.getCurrentUser(session_id)

    def update_user(self, session_id, username, email, password):
        """Atualiza os dados do usuário autenticado."""
        return self.__model.update_user(session_id, username, email, password)

    def delete_user(self, session_id):
        """Exclui a conta do usuário autenticado."""
        return self.__model.delete_user(session_id)


