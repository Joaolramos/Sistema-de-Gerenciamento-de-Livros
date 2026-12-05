<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Perfil do Usuário</title>
</head>
<body>
    <h1>Perfil do Usuário</h1>
    % if defined('error'):
    <p role="alert">{{error}}</p>
    % end
    
    <p><strong>Nome:</strong> {{user.username}}</p>
    <p><strong>E-mail:</strong> {{user.email}}</p>
    
    <form id="updateProfileForm">
        <label for="username">Novo Nome:</label>
        <input type="text" id="username" name="username" value="{{user.username}}" required>
        
        <label for="email">Novo E-mail:</label>
        <input type="email" id="email" name="email" value="{{user.email}}" required>
        
        <label for="password">Nova Senha:</label>
        <input type="password" id="password" name="password">
        
        <label for="confirmPassword">Confirme a Nova Senha:</label>
        <input type="password" id="confirmPassword" name="confirm_password">
        
        <button type="submit">Salvar</button>
    </form>

    <form id="deleteProfileForm">
        <button type="submit">Excluir Conta</button>
    </form>

    <script>
        document.getElementById('updateProfileForm').addEventListener('submit', async function(event) {
            event.preventDefault();
            const formData = new FormData(this);

            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;

            if (password && password !== confirmPassword) {
                alert("As senhas não coincidem.");
                return;
            }

            try {
                const response = await fetch('/perfil', {
                    method: 'POST',
                    body: formData
                });

                const contentType = response.headers.get("content-type");

                if (response.redirected) {
                    window.location.href = response.url;
                } else if (contentType && contentType.includes("application/json")) {
                    const data = await response.json();
                    if (data.success) {
                        window.location.href = "/gerenciamento";
                    } else {
                        alert(data.message);
                    }
                } else {
                    const html = await response.text();
                    document.documentElement.innerHTML = html;
                }
            } catch (error) {
                alert("Erro ao atualizar perfil: " + error);
            }
        });

        document.getElementById('deleteProfileForm').addEventListener('submit', async function(event) {
            event.preventDefault();

            if (!confirm("Tem certeza de que deseja excluir sua conta? Esta ação não pode ser desfeita.")) {
                return;
            }

            try {
                const response = await fetch('/perfil/excluir', {
                    method: 'POST'
                });

                const data = await response.json();
                alert(data.message);

                if (data.success) {
                    window.location.href = data.redirect;
                }
            } catch (error) {
                alert("Erro ao excluir conta: " + error);
            }
        });
    </script>
    <!-- Botão de voltar -->
    <button onclick="window.location.href='/gerenciamento'">Voltar</button>
</body>
</html>
