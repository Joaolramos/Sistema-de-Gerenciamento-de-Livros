const socket = io("http://localhost:5000", { transports: ["websocket"] });

// Obter o nome do usuário logado do template
const username = "{{ current_user.username }}";  // Acessa o atributo username do current_user
console.log("Usuário logado:", username);  // Debug: verifique se o nome está correto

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
    console.log("Conectado ao WebSocket!");
});

socket.on("receive_message", (data) => {
    console.log("Mensagem recebida:", data);  // Debug: verifique os dados recebidos

    // Exibir a mensagem com o nome do usuário e a data/hora
    const li = document.createElement("li");
    li.textContent = `${data.user} (${data.timestamp}): ${data.message}`;
    document.getElementById("messages").appendChild(li);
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