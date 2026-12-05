document.addEventListener('DOMContentLoaded', () => {
    const status = document.getElementById('chatStatus');
    const error = document.getElementById('chatError');
    const button = document.getElementById('sendMessageButton');
    const input = document.getElementById('messageInput');
    const messages = document.getElementById('messages');
    const username = document.getElementById('currentUsername').textContent;
    const seen = new Set();
    const showError = text => { error.textContent = text; error.hidden = false; };
    const appendMessage = data => {
        if (data.id && seen.has(data.id)) return;
        if (data.id) seen.add(data.id);
        const empty = document.getElementById('chatEmpty');
        if (empty) empty.hidden = true;
        const item = document.createElement('li');
        item.className = 'message' + (data.user === username ? ' own' : '');
        const author = document.createElement('strong');
        author.textContent = data.user;
        const time = document.createElement('time');
        time.textContent = data.timestamp || '';
        const text = document.createElement('p');
        text.textContent = data.message;
        item.append(author, time, text);
        messages.append(item);
        messages.scrollTop = messages.scrollHeight;
    };
    // Carrega o histórico mesmo se o cliente de chat não estiver disponível.
    const history = fetch('/get_messages').then(response => response.json()).then(data => data.forEach(appendMessage)).catch(() => showError('Não foi possível carregar o histórico.'));
    if (typeof io === 'undefined') {
        status.textContent = 'Indisponível';
        showError('O chat não carregou. Verifique sua conexão com a internet e atualize a página.');
        return;
    }
    const socket = io(`${window.location.protocol}//${window.location.hostname}:5000`, {transports: ['websocket']});
    socket.on('connect', () => {
        socket.emit('set_username', username);
        status.textContent = 'Conectado';
        status.classList.add('connected');
        button.disabled = false;
        error.hidden = true;
    });
    socket.on('disconnect', () => {
        status.textContent = 'Reconectando…';
        status.classList.remove('connected');
        button.disabled = true;
    });
    socket.on('connect_error', () => {
        status.textContent = 'Sem conexão';
        button.disabled = true;
        showError('O chat está sem conexão. Tentando reconectar…');
    });
    socket.on('receive_message', data => { history.then(() => appendMessage(data)); });
    socket.on('update_users', users => {
        const list = document.getElementById('connectedUsers');
        list.replaceChildren();
        users.forEach(name => {
            const item = document.createElement('li');
            item.textContent = name;
            list.append(item);
        });
    });
    document.getElementById('chatForm').addEventListener('submit', event => {
        event.preventDefault();
        if (!socket.connected || !input.value.trim()) return;
        socket.emit('send_message', {user: username, message: input.value.trim()});
        input.value = '';
        input.focus();
    });
});
