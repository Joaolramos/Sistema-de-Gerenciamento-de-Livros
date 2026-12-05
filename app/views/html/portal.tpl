% rebase('app/views/html/layout', title='Entrar', subtitle='Sua biblioteca, em um só lugar.', active='', auth=True)
<div class="auth-layout">
    <section class="auth-story" aria-labelledby="welcome-title">
        <a class="brand-mark" href="/portal" aria-label="Estante, início"><img src="/static/img/estante.svg" alt=""><span>Estante</span></a>
        <p class="eyebrow">Estante · Biblioteca acadêmica</p>
        <h1 id="welcome-title">Cada livro, uma nova possibilidade.</h1>
        <p>Organize o acervo, acompanhe empréstimos e mantenha as boas histórias circulando.</p>
        <p class="muted">Um espaço simples para cuidar da sua biblioteca.</p>
        <div class="book-art" aria-hidden="true"><span></span><span></span><span></span></div>
    </section>
    <section class="form-card auth-form" aria-labelledby="login-title">
        <p class="eyebrow">Bom ter você por aqui</p>
        <h2 id="login-title">Entre na sua conta</h2>
        <p class="muted">Use seu e-mail e senha para acessar o painel.</p>
        <form id="loginForm" method="post" action="/portal" data-ajax data-next="/gerenciamento">
            <div class="field">
                <label for="email">E-mail</label>
                <input id="email" name="email" type="email" autocomplete="username" placeholder="voce@exemplo.com" required>
            </div>
            <div class="field">
                <label for="password">Senha</label>
                <input id="password" name="password" type="password" autocomplete="current-password" placeholder="Sua senha" required>
            </div>
            <p class="alert" data-feedback role="status" hidden></p>
            <button class="button full" type="submit">Entrar na biblioteca</button>
        </form>
        <p class="auth-switch">Primeira visita? <a class="text-link" href="/register">Criar uma conta</a></p>
    </section>
</div>
