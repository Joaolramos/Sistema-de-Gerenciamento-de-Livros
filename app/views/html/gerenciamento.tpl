% rebase('app/views/html/layout', title='Visão geral', subtitle='Tudo o que acontece na sua biblioteca, em um só lugar.', active='painel')
<section class="welcome-banner">
    <div><h2>Olá, <span id="currentUsername">{{current_user.username}}</span>.</h2><p>Entre histórias e descobertas, mantenha cada livro no lugar certo.</p><a class="button" href="/emprestar_livro">Novo empréstimo</a></div>
    <div class="book-art" aria-hidden="true"><span></span><span></span><span></span></div>
</section>
<section class="stats-grid" aria-label="Resumo da biblioteca">
    % for label, count, detail, icon in [('Livros no acervo', len(books), 'Histórias para compartilhar', 'book'), ('Empréstimos ativos', len(emprestimos), 'Livros com nossos leitores', 'swap'), ('Leitores cadastrados', len(usuarios), 'Nossa comunidade', 'users'), ('Devoluções realizadas', len(historico), 'Leituras concluídas', 'history')]:
    <article class="stat-card"><div class="stat-label">{{label}}<svg aria-hidden="true"><use href="/static/img/icons.svg#{{icon}}"></use></svg></div><strong>{{count}}</strong><small>{{detail}}</small></article>
    % end
</section>
<div class="dashboard-grid">
    <section class="panel">
        <div class="panel-heading"><div><h2>Últimos livros cadastrados</h2><p>As novidades da sua estante.</p></div><a class="text-link" href="/ver_livros">Ver acervo</a></div>
        % if books:
        % for book in list(reversed(books))[:4]:
        <div class="book-row"><div class="book-cover" aria-hidden="true"><svg><use href="/static/img/icons.svg#book"></use></svg></div><div class="book-info"><strong>{{book['title']}}</strong><small>{{book['author']}} · {{book['year']}}</small></div><span class="badge {{'warning' if book['id'] in loaned_ids else 'success'}}">{{'Emprestado' if book['id'] in loaned_ids else 'Disponível'}}</span></div>
        % end
        % else:
        <div class="empty-state"><h3>Sua estante começa aqui</h3><p>Cadastre o primeiro livro para começar a organizar o acervo.</p></div>
        % end
        <div class="quick-actions"><a class="button secondary" href="/cadastrar_livro">Cadastrar livro</a><a class="button secondary" href="/devolucao">Registrar devolução</a></div>
    </section>
    <section class="panel chat-panel" aria-label="Chat da biblioteca">
        <div class="panel-heading"><div><h2>Conversa na biblioteca</h2><p>Um espaço para trocar ideias.</p></div><span id="chatStatus" class="chat-status" role="status">Conectando…</span></div>
        <div class="chat-users">Online: <ul id="connectedUsers"><li>aguardando conexão</li></ul></div>
        <ul id="messages" class="messages" aria-live="polite" aria-label="Mensagens"><li class="chat-empty" id="chatEmpty">Nenhuma mensagem por aqui. Comece a conversa!</li></ul>
        <form id="chatForm" class="chat-form"><label class="sr-only" for="messageInput">Sua mensagem</label><input id="messageInput" placeholder="Escreva uma mensagem…" autocomplete="off" maxlength="2000" required><button type="submit" id="sendMessageButton" disabled>Enviar</button></form>
        <p id="chatError" class="alert chat-error" role="status" hidden></p>
    </section>
</div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/socket.io/4.5.4/socket.io.js" defer></script>
<script src="/static/js/chat.js" defer></script>
