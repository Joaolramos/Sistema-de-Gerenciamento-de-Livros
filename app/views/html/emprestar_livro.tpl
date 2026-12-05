% rebase('app/views/html/layout', title='Novo empréstimo', subtitle='Coloque uma boa leitura em circulação.', active='emprestimos', auth=False)
<section class="panel">
    <div class="panel-heading">
        <div>
            <h2>Escolha o leitor e o livro</h2>
            <p class="muted">A lista mostra apenas os exemplares disponíveis.</p>
        </div>
        <a class="text-link" href="/ver_emprestimos">Ver empréstimos</a>
    </div>
    % if not usuarios:
    <div class="empty-state">
        <h3>A biblioteca precisa de leitores</h3>
        <p>Cadastre um usuário para registrar o primeiro empréstimo.</p>
        <a class="button secondary" href="/register">Cadastrar usuário</a>
    </div>
    % end
    % if not books:
    <div class="empty-state">
        <h3>Nenhum livro disponível agora</h3>
        <p>Adicione um exemplar ao acervo ou registre a devolução de um livro emprestado.</p>
        <div class="form-actions">
            <a class="button secondary" href="/cadastrar_livro">Cadastrar livro</a>
            <a class="text-link" href="/devolucao">Registrar devolução</a>
        </div>
    </div>
    % end
    <form method="post" action="/emprestar_livro" data-ajax data-json data-next="/ver_emprestimos">
        <div class="form-grid">
            <div class="field">
                <label for="user_email">Leitor</label>
                <select id="user_email" name="email" required>
                    <option value="" disabled selected>Selecione um leitor</option>
                    % for usuario in usuarios:
                    <option value="{{usuario['email']}}">{{usuario['username']}} · {{usuario['email']}}</option>
                    % end
                </select>
            </div>
            <div class="field">
                <label for="book_id">Livro disponível</label>
                <select id="book_id" name="book_id" required>
                    <option value="" disabled selected>Selecione um livro</option>
                    % for book in books:
                    <option value="{{book['id']}}">{{book['title']}} · {{book['author']}}</option>
                    % end
                </select>
            </div>
        </div>
        <p class="help">O empréstimo será registrado com a data de hoje.</p>
        <p class="alert" data-feedback role="status" hidden></p>
        <div class="form-actions">
            % if books and usuarios:
            <button class="button" type="submit">Registrar empréstimo</button>
            % else:
            <button class="button" type="submit" disabled>Registrar empréstimo</button>
            % end
            <a class="button secondary" href="/ver_emprestimos">Cancelar</a>
        </div>
    </form>
</section>
