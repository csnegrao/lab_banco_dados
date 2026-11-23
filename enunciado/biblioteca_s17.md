# Atividade Semana 17: Views no Banco da Biblioteca

**Disciplina:** Modelagem de Banco de Dados · **Prof. Cristiano Negrão** · **Valor: 0,5 ponto**

Você vai criar **4 views** sobre o banco de uma biblioteca. O banco já vem pronto e populado: é o mesmo script visto em aula, com o usuário de correção no final.

## Parte 0: Preparar o banco no Supabase

1. Use o seu projeto do Supabase (pode ser o mesmo da avaliação CIPA: a biblioteca fica num schema separado, `biblioteca`, e não mexe nas tabelas da CIPA).
2. Baixe aqui na plataforma o seu `biblioteca_<matrícula>.sql`.
3. No **SQL Editor**, cole **todo** o conteúdo do arquivo e clique em **Run**.
4. Em **Table Editor**, troque o schema de `public` para `biblioteca` e confira as tabelas.

> Rodar o script de novo **apaga e recria** o schema `biblioteca`, inclusive as suas views. Se precisar rodar de novo, crie as views outra vez depois.

### Modelo de dados

```
autor (id_autor PK, nome, nacionalidade)
editora (id_editora PK, nome UNIQUE, cidade)
categoria (id_categoria PK, nome UNIQUE)
livro (id_livro PK, titulo, isbn UNIQUE, ano_publicacao, id_editora FK→editora, id_categoria FK→categoria)
livro_autor (id_livro FK→livro, id_autor FK→autor)  PK (id_livro, id_autor)
exemplar (id_exemplar PK, id_livro FK→livro, codigo_barras UNIQUE, status)
usuario (id_usuario PK, nome, email UNIQUE, telefone, tipo 'ALUNO'|'PROFESSOR'|'EXTERNO', data_cadastro)
emprestimo (id_emprestimo PK, id_exemplar FK→exemplar, id_usuario FK→usuario, data_emprestimo, data_prevista, data_devolucao)
multa (id_multa PK, id_emprestimo FK→emprestimo, valor, paga)
```

Cada livro tem exemplares (cópias físicas). O empréstimo é de um **exemplar**, não do livro direto.

## Parte 1: Views (0,5 ponto, 0,125 cada)

Crie as views abaixo **no schema `biblioteca`** e **com exatamente estes nomes e colunas**, porque a correção é automática. A ordem das linhas não importa.

**Comece cada script no SQL Editor com** `SET search_path TO biblioteca;`. Sem essa linha o Supabase não encontra as tabelas (ou cria a view no lugar errado).

| # | View | Colunas | O que deve mostrar |
|---|---|---|---|
| 1 | `vw_usuarios_alunos` | `nome, email, telefone` | Somente os usuários do tipo `ALUNO` |
| 2 | `vw_livros_editora` | `titulo, ano_publicacao, editora` | Cada livro com o **nome** da sua editora |
| 3 | `vw_livros_por_categoria` | `categoria, total_livros` | O nome de cada categoria e quantos livros ela tem |
| 4 | `vw_historico_emprestimos` | `usuario, titulo, data_emprestimo, data_devolucao` | Todos os empréstimos, com o nome do usuário e o título do livro emprestado |

Exemplo do formato:

```sql
SET search_path TO biblioteca;

CREATE VIEW vw_exemplo AS
SELECT ...
FROM ...;
```

Dicas:

- View 1: `WHERE`.
- View 2: `JOIN` entre `livro` e `editora`. Use `AS` para dar o nome `editora` à coluna.
- View 3: `JOIN` + `GROUP BY` + `COUNT`.
- View 4: o caminho é `emprestimo → usuario` e `emprestimo → exemplar → livro`. Veja a consulta 9 do script.
- Para refazer uma view, use `CREATE OR REPLACE VIEW` ou apague com `DROP VIEW nome_da_view;` e crie de novo.
- Não use valores digitados à mão: a view precisa consultar as tabelas.

## Entrega

Tudo pela plataforma (**https://labbd.sl20.com.br**), com a sua matrícula e a senha do EduTest:

1. Cole a **string do Session pooler** do seu projeto (Supabase: **Connect → Session pooler** → copie a URI). Cole **como está**, com o `[YOUR-PASSWORD]`. **Nunca cole a senha do usuário `postgres`.**
2. Clique em **Verificar minha entrega** para ver o que já está certo. Pode verificar várias vezes até o prazo.

A nota que vale é a da **correção final**, feita automaticamente quando o prazo termina. **Não pause nem apague o projeto** até a divulgação das notas.
