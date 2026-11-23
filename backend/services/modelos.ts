/**
 * Modelos de avaliação. Cada avaliação (bd_avaliacoes.modelo) usa um modelo, que define
 * o enunciado, a carga que o aluno baixa, a nota máxima e se há parte de Front End.
 * O corretor (corretor/corretor.py) recebe o mesmo identificador e escolhe o gabarito.
 */
export interface Modelo {
  id: string;
  rotulo: string;              // aparece no cartão do aluno e no /admin
  nota_max_banco: number;
  tem_front: boolean;          // a N2 tem parte de Front End (só a CIPA)
  carga_personalizada: boolean; // a carga tem dados diferentes por matrícula
  arquivo_carga: (matricula: string) => string;
}

export const MODELOS: Record<string, Modelo> = {
  cipa: {
    id: "cipa", rotulo: "Avaliação CIPA", nota_max_banco: 10, tem_front: true, carga_personalizada: true,
    arquivo_carga: m => `carga_${m}.sql`,
  },
  biblioteca_s17: {
    id: "biblioteca_s17", rotulo: "Atividade · Biblioteca (4 views)", nota_max_banco: 0.5, tem_front: false, carga_personalizada: false,
    arquivo_carga: m => `biblioteca_${m}.sql`,
  },
};

export const modeloDe = (av: { modelo?: string | null }): Modelo => MODELOS[av.modelo || "cipa"] || MODELOS.cipa;
