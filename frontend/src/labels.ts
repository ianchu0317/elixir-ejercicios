import type { ExerciseStatus, ExerciseType } from './types';

export const TYPE_LABELS: Record<ExerciseType, string> = {
  predict: 'Predecí el resultado',
  complete: 'Completá el código',
  implement: 'Implementá la función',
  find_bug: 'Encontrá el bug',
  project: 'Mini-proyecto',
  write_tests: 'Escribí los tests',
};

export const STATUS_LABELS: Record<ExerciseStatus, string> = {
  pending: 'Pendiente',
  in_progress: 'En curso',
  solved: 'Resuelto',
};

export const HINT_TITLES = [
  'Nivel 1 — Orientación conceptual',
  'Nivel 2 — Pista concreta',
  'Nivel 3 — Esqueleto casi completo',
];

export function formatModuleCode(id: string): string {
  const m = id.match(/^(\d+)-/);
  return m ? `Módulo ${Number(m[1])}` : id;
}

export function formatDate(iso: string): string {
  try {
    return new Date(iso).toLocaleString('es-AR', {
      day: '2-digit',
      month: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
    });
  } catch {
    return iso;
  }
}
