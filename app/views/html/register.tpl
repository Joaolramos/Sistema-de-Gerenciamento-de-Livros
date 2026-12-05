% rebase('app/views/html/layout', title='Criar conta', subtitle='Faça parte da biblioteca.', active='', auth=True)
<div class="auth-layout">
    <section class="auth-story" aria-labelledby="register-welcome-title">
        <a class="brand-mark" href="/portal" aria-label="Estante, início"><img src="/static/img/estante.svg" alt=""><span>Estante</span></a>
        <p class="eyebrow">Estante · Biblioteca acadêmica</p>
        <h1 id="register-welcome-title">Sua próxima leitura começa aqui.</h1>
        <p>Crie sua conta para explorar o acervo e participar da biblioteca.</p>
        <p class="muted">Livros organizados. Conhecimento compartilhado.</p>
        <div class="book-art" aria-hidden="true"><span></span><span></span><span></span></div>
    </section>
    <section class="form-card auth-form" aria-labelledby="register-title">
        <p class="eyebrow">Vamos começar</p>
        <h2 id="register-title">Crie sua conta</h2>
        <p class="muted">Preencha seus dados para acessar a Estante.</p>
        <form id="registerForm" method="post" action="/register" data-ajax data-next="/portal">
            <div class="field">
                <label for="username">Nome</label>
                <input id="username" name="username" type="text" autocomplete="name" placeholder="Como podemos chamar você?" required>
            </div>
            <div class="field">
                <label for="email">E-mail</label>
                <input id="email" name="email" type="email" autocomplete="username" placeholder="voce@exemplo.com" required>
            </div>
            <div class="form-grid">
                <div class="field">
                    <label for="password">Senha</label>
                    <input id="password" name="password" type="password" autocomplete="new-password" required>
                </div>
                <div class="field">
                    <label for="confirm_password">Confirme a senha</label>
                    <input id="confirm_password" name="confirm_password" type="password" autocomplete="new-password" required>
                </div>
            </div>
            <p class="alert" data-feedback role="status" hidden></p>
            <button class="button full" type="submit">Criar conta</button>
        </form>
        <p class="auth-switch">Já tem uma conta? <a class="text-link" href="/portal">Entrar</a></p>
    </section>
</div>
