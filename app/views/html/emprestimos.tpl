% rebase('app/views/html/layout', title='Empréstimos em andamento', subtitle='Acompanhe os livros que estão nas mãos dos leitores.', active='emprestimos')
<section class="panel" aria-labelledby="emprestimos-heading">
    <div class="panel-heading">
        <div>
            <h2 id="emprestimos-heading">Empréstimos ativos <span class="badge muted">{{len(emprestimos)}}</span></h2>
            <p class="help">Registre a devolução quando o livro voltar para a biblioteca.</p>
        </div>
        <a class="button" href="/emprestar_livro">Novo empréstimo <span aria-hidden="true">+</span></a>
    </div>
    % if emprestimos:
    <div class="toolbar">
        <label class="field" for="buscar-emprestimos">
            <span>Buscar empréstimo</span>
            <input class="search-input" id="buscar-emprestimos" type="search" placeholder="Livro ou e-mail do leitor…" data-filter="emprestimos-lista" aria-label="Buscar empréstimos por livro ou e-mail do leitor">
        </label>
        <a class="text-link" href="/historico_devolucoes">Ver histórico de devoluções</a>
    </div>
    <div class="table-wrap" tabindex="0" role="region" aria-label="Empréstimos ativos">
        <table class="data-table">
            <thead>
                <tr><th scope="col">Livro</th><th scope="col">Leitor</th><th scope="col">Emprestado em</th><th scope="col">Status</th><th scope="col">Ação</th></tr>
            </thead>
            <tbody id="emprestimos-lista">
                % for emprestimo in emprestimos:
                % book = books_by_id.get(emprestimo['book_id'], {})
                <tr data-search="{{book.get('title', '')}} {{book.get('author', '')}} {{emprestimo.get('user_email', '')}} {{emprestimo['book_id']}}">
                    <td data-label="Livro"><span class="row-title">{{book.get('title') or 'Livro não encontrado no acervo'}}</span><span class="help">{{book.get('author') or emprestimo['book_id']}}</span></td>
                    <td data-label="Leitor">{{emprestimo.get('user_email') or 'Leitor não informado'}}</td>
                    <td data-label="Emprestado em">{{emprestimo.get('loan_date') or 'Data não informada'}}</td>
                    <td data-label="Status"><span class="badge warning">Em andamento</span></td>
                    <td data-label="Ação"><a class="text-link" href="/devolucao?loan_id={{emprestimo['loan_id']}}" aria-label="Devolver {{book.get('title') or 'livro'}}">Devolver</a></td>
                </tr>
                % end
            </tbody>
        </table>
    </div>
    <p class="empty-state" data-filter-empty="emprestimos-lista" role="status" hidden>Nenhum empréstimo encontrado. Tente buscar pelo livro ou e-mail do leitor.</p>
    % else:
    <div class="empty-state">
        <h3>Nenhum empréstimo em andamento</h3>
        <p>Escolha um livro do acervo e registre a próxima leitura.</p>
        <a class="button secondary" href="/ver_livros">Explorar o acervo</a>
    </div>
    % end
</section>
