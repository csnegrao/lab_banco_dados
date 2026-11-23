-- =========================================
-- BIBLIOTECA - PostgreSQL
-- =========================================
DROP SCHEMA IF EXISTS biblioteca CASCADE;
CREATE SCHEMA biblioteca;
SET search_path TO biblioteca;

-- ---------- TABELAS ----------
CREATE TABLE autor (
  id_autor SERIAL PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  nacionalidade VARCHAR(50)
);

CREATE TABLE editora (
  id_editora SERIAL PRIMARY KEY,
  nome VARCHAR(100) NOT NULL UNIQUE,
  cidade VARCHAR(60)
);

CREATE TABLE categoria (
  id_categoria SERIAL PRIMARY KEY,
  nome VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE livro (
  id_livro SERIAL PRIMARY KEY,
  titulo VARCHAR(150) NOT NULL,
  isbn VARCHAR(20) UNIQUE,
  ano_publicacao INT CHECK (ano_publicacao > 1400),
  id_editora INT REFERENCES editora(id_editora),
  id_categoria INT REFERENCES categoria(id_categoria)
);

CREATE TABLE livro_autor (
  id_livro INT REFERENCES livro(id_livro) ON DELETE CASCADE,
  id_autor INT REFERENCES autor(id_autor) ON DELETE CASCADE,
  PRIMARY KEY (id_livro, id_autor)
);

CREATE TABLE exemplar (
  id_exemplar SERIAL PRIMARY KEY,
  id_livro INT NOT NULL REFERENCES livro(id_livro) ON DELETE CASCADE,
  codigo_barras VARCHAR(20) UNIQUE NOT NULL,
  status VARCHAR(15) NOT NULL DEFAULT 'DISPONIVEL'
    CHECK (status IN ('DISPONIVEL','EMPRESTADO','MANUTENCAO','PERDIDO'))
);

CREATE TABLE usuario (
  id_usuario SERIAL PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  telefone VARCHAR(20),
  tipo VARCHAR(12) NOT NULL DEFAULT 'ALUNO'
    CHECK (tipo IN ('ALUNO','PROFESSOR','EXTERNO')),
  data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE emprestimo (
  id_emprestimo SERIAL PRIMARY KEY,
  id_exemplar INT NOT NULL REFERENCES exemplar(id_exemplar),
  id_usuario INT NOT NULL REFERENCES usuario(id_usuario),
  data_emprestimo DATE NOT NULL DEFAULT CURRENT_DATE,
  data_prevista DATE NOT NULL,
  data_devolucao DATE,
  CHECK (data_prevista >= data_emprestimo)
);

CREATE TABLE multa (
  id_multa SERIAL PRIMARY KEY,
  id_emprestimo INT NOT NULL REFERENCES emprestimo(id_emprestimo),
  valor NUMERIC(8,2) NOT NULL CHECK (valor >= 0),
  paga BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX idx_livro_titulo ON livro(titulo);
CREATE INDEX idx_emp_usuario ON emprestimo(id_usuario);
CREATE INDEX idx_emp_exemplar ON emprestimo(id_exemplar);

-- ---------- DADOS ----------
INSERT INTO categoria (nome) VALUES
('Romance'),('Ficção Científica'),('Fantasia'),('Técnico'),
('História'),('Poesia'),('Policial'),('Infantil');

INSERT INTO editora (nome, cidade) VALUES
('Companhia das Letras','São Paulo'),
('Rocco','Rio de Janeiro'),
('Aleph','São Paulo'),
('Novatec','São Paulo'),
('Penguin Brasil','São Paulo'),
('Record','Rio de Janeiro');

INSERT INTO autor (nome, nacionalidade) VALUES
('Machado de Assis','Brasileira'),
('Clarice Lispector','Brasileira'),
('George Orwell','Britânica'),
('Isaac Asimov','Americana'),
('J.R.R. Tolkien','Britânica'),
('Agatha Christie','Britânica'),
('Carlos Drummond de Andrade','Brasileira'),
('Jorge Amado','Brasileira'),
('Frank Herbert','Americana'),
('Robert C. Martin','Americana'),
('Andrew Tanenbaum','Holandesa'),
('Monteiro Lobato','Brasileira'),
('Graciliano Ramos','Brasileira'),
('Ursula K. Le Guin','Americana'),
('Yuval Noah Harari','Israelense');

INSERT INTO livro (titulo, isbn, ano_publicacao, id_editora, id_categoria) VALUES
('Dom Casmurro','978-0000000001',1899,1,1),
('Memórias Póstumas de Brás Cubas','978-0000000002',1881,1,1),
('A Hora da Estrela','978-0000000003',1977,2,1),
('1984','978-0000000004',1949,1,2),
('A Revolução dos Bichos','978-0000000005',1945,1,2),
('Eu, Robô','978-0000000006',1950,3,2),
('Fundação','978-0000000007',1951,3,2),
('O Senhor dos Anéis','978-0000000008',1954,2,3),
('O Hobbit','978-0000000009',1937,2,3),
('Assassinato no Expresso do Oriente','978-0000000010',1934,6,7),
('E Não Sobrou Nenhum','978-0000000011',1939,6,7),
('Sentimento do Mundo','978-0000000012',1940,5,6),
('Gabriela, Cravo e Canela','978-0000000013',1958,1,1),
('Duna','978-0000000014',1965,3,2),
('Código Limpo','978-0000000015',2008,4,4),
('Arquitetura Limpa','978-0000000016',2017,4,4),
('Sistemas Operacionais Modernos','978-0000000017',2014,4,4),
('Redes de Computadores','978-0000000018',2011,4,4),
('Reinações de Narizinho','978-0000000019',1931,5,8),
('Vidas Secas','978-0000000020',1938,6,1),
('A Mão Esquerda da Escuridão','978-0000000021',1969,3,2),
('Sapiens','978-0000000022',2011,1,5),
('Homo Deus','978-0000000023',2015,1,5),
('Quincas Borba','978-0000000024',1891,1,1),
('Capitães da Areia','978-0000000025',1937,1,1);

INSERT INTO livro_autor (id_livro, id_autor) VALUES
(1,1),(2,1),(3,2),(4,3),(5,3),(6,4),(7,4),(8,5),(9,5),
(10,6),(11,6),(12,7),(13,8),(14,9),(15,10),(16,10),
(17,11),(18,11),(19,12),(20,13),(21,14),(22,15),(23,15),
(24,1),(25,8);

-- 2 exemplares por livro (50 no total)
INSERT INTO exemplar (id_livro, codigo_barras)
SELECT l.id_livro, 'EX' || LPAD((l.id_livro*10 + n)::text, 6, '0')
FROM livro l CROSS JOIN generate_series(1,2) AS n;

INSERT INTO usuario (nome, email, telefone, tipo, data_cadastro) VALUES
('Ana Souza','ana@email.com','11990000001','ALUNO','2026-01-10'),
('Bruno Lima','bruno@email.com','11990000002','ALUNO','2026-01-12'),
('Carla Dias','carla@email.com','11990000003','PROFESSOR','2026-01-15'),
('Daniel Rocha','daniel@email.com','11990000004','ALUNO','2026-02-01'),
('Eduarda Melo','eduarda@email.com','11990000005','EXTERNO','2026-02-05'),
('Felipe Nunes','felipe@email.com','11990000006','ALUNO','2026-02-10'),
('Gabriela Alves','gabriela@email.com','11990000007','PROFESSOR','2026-02-20'),
('Henrique Costa','henrique@email.com','11990000008','ALUNO','2026-03-01'),
('Isabela Martins','isabela@email.com','11990000009','ALUNO','2026-03-05'),
('João Pereira','joao@email.com','11990000010','EXTERNO','2026-03-10'),
('Karen Ribeiro','karen@email.com','11990000011','ALUNO','2026-03-15'),
('Lucas Barros','lucas@email.com','11990000012','ALUNO','2026-04-01');

-- Empréstimos (devolvidos, atrasados e em aberto)
INSERT INTO emprestimo (id_exemplar, id_usuario, data_emprestimo, data_prevista, data_devolucao) VALUES
(1,1,'2026-09-01','2026-09-15','2026-09-14'),
(3,2,'2026-09-02','2026-09-16','2026-09-20'),
(5,3,'2026-09-03','2026-09-17','2026-09-17'),
(7,4,'2026-09-05','2026-09-19','2026-09-18'),
(9,5,'2026-09-06','2026-09-20','2026-10-01'),
(11,6,'2026-09-10','2026-09-24','2026-09-23'),
(13,7,'2026-09-12','2026-09-26','2026-09-26'),
(15,8,'2026-09-15','2026-09-29','2026-10-05'),
(17,9,'2026-10-01','2026-10-15','2026-10-14'),
(19,10,'2026-10-02','2026-10-16','2026-10-30'),
(21,11,'2026-10-05','2026-10-19','2026-10-18'),
(23,12,'2026-10-08','2026-10-22','2026-10-22'),
(25,1,'2026-10-10','2026-10-24','2026-10-23'),
(27,2,'2026-10-12','2026-10-26','2026-11-02'),
(29,3,'2026-10-15','2026-10-29','2026-10-28'),
(31,4,'2026-11-01','2026-11-15',NULL),
(33,5,'2026-11-03','2026-11-17',NULL),
(35,6,'2026-11-05','2026-11-19',NULL),
(37,7,'2026-11-10','2026-11-24',NULL),
(39,8,'2026-11-12','2026-11-26',NULL),
(41,9,'2026-11-15','2026-11-29',NULL),
(43,10,'2026-11-18','2026-12-02',NULL),
(45,11,'2026-11-20','2026-12-04',NULL),
(47,12,'2026-11-21','2026-12-05',NULL);

UPDATE exemplar SET status='EMPRESTADO'
WHERE id_exemplar IN (SELECT id_exemplar FROM emprestimo WHERE data_devolucao IS NULL);

-- Multas: R$ 1,00 por dia de atraso nos já devolvidos
INSERT INTO multa (id_emprestimo, valor, paga)
SELECT id_emprestimo, (data_devolucao - data_prevista) * 1.00,
    (id_emprestimo % 2 = 0)
FROM emprestimo
WHERE data_devolucao > data_prevista;

-- ---------- VIEWS ----------
CREATE VIEW vw_catalogo AS
SELECT l.id_livro, l.titulo, l.ano_publicacao,
    STRING_AGG(a.nome, ', ' ORDER BY a.nome) AS autores,
    e.nome AS editora, c.nome AS categoria
FROM livro l
JOIN livro_autor la ON la.id_livro = l.id_livro
JOIN autor a ON a.id_autor = la.id_autor
LEFT JOIN editora e ON e.id_editora = l.id_editora
LEFT JOIN categoria c ON c.id_categoria = l.id_categoria
GROUP BY l.id_livro, e.nome, c.nome;

CREATE VIEW vw_disponibilidade AS
SELECT l.id_livro, l.titulo,
    COUNT(x.id_exemplar) AS total_exemplares,
    COUNT(*) FILTER (WHERE x.status='DISPONIVEL') AS disponiveis
FROM livro l
JOIN exemplar x ON x.id_livro = l.id_livro
GROUP BY l.id_livro, l.titulo;

CREATE VIEW vw_emprestimos_abertos AS
SELECT em.id_emprestimo, u.nome AS usuario, l.titulo,
    em.data_emprestimo, em.data_prevista,
    GREATEST(CURRENT_DATE - em.data_prevista, 0) AS dias_atraso
FROM emprestimo em
JOIN usuario u ON u.id_usuario = em.id_usuario
JOIN exemplar x ON x.id_exemplar = em.id_exemplar
JOIN livro l ON l.id_livro = x.id_livro
WHERE em.data_devolucao IS NULL;

CREATE VIEW vw_ranking_livros AS
SELECT l.titulo, COUNT(em.id_emprestimo) AS total_emprestimos,
    RANK() OVER (ORDER BY COUNT(em.id_emprestimo) DESC) AS posicao
FROM livro l
JOIN exemplar x ON x.id_livro = l.id_livro
LEFT JOIN emprestimo em ON em.id_exemplar = x.id_exemplar
GROUP BY l.id_livro, l.titulo;

CREATE VIEW vw_multas_pendentes AS
SELECT u.nome, u.email, SUM(m.valor) AS total_devido
FROM multa m
JOIN emprestimo em ON em.id_emprestimo = m.id_emprestimo
JOIN usuario u ON u.id_usuario = em.id_usuario
WHERE m.paga = FALSE
GROUP BY u.id_usuario;

-- ---------- QUERIES DE EXEMPLO ----------
-- 1) Catálogo completo
SELECT * FROM vw_catalogo ORDER BY titulo;

-- 2) Livros disponíveis para empréstimo
SELECT titulo, disponiveis FROM vw_disponibilidade WHERE disponiveis > 0;

-- 3) Empréstimos em atraso
SELECT * FROM vw_emprestimos_abertos WHERE dias_atraso > 0 ORDER BY dias_atraso DESC;

-- 4) Top 10 livros mais emprestados
SELECT * FROM vw_ranking_livros ORDER BY posicao, titulo LIMIT 10;

-- 5) Usuários com multas pendentes
SELECT * FROM vw_multas_pendentes ORDER BY total_devido DESC;

-- 6) Livros por autor
SELECT a.nome, COUNT(*) AS qtd_livros
FROM autor a JOIN livro_autor la USING (id_autor)
GROUP BY a.nome ORDER BY qtd_livros DESC, a.nome;

-- 7) Empréstimos por mês
SELECT TO_CHAR(data_emprestimo,'YYYY-MM') AS mes, COUNT(*) AS total
FROM emprestimo GROUP BY 1 ORDER BY 1;

-- 8) Livros nunca emprestados
SELECT l.titulo
FROM livro l
WHERE NOT EXISTS (
 SELECT 1 FROM exemplar x JOIN emprestimo em USING (id_exemplar)
 WHERE x.id_livro = l.id_livro);

-- 9) Histórico de um usuário
SELECT l.titulo, em.data_emprestimo, em.data_devolucao
FROM emprestimo em
JOIN exemplar x USING (id_exemplar)
JOIN livro l USING (id_livro)
WHERE em.id_usuario = 1
ORDER BY em.data_emprestimo DESC;

-- 10) Livros por categoria
SELECT c.nome, COUNT(l.id_livro) AS total
FROM categoria c LEFT JOIN livro l USING (id_categoria)
GROUP BY c.nome ORDER BY total DESC;
