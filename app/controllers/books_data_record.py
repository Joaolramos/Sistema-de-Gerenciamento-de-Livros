import json
import uuid
from datetime import datetime

class BookDataRecord:
    """Gerencia o cadastro e exibição de livros, além dos empréstimos."""
    
    def __init__(self):
        self.__books = []
        self.__loans = []
        self.read_books()
        self.read_loans()
    
    def read_books(self):
        """Carrega os livros do banco de dados JSON."""
        try:
            with open("app/controllers/db/books.json", "r") as file:
                self.__books = json.load(file)
        except FileNotFoundError:
            self.__books = []

    def read_loans(self):
        """Carrega os empréstimos do banco de dados JSON e adiciona return_date=None se não existir"""
        try:
            with open("app/controllers/db/loans.json", "r") as file:
                content = file.read().strip()

                if not content:
                    self.__loans = []
                else:
                    self.__loans = json.loads(content)

                    # Adiciona return_date=None caso o campo não exista
                    for loan in self.__loans:
                        if "return_date" not in loan:
                            loan["return_date"] = None

                    # Salva de volta para garantir que o JSON esteja atualizado
                    self.save_loans()

        except (FileNotFoundError, json.JSONDecodeError):
            self.__loans = []

        print("Empréstimos carregados:", self.__loans)  # Debug para verificar os dados


    def save_books(self):
        """Salva os livros no banco de dados JSON."""
        with open("app/controllers/db/books.json", "w") as file:
            json.dump(self.__books, file, indent=4)

    def save_loans(self):
        """Salva os empréstimos no banco de dados JSON."""
        with open("app/controllers/db/loans.json", "w") as file:
            json.dump(self.__loans, file, indent=4)

    def cadastrar_livro(self, title, author, publisher, year, isbn):
        """Adiciona um novo livro ao banco de dados."""
        if not self.__validar_titulo_e_autor(title) or not self.__validar_titulo_e_autor(author):
            return {"success": False, "message": "Título e Autor devem conter apenas letras e espaços."}
        
        if not self.__validar_ano(year):
            return {"success": False, "message": "Ano inválido."}
        
        new_book = {
            "id": str(uuid.uuid4()),
            "title": title,
            "author": author,
            "publisher": publisher,
            "year": year,
            "isbn": isbn
        }
        
        self.__books.append(new_book)
        self.save_books()
        return {"success": True, "message": "Livro cadastrado com sucesso!"}

    def listar_livros(self):
        """Retorna a lista de livros cadastrados."""
        return self.__books

    def cadastrar_emprestimo(self, user_email, book_id):
        """Registra um empréstimo de livro para um usuário identificado pelo e-mail."""

        # Verifica se o livro existe
        if not any(book["id"] == book_id for book in self.__books):
            return {"success": False, "message": "Livro não encontrado."}

        # Verifica se o livro já está emprestado
        if any(loan["book_id"] == book_id and loan["return_date"] is None for loan in self.__loans):
            return {"success": False, "message": "Livro já emprestado."}

        # Criação do novo empréstimo
        new_loan = {
            "loan_id": str(uuid.uuid4()),
            "user_email": user_email,
            "book_id": book_id,
            "loan_date": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            "return_date": None  # Adiciona o campo return_date como None
        }

        self.__loans.append(new_loan)
        self.save_loans()
        return {"success": True, "message": "Empréstimo registrado com sucesso!"}



    def listar_emprestimos(self):
        """Retorna a lista de empréstimos que ainda não foram devolvidos."""
        return [loan for loan in self.__loans if loan["return_date"] is None]


    def __validar_titulo_e_autor(self, texto):
        """Valida se o título ou autor contém apenas letras e espaços."""
        return texto.replace(' ', '').isalpha()

    def __validar_ano(self, ano):
        """Verifica se o ano é um número válido e não está no futuro."""
        try:
            ano_int = int(ano)
            return 0 < ano_int <= datetime.now().year
        except ValueError:
            return False

    def devolver_livro(self, loan_id, return_date):
        """Registra a devolução de um livro pelo ID do empréstimo"""
        for loan in self.__loans:
            if loan["loan_id"] == loan_id:
                if loan["return_date"] is None:
                    loan["return_date"] = return_date
                    self.save_loans()
                    return {"success": True, "message": "Livro devolvido com sucesso!"}
                else:
                    return {"success": False, "message": "O livro já foi devolvido anteriormente!"}
        
        return {"success": False, "message": "Empréstimo não encontrado!"}

    def listar_historico_devolucoes(self):
        return [loan for loan in self.__loans if loan.get("return_date") is not None]

