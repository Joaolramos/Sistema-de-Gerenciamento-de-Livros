class UserAccount:
    def __init__(self, username, email, password):
        self.username = username
        self.email = email
        self.password = password

class SuperAccount(UserAccount):

    def __init__(self, username, email, password, permissions=None):

        super().__init__(username, email, password)
        self.permissions= permissions
        if not permissions:
            self.permissions= ['user']

    def isAdmin(self):
        return 'admin' in self.permissions
