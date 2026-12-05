% rebase('app/views/html/layout', title='Meu perfil', subtitle='Seus dados, sempre atualizados.', active='perfil', auth=False)
<section class="panel">
    <div class="panel-heading">
        <div>
            <h2>Informações da conta</h2>
            <p class="muted">Atualize seu nome, e-mail ou senha de acesso.</p>
        </div>
    </div>
    <form id="updateProfileForm" method="post" action="/perfil">
        % if defined('error') and error:
        <p class="alert" role="alert">{{error}}</p>
        % end
        <div class="form-grid">
            <div class="field">
                <label for="username">Nome</label>
                <input type="text" id="username" name="username" value="{{user.username}}" autocomplete="name" required>
            </div>
            <div class="field">
                <label for="email">E-mail</label>
                <input type="email" id="email" name="email" value="{{user.email}}" autocomplete="username" required>
            </div>
            <div class="field">
                <label for="password">Nova senha <span class="muted">(opcional)</span></label>
                <input type="password" id="password" name="password" autocomplete="new-password" aria-describedby="password-help">
                <p class="help" id="password-help">Deixe em branco para manter sua senha atual.</p>
            </div>
            <div class="field">
                <label for="confirmPassword">Confirme a nova senha</label>
                <input type="password" id="confirmPassword" name="confirm_password" autocomplete="new-password">
            </div>
        </div>
        <div class="form-actions">
            <button class="button" type="submit">Salvar alterações</button>
            <a class="button secondary" href="/gerenciamento">Cancelar</a>
        </div>
    </form>
</section>
<section class="panel">
    <div class="panel-heading">
        <div>
            <h2>Excluir conta</h2>
            <p class="muted">A exclusão remove sua conta e encerra o acesso atual. Essa ação não pode ser desfeita.</p>
        </div>
    </div>
    <form id="deleteProfileForm" method="post" action="/perfil/excluir" data-ajax data-next="/portal" data-confirm="Tem certeza de que deseja excluir sua conta? Esta ação não pode ser desfeita.">
        <p class="alert" data-feedback role="status" hidden></p>
        <button class="button danger" type="submit">Excluir minha conta</button>
    </form>
</section>
