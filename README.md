# 🔧 Oficina Mecânica — Projeto de Modelagem Lógica e Implementação de Banco de Dados

Projeto desenvolvido como parte do desafio da DIO no módulo de Modelagem de Banco de Dados. O objetivo é modelar e implementar um banco de dados relacional para o gerenciamento de uma oficina mecânica, aplicando conceitos de modelagem conceitual, lógica e física, além da construção de consultas SQL para análise de dados.

---

## 📋 Descrição do Projeto

O banco de dados `oficina_mecanica` representa o esquema lógico de um sistema de gestão de oficina, implementado em MySQL 8+.

O modelo contempla o controle de clientes, veículos e ordens de serviço, permitindo acompanhar todo o ciclo operacional — desde o cadastro do cliente até a execução dos serviços, utilização de peças e registro de pagamentos.

A modelagem foi construída com base em boas práticas de banco de dados relacional, utilizando normalização para reduzir redundâncias e garantir consistência. O schema inclui restrições como `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE` e `CHECK` (compatível com MySQL 8+).

---

## 🗂️ Diagrama EER

![Diagrama EER](oficinamecanica-eer-diagram.png)

---

## 🏗️ Estrutura do Banco de Dados

O banco é composto pelas seguintes tabelas:

| Tabela | Descrição |
|---|---|
| `clients` | Clientes Pessoa Física (CPF) e Jurídica (CNPJ) |
| `vehicles` | Veículos associados aos clientes |
| `work_orders` | Ordens de serviço com status, datas e valores |
| `services` | Serviços oferecidos pela oficina |
| `work_order_services` | Serviços executados em cada ordem de serviço |
| `parts` | Peças disponíveis em estoque |
| `work_order_parts` | Peças utilizadas nas ordens de serviço |
| `suppliers` | Fornecedores de peças |
| `part_supplier` | Relação entre peças e fornecedores |
| `mechanics` | Mecânicos responsáveis pelos serviços |
| `payments` | Pagamentos das ordens de serviço |

---

## 🔗 Relacionamentos

- Um cliente pode possuir vários veículos  
- Um veículo pode ter várias ordens de serviço  
- Uma ordem de serviço pode incluir múltiplos serviços e peças  
- Cada serviço é executado por um mecânico  
- Uma peça pode ser fornecida por vários fornecedores  
- Uma ordem de serviço pode possuir um ou mais pagamentos  

---

## ⚙️ Como executar

### Pré-requisitos

- MySQL 8.0 ou superior  
- MySQL Workbench (opcional)

### Passos

```bash
# 1. Clone o repositório
git clone https://github.com/davicesar2026/dio-database-project-oficinamecanica.git

# 2. Acesse o MySQL
mysql -u root -p
```

```sql
-- 3. Crie e selecione o banco
CREATE DATABASE oficina_mecanica;
USE oficina_mecanica;

-- 4. Execute o script
source oficinamecanica-schema.sql;
```

Ou importe diretamente pelo MySQL Workbench em **File > Run SQL Script**.

---

## 🔍 Queries implementadas

As consultas foram desenvolvidas para responder perguntas de negócio reais, utilizando as principais cláusulas SQL exigidas:

| # | Pergunta | Cláusulas |
|---|---|---|
| 1 | Quantas ordens de serviço cada cliente possui? | SELECT, JOIN, GROUP BY, ORDER BY |
| 2 | Qual o faturamento total por cliente? | WHERE, GROUP BY, atributo derivado |
| 3 | Classificação de clientes (PF ou PJ) | CASE, GROUP BY |
| 4 | Veículos sem ordens de serviço em aberto | NOT EXISTS, JOIN |
| 5 | Receita total considerando pagamentos aprovados | WHERE, agregação |
| 6 | Peças abaixo do estoque mínimo | WHERE, ORDER BY |
| 7 | Quantidade de serviços realizados por mecânico | JOIN, GROUP BY, ORDER BY |
| 8 | Valor total por ordem de serviço | agregação, atributo derivado |
| 9 | Ordens em andamento ou aguardando peças | WHERE, IN |
| 10 | Ticket médio por ordem de serviço | agregação |
| 11 | Fornecedores com maior volume de fornecimento | JOIN, GROUP BY, ORDER BY |
| 12 | Clientes com maior volume de ordens de serviço | GROUP BY, HAVING, ORDER BY |

---

## 📦 Dados de teste

O script inclui dados para simulação de um cenário realista:

- 15 clientes (Pessoa Física e Jurídica)  
- 15 veículos  
- 15 ordens de serviço com diferentes status  
- Serviços e peças vinculados às ordens  
- Mecânicos responsáveis pelos atendimentos  
- Fornecedores associados às peças  
- Registros de pagamentos com diferentes status  

---

## 🛠️ Tecnologias utilizadas

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql&logoColor=white)
![MySQL Workbench](https://img.shields.io/badge/MySQL_Workbench-EER_Diagram-orange?logo=mysql&logoColor=white)

---

## 👨‍💻 Autor

Davi César Campos de Oliveira

[![GitHub](https://img.shields.io/badge/GitHub-davicesar2026-181717?logo=github)](https://github.com/davicesar2026)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-davicesar--ti-0A66C2?logo=linkedin)](https://www.linkedin.com/in/davicesar-ti)
