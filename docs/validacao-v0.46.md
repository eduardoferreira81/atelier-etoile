# Validação 0.46

O acesso online pode ser salvo opcionalmente com senha de pelo menos 12 caracteres. O arquivo local guarda URL e credencial cifradas com AES-256-CBC e autenticação HMAC-SHA256. A chave deriva da senha com PBKDF2-HMAC-SHA256 de 600 mil rodadas e salt aleatório. O processamento ocorre em uma thread de trabalho.

A senha protege o acesso local. O código de recuperação da conta continua necessário para recuperar uma conta quando o acesso salvo não puder ser desbloqueado. O servidor valida a credencial ao conectar.

## Verificações

A suíte Godot inclui vetor PBKDF2 de produção, cifragem, senha incorreta, adulteração e gravação. Os 34 testes do servidor, a integração HTTP e os testes web passaram. O tempo de derivação medido no ambiente de desenvolvimento foi cerca de 5,2 segundos. O desempenho em Android físico permanece pendente.

Não houve compra real ou publicação. A equivalência visual integral com Love Nikki continua sem comprovação.
