% rebase('app/views/html/layout', title='Histórico de devoluções', subtitle='Consulte as leituras concluídas e os livros que voltaram ao acervo.', active='devolucoes')
<section class="panel" aria-labelledby="historico-heading">
    <div class="panel-heading">
        <div>
            <h2 id="historico-heading">Livros devolvidos <span class="badge muted">{{len(historico)}}</span></h2>
            <p class="help">O registro das movimentações concluídas na biblioteca.</p>
        </div>
        <a class="button secondary" href="/devolucao">Registrar devolução</a>
    </div>
    % if historico:
    <div class="toolbar">
        <label class="field" for="buscar-historico">
            <span>Buscar no histórico</span>
            <input class="search-input" id="buscar-historico" type="search" placeholder="Livro ou e-mail do leitor…" data-filter="historico-lista" aria-label="Buscar devoluções por livro ou e-mail do leitor">
        </label>
    </div>
    <div class="table-wrap" tabindex="0" role="region" aria-label="Histórico de devoluções">
        <table class="data-table">
            <thead>
                <tr><th scope="col">Livro</th><th scope="col">Leitor</th><th scope="col">Emprestado em</th><th scope="col">Devolvido em</th><th scope="col">Status</th></tr>
            </thead>
            <tbody id="historico-lista">
                % for loan in historico:
                % book = books_by_id.get(loan['book_id'], {})
                <tr data-search="{{book.get('title', '')}} {{book.get('author', '')}} {{loan.get('user_email', '')}} {{loan['book_id']}}">
                    <td data-label="Livro"><span class="row-title">{{book.get('title') or 'Livro não encontrado no acervo'}}</span><span class="help">{{book.get('author') or loan['book_id']}}</span></td>
                    <td data-label="Leitor">{{loan.get('user_email') or 'Leitor não informado'}}</td>
                    <td data-label="Emprestado em">{{loan.get('loan_date') or 'Data não informada'}}</td>
                    <td data-label="Devolvido em">{{loan.get('return_date') or 'Data não informada'}}</td>
                    <td data-label="Status"><span class="badge success">Devolvido</span></td>
                </tr>
                % end
            </tbody>
        </table>
    </div>
    <p class="empty-state" data-filter-empty="historico-lista" role="status" hidden>Nenhuma devolução encontrada. Tente outro livro ou e-mail do leitor.</p>
    % else:
    <div class="empty-state">
        <h3>Ainda não há devoluções registradas</h3>
        <p>Quando um livro emprestado voltar ao acervo, sua movimentação aparecerá aqui.</p>
        <a class="button secondary" href="/ver_emprestimos">Ver empréstimos ativos</a>
    </div>
    % end
</section>
