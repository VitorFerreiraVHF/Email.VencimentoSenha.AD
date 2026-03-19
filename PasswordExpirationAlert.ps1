Import-Module ActiveDirectory

$Hoje = Get-Date
$DiasAviso = 7
$PoliticaSenha = Get-ADDefaultDomainPasswordPolicy
$MaxPasswordAge = $PoliticaSenha.MaxPasswordAge.Days

# =========================
# SMTP DA Empresa
# =========================
$SMTPServer = "smtp.generico.com.br"
$SMTPPort = 465
$SMTPUser = "mail@mail.com"
$SMTPPass = "senha.senha"
$SMTPFrom = "mail@mail.com"

$SecurePass = ConvertTo-SecureString $SMTPPass -AsPlainText -Force
$Cred = New-Object System.Management.Automation.PSCredential ($SMTPUser, $SecurePass)

# =========================================================
# MODO TESTE
# =========================================================
# Para produção, comente esta linha e descomente a de baixo
$Usuarios = Get-ADUser -Identity "user.user" -Properties PasswordLastSet, PasswordNeverExpires, EmailAddress, Name

# =========================================================
# PRODUÇÃO — TODOS OS USUÁRIOS
# =========================================================
# $Usuarios = Get-ADUser -Filter * -Properties PasswordLastSet, PasswordNeverExpires, EmailAddress, Name

foreach ($user in $Usuarios) {

    if ($null -eq $user.PasswordLastSet -or $user.PasswordNeverExpires -eq $true -or [string]::IsNullOrEmpty($user.EmailAddress)) {
        continue
    }

    $DiasDesdeUltimaTroca = (New-TimeSpan -Start $user.PasswordLastSet -End $Hoje).Days
    $DiasParaVencer = $MaxPasswordAge - $DiasDesdeUltimaTroca

    if ($DiasParaVencer -le $DiasAviso -and $DiasParaVencer -gt 0) {

        $Assunto = "Aviso: sua senha expira em $DiasParaVencer dia(s)"
        $CorpoHTML = @"
<html>
<body style="margin:0; padding:0; background-color:#6e6e6e;">
    <table width="100%" border="0" cellspacing="0" cellpadding="0" bgcolor="#6e6e6e">
        <tr>
            <td align="center" style="padding: 40px 0;">
                <table width="600" border="0" cellspacing="0" cellpadding="0" bgcolor="#ffffff" style="border-radius: 15px;">
                    <tr>
                        <td align="center" style="padding: 40px;">
                                    <img src="www.generico.com.br/logo.png" width="80" style="display:block; margin-bottom:15px;" alt="logo da empresa">
                                        <br><br>
                            <table width="100%" border="0" cellspacing="0" cellpadding="0" bgcolor="#00027c" style="border-radius: 10px;">
                                <tr>
                                    <td align="center" style="padding: 30px; font-family: Arial, sans-serif; color: #ffffff; line-height: 24px;">
                                        <h2 style="color: #e50000; margin-top: 0;">AVISO DE VENCIMENTO DE SENHA</h2>
                                        Caro <b style="color: #e50000;">$($user.Name)</b>, informamos que sua senha está prestes a vencer!<br>
                                        Dias restantes:<br><br>
                                        <span style="color: #e50000; font-size: 40px; font-weight: bold;">$DiasParaVencer</span><br><br>
                                        Caso esteja em <b style="color: #e50000;">Home Office</b>, favor logar na VPN.<br>
                                        Ap&oacute;s conectar pressione:<br><br>
                                        <span style="background-color: #00027c; padding: 10px; border: 1px solid #e50000; color: #e50000; font-weight: bold;">CTRL + ALT + DEL</span><br><br>
                                        Selecione alterar senha, informe a anterior crie e confirme a nova.<br><br>
                                        Observação: A senha deve conter <b style="color: #e50000;">mai&uacute;scula, min&uacute;scula, n&uacute;mero e caractere especial</b> não aceitamos padrões ou sequências e nem as <b style="color: #e50000;">&uacute;ltimas 12 senhas.</b>
                                    </td>
                                </tr>
                            </table>
                            <table width="100%" border="0" cellspacing="0" cellpadding="0">
                                <tr><td height="20"></td></tr>
                            </table>
                            <table width="100%" border="0" cellspacing="0" cellpadding="0" bgcolor="#00027c" style="border-radius: 10px;">
                                <tr>
                                    <td align="center" style="padding: 15px; font-family: Arial, sans-serif; color: #e50000; font-weight: bold; font-size: 14px;">
                                        Em caso de erro, contate a equipe de infraestrutura.
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
"@

        Send-MailMessage `
            -To $user.EmailAddress `
            -From $SMTPFrom `
            -Subject $Assunto `
            -Body $CorpoHTML `
            -BodyAsHtml `
            -Encoding utf8 `
            -SmtpServer $SMTPServer `
            -Port $SMTPPort `
            -UseSsl `
            -Credential $Cred
    }
}