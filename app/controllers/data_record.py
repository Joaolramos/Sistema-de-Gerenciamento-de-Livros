from app.models.user_account import UserAccount
import json
import uuid


class DataRecord():
    """Banco de dados JSON para o recurso Usuários"""

    def __init__(self):
        self.__user_accounts = []
        self.__authenticated_users = {}
        self.read()

    def read(self):
        """Carrega usuários do banco de dados JSON"""
        try:
            with open("app/controllers/db/user_accounts.json", "r") as arquivo_json:
                user_data = json.load(arquivo_json)
                self.__user_accounts = [
                    UserAccount(
                        data["username"], 
                        data.get("email", ""),  # Usa "" caso não tenha e-mail
                        data["password"]
                    ) 
                    for data in user_data
                ]
        except (FileNotFoundError, json.JSONDecodeError):
            # Se não houver arquivo ou JSON inválido, cria um usuário Guest
            self.__user_accounts.append(UserAccount('Guest', 'guest@email.com', '010101'))

    def save_users(self):
        """Salva usuários no banco de dados JSON"""
        with open("app/controllers/db/user_accounts.json", "w") as arquivo_json:
            user_data = [vars(user) for user in self.__user_accounts]
            json.dump(user_data, arquivo_json, indent=4)

    def cadastrar_usuario(self, username, email, password):
        """Cadastra um novo usuário no sistema"""
        if self.user_exists(email):
            return {"success": False, "message": "E-mail já cadastrado."}
        
        new_user = UserAccount(username, email, password)
        self.__user_accounts.append(new_user)
        self.save_users()
        return {"success": True, "message": "Usuário cadastrado com sucesso!"}

    def checkUser(self, email, password):
        for user in self.__user_accounts:
            print(f"Tentando autenticar: {email} - {password}")  # Debug
            print(f"Usuário salvo: {user.email} - {user.password}")  # Debug
            if user.email == email and user.password == password:
                session_id = str(uuid.uuid4())  
                self.__authenticated_users[session_id] = user
                return session_id  
        return None


    def getCurrentUser(self, session_id):
        """Retorna o usuário logado com base no ID da sessão"""
        return self.__authenticated_users.get(session_id)

    def getUserEmail(self, session_id):
        """Retorna o e-mail do usuário logado"""
        user = self.__authenticated_users.get(session_id)
        return user.email if user else None

    def getUserSessionId(self, email):
        """Retorna o ID da sessão de um usuário pelo e-mail"""
        for session_id, user in self.__authenticated_users.items():
            if user.email == email:
                return session_id
        return None  

    def logout(self, session_id):
        """Remove um usuário da sessão ativa"""
        self.__authenticated_users.pop(session_id, None)

    def user_exists(self, email):
        """Verifica se um usuário já existe no banco de dados pelo e-mail"""
        return any(user.email == email for user in self.__user_accounts)

    def get_all_users(self):
        """Retorna todos os usuários cadastrados no sistema"""
        return [{"username": user.username, "email": user.email} for user in self.__user_accounts]
    
    def getUserName(self, session_id):
        """Retorna o nome do usuário autenticado com base no ID de sessão"""
        if session_id in self.__authenticated_users:
            return self.__authenticated_users[session_id].username
        return None

    def update_user(self, session_id, username, email, password):
        """Atualiza os dados do usuário autenticado."""
        user = self.__authenticated_users.get(session_id)
        if not user:
            return {"success": False, "message": "Usuário não encontrado!"}

        if email != user.email and self.user_exists(email):
            return {"success": False, "message": "E-mail já cadastrado!"}

        user.username = username
        user.email = email
        user.password = password
        self.save_users()
        return {"success": True, "message": "Perfil atualizado com sucesso!"}

    def delete_user(self, session_id):
        """Exclui o usuário autenticado."""
        user = self.__authenticated_users.pop(session_id, None)
        if not user:
            return {"success": False, "message": "Usuário não encontrado!"}

        self.__user_accounts = [u for u in self.__user_accounts if u.email != user.email]
        self.save_users()
        return {"success": True, "message": "Conta excluída com sucesso!"}
