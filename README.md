# 🔐 Password Expiration Alert - Active Directory

## 📌 Objetivo

Este script em PowerShell tem como finalidade **notificar automaticamente os usuários do Active Directory** quando suas senhas estiverem próximas do vencimento.

A comunicação é realizada via e-mail, garantindo que o usuário seja alertado com antecedência e evitando bloqueios inesperados de acesso.

---

## 🚀 Benefícios

- Redução de chamados de suporte relacionados a senha expirada
- Melhoria na experiência do usuário
- Aumento da segurança (incentiva rotação de senha)
- Automação de um processo crítico de governança de identidade

---

## ⚙️ Funcionamento

O script realiza as seguintes etapas:

1. Consulta a política de senha do domínio
2. Obtém a data da última alteração de senha dos usuários
3. Calcula quantos dias faltam para expiração
4. Filtra usuários dentro do período de alerta (ex: 7 dias)
5. Envia um e-mail personalizado para cada usuário

---

## 🧩 Pré-requisitos

- Servidor com acesso ao Active Directory
- Módulo PowerShell: