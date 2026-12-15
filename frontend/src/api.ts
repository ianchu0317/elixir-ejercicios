import type {
  AttemptItem,
  ExerciseDetail,
  ExerciseProgress,
  ModuleDetail,
  ModulesResponse,
  RunResult,
} from './types';

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(path, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(init?.headers ?? {}),
    },
  });

  if (!res.ok) {
    let message = `Error HTTP ${res.status}`;
    try {
      const data = await res.json();
      if (data?.error) message = data.error;
    } catch {
      // respuesta no JSON
    }
    throw new Error(message);
  }
  return res.json() as Promise<T>;
}

export const api = {
  getModules: () => request<ModulesResponse>('/api/modules'),

  getModule: (id: string) => request<ModuleDetail>(`/api/modules/${id}`),

  getExercise: (id: string) => request<ExerciseDetail>(`/api/exercises/${id}`),

  saveFiles: (id: string, files: Record<string, string>) =>
    request<{ progress: ExerciseProgress }>(`/api/exercises/${id}/files`, {
      method: 'PUT',
      body: JSON.stringify({ files }),
    }),

  runExercise: (id: string, files: Record<string, string>) =>
    request<{ result: RunResult; progress: ExerciseProgress; attempts: AttemptItem[] }>(
      `/api/exercises/${id}/run`,
      {
        method: 'POST',
        body: JSON.stringify({ files }),
      }
    ),

  resetExercise: (id: string) =>
    request<ExerciseDetail>(`/api/exercises/${id}/reset`, {
      method: 'POST',
      body: JSON.stringify({}),
    }),

  nextHint: (id: string) =>
    request<{ hints: string[]; progress: ExerciseProgress }>(`/api/exercises/${id}/hints/next`, {
      method: 'POST',
      body: JSON.stringify({}),
    }),

  revealSolution: (id: string, confirm: boolean) =>
    request<{ solution: { path: string; content: string }[]; progress: ExerciseProgress }>(
      `/api/exercises/${id}/solution`,
      {
        method: 'POST',
        body: JSON.stringify({ confirm }),
      }
    ),

  revealQuestion: (questionId: string) =>
    request<{ ok: boolean }>(`/api/questions/${questionId}/reveal`, {
      method: 'POST',
      body: JSON.stringify({}),
    }),

  importProgress: (payload: unknown) =>
    request<{ ok: boolean; imported: number }>('/api/progress/import', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  resetAllProgress: () =>
    request<{ ok: boolean }>('/api/progress/reset', {
      method: 'POST',
      body: JSON.stringify({ confirm: true }),
    }),
};
