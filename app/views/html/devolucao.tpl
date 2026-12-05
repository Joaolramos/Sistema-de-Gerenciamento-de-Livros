% from datetime import date
% rebase('app/views/html/layout', title='Registrar devolução', subtitle='De volta à estante, pronto para o próximo leitor.', active='devolucoes', auth=False)
<section class="panel">
    <div class="panel-heading">
        <div>
            <h2>Finalize um empréstimo</h2>
            <p class="muted">Selecione o livro e confirme a data da devolução.</p>
        </div>
        <a class="text-link" href="/historico_devolucoes">Ver histórico</a>
    </div>
    % if not emprestimos:
    <div class="empty-state">
        <h3>Tudo em dia por aqui</h3>
        <p>Não há empréstimos em aberto para devolver.</p>
        <a class="button secondary" href="/emprestar_livro">Novo empréstimo</a>
    </div>
    % end
    <form id="devolucaoForm" method="post" action="/devolver_livro" data-ajax data-json data-next="/historico_devolucoes">
        <div class="form-grid">
            <div class="field">
                <label for="loan_id">Empréstimo em aberto</label>
                <select id="loan_id" name="loan_id" required>
                    <option value="" disabled selected>Selecione um empréstimo</option>
                    % for emprestimo in emprestimos:
                    % book = books_by_id.get(emprestimo['book_id'], {})
                    <option value="{{emprestimo['loan_id']}}">{{book.get('title', 'Livro sem título')}} · {{emprestimo['user_email']}}</option>
                    % end
                </select>
            </div>
            <div class="field">
                <label for="return_date">Data da devolução</label>
                <input type="date" id="return_date" name="return_date" value="{{date.today().isoformat()}}" required>
            </div>
        </div>
        <p class="help">Após a devolução, o livro ficará disponível para um novo empréstimo.</p>
        <p class="alert" data-feedback role="status" hidden></p>
        <div class="form-actions">
            % if emprestimos:
            <button class="button" type="submit">Confirmar devolução</button>
            % else:
            <button class="button" type="submit" disabled>Confirmar devolução</button>
            % end
            <a class="button secondary" href="/ver_emprestimos">Cancelar</a>
        </div>
    </form>
</section>
