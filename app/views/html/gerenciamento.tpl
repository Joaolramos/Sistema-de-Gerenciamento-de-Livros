<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gerenciamento</title>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/socket.io/4.5.4/socket.io.js"></script>
</head>
<body>
    <h1>Gerenciamento</h1>

    <!-- Mensagem de boas-vindas -->
    <h2>Bem-vindo ao Sistema da Biblioteca, <span id="currentUsername">{{ current_user.username }}</span>!</h2>

    <!-- Botões de navegação -->
    <button onclick="window.location.href='/cadastrar_livro'">Cadastrar Livro</button>
    <button onclick="window.location.href='/ver_livros'">Ver Livros</button>
    <button onclick="window.location.href='/ver_usuarios'">Ver Usuários</button>
    <button onclick="window.location.href='/emprestar_livro'">Realizar Empréstimo</button>
    <button onclick="window.location.href='/ver_emprestimos'">Ver Empréstimos</button>
    <button onclick="window.location.href='/devolucao'">Devolver Livro</button>
    <button onclick="window.location.href='/perfil'">Meu Perfil</button>
    <button onclick="logout()">Logout</button>

    <h2>Chat em tempo real</h2>
    <div style="display: flex;">
        <div style="flex: 3;">
            <input type="text" id="messageInput" placeholder="Digite uma mensagem">
            <button onclick="sendMessage()">Enviar</button>
            <ul id="messages"></ul> <!-- Lista para exibir as mensagens -->
        </div>
        <div style="flex: 1; margin-left: 20px;">
            <h3>Usuários Conectados</h3>
            <ul id="connectedUsers"></ul> <!-- Lista para exibir os usuários conectados -->
        </div>
    </div>

    <!-- Script para o WebSocket -->
    <script>
        const socket = io("http://localhost:5000", { transports: ["websocket"] });

        // Obter o nome do usuário logado do template
        const username = document.getElementById("currentUsername").textContent;  // Acessa o atributo username do current_user
        console.log("Usuário logado:", username);  // Debug: verifique se o nome está correto

        // Notificar o servidor sobre o nome do usuário conectado

        // Função para carregar as mensagens salvas
        async function loadMessages() {
            try {
                const response = await fetch('/get_messages');  // Rota para obter as mensagens salvas
                const messages = await response.json();
                console.log("Mensagens carregadas:", messages);  // Debug: verifique as mensagens carregadas

                // Exibir as mensagens no chat
                const messagesList = document.getElementById("messages");
                messages.forEach(msg => {
                    const li = document.createElement("li");
                    li.textContent = `${msg.user} (${msg.timestamp}): ${msg.message}`;
                    messagesList.appendChild(li);
                });
            } catch (error) {
                console.error("Erro ao carregar mensagens:", error);
            }
        }

        // Carregar as mensagens ao abrir a página
        loadMessages();

        socket.on("connect", () => {
            socket.emit("set_username", username);
            console.log("Conectado ao WebSocket!");
        });

        socket.on("receive_message", (data) => {
            console.log("Mensagem recebida:", data);  // Debug: verifique os dados recebidos

            // Exibir a mensagem com o nome do usuário e a data/hora
            const li = document.createElement("li");
            li.textContent = `${data.user} (${data.timestamp}): ${data.message}`;
            document.getElementById("messages").appendChild(li);
        });

        socket.on("update_users", (users) => {
            console.log("Usuários conectados:", users);  // Debug: verifique a lista de usuários
            const usersList = document.getElementById("connectedUsers");
            usersList.innerHTML = "";  // Limpar a lista atual

            // Exibir os usuários conectados
            users.forEach(user => {
                const li = document.createElement("li");
                li.textContent = user;
                usersList.appendChild(li);
            });
        });

        function sendMessage() {
            const messageInput = document.getElementById("messageInput");
            const message = messageInput.value;
            if (message.trim() === "") return;  // Não enviar mensagens vazias

            // Enviar o nome do usuário logado e a mensagem
            socket.emit("send_message", { user: username, message: message });

            messageInput.value = "";  // Limpar o campo de entrada
        }

        function logout() {
            fetch('/logout', { method: 'POST' })
                .then(() => window.location.href = '/portal')
                .catch(err => alert('Erro ao fazer logout: ' + err));
        }
    </script>
</body>
</html>