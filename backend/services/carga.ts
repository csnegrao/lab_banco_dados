import { execFile } from "child_process";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";
import { promisify } from "util";
import { marked } from "marked";
import { senhaCorretor } from "./supabase.js";

const run = promisify(execFile);
const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..", "..");
const PYTHON = process.env.PYTHON_BIN || path.join(RAIZ, ".venv", "bin", "python");
const CACHE = path.join(RAIZ, "data", "cargas");

const TABELAS_BIBLIOTECA = ["autor", "editora", "categoria", "livro", "livro_autor", "exemplar", "usuario", "emprestimo", "multa"];

/** Atividade da biblioteca: o script do professor (igual para todos) + o usuário corretor da matrícula. */
function cargaBiblioteca(matricula: string): string {
  const base = fs.readFileSync(path.join(RAIZ, "carga", "biblioteca", "script_criacao_banco_biblioteca.sql"), "utf8");
  const senha = senhaCorretor(matricula).replace(/'/g, "''");
  return `-- Atividade: Banco da Biblioteca · aluno ${matricula}
-- Cole TODO este script no SQL Editor do Supabase e clique em Run.
-- Ele cria o schema "biblioteca" (as tabelas da CIPA, no schema public, não são tocadas).

${base}
-- ---------- CORRETOR (não altere) ----------
-- Usuário SOMENTE LEITURA usado pela plataforma de correção (o mesmo da avaliação CIPA).
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'corretor') THEN
    CREATE ROLE corretor LOGIN PASSWORD '${senha}';
  ELSE
    ALTER ROLE corretor LOGIN PASSWORD '${senha}';
  END IF;
END $$;
GRANT USAGE ON SCHEMA biblioteca, public TO corretor;
GRANT SELECT ON ALL TABLES IN SCHEMA biblioteca TO corretor;
ALTER DEFAULT PRIVILEGES IN SCHEMA biblioteca GRANT SELECT ON TABLES TO corretor;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO corretor;
-- Se o RLS for ligado nessas tabelas, o corretor continua lendo. NÃO apague estas políticas.
${TABELAS_BIBLIOTECA.map(t => `CREATE POLICY corretor_leitura ON biblioteca.${t} FOR SELECT TO corretor USING (true);`).join("\n")}

SELECT 'Banco da biblioteca criado. Agora crie as 4 views do enunciado.' AS resultado;
`;
}

/** Script de carga do aluno para o modelo da avaliação. */
export async function cargaDoAluno(matricula: string, modelo = "cipa"): Promise<string> {
  if (!/^[0-9A-Za-z]{1,20}$/.test(matricula)) throw new Error("matrícula inválida");
  if (modelo === "biblioteca_s17") return cargaBiblioteca(matricula);
  const arq = path.join(CACHE, `carga_${matricula}.sql`);
  if (!fs.existsSync(arq)) {
    fs.mkdirSync(CACHE, { recursive: true });
    await run(PYTHON, [path.join(RAIZ, "carga", "gerar_carga.py"), matricula, CACHE], { timeout: 30_000 });
  }
  return fs.readFileSync(arq, "utf8");
}

const htmlCache = new Map<string, { mtime: number; html: string }>();
/** Enunciado (enunciado/N1.md, N2.md ou <modelo>.md) em HTML. O conteúdo é nosso (do repositório). */
export function enunciadoHtml(tipo: "N1" | "N2", modelo = "cipa"): string {
  const chave = modelo === "cipa" ? tipo : modelo;
  const arq = path.join(RAIZ, "enunciado", `${chave}.md`);
  const mtime = fs.statSync(arq).mtimeMs;
  const c = htmlCache.get(chave);
  if (c && c.mtime === mtime) return c.html;
  let md = fs.readFileSync(arq, "utf8");
  // a N2 remete à N1: inclui a parte de banco no mesmo texto
  if (chave === "N2") md = md.replace(/Faça \*\*toda\*\* a avaliação de banco descrita em \[`N1.md`\]\(N1.md\) \(Partes 0, 1 e 2\)\./,
    "Faça **toda** a avaliação de banco abaixo (Partes 0, 1 e 2).\n\n" +
    fs.readFileSync(path.join(RAIZ, "enunciado", "N1.md"), "utf8").replace(/^# .*\n/, "").replace(/\n## Entrega[\s\S]*$/, "").replace(/^## /gm, "### "));
  const html = marked.parse(md, { async: false }) as string;
  htmlCache.set(chave, { mtime, html });
  return html;
}
