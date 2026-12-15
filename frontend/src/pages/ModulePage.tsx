import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../api';
import { Markdown } from '../components/Markdown';
import { formatModuleCode, STATUS_LABELS, TYPE_LABELS } from '../labels';
import type { ModuleDetail } from '../types';

export function ModulePage({ onProgressChange }: { onProgressChange: () => void }) {
  const { moduleId } = useParams<{ moduleId: string }>();
  const [mod, setMod] = useState<ModuleDetail | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [openQuestions, setOpenQuestions] = useState<Record<string, boolean>>({});

  useEffect(() => {
    if (!moduleId) return;
    setLoading(true);
    setError(null);
    api
      .getModule(moduleId)
      .then((data) => {
        setMod(data);
        const revealed: Record<string, boolean> = {};
        data.questions.forEach((q) => {
          if (q.revealed) revealed[q.id] = true;
        });
        setOpenQuestions(revealed);
      })
      .catch((e) => setError(e instanceof Error ? e.message : 'Error al cargar el módulo'))
      .finally(() => setLoading(false));
  }, [moduleId]);

  async function handleRevealQuestion(id: string) {
    setOpenQuestions((prev) => ({ ...prev, [id]: true }));
    try {
      await api.revealQuestion(id);
      onProgressChange();
    } catch {
      // no bloqueamos la lectura si falla el registro
    }
  }

  if (loading) {
    return <div className="page-container muted">Cargando módulo…</div>;
  }

  if (error || !mod) {
    return (
      <div className="page-container">
        <div className="banner banner-failed">{error ?? 'Módulo no encontrado'}</div>
      </div>
    );
  }

  const solvedCount = mod.exercises.filter((e) => e.status === 'solved').length;

  return (
    <div className="page-container">
      <header className="module-hero">
        <div>
          <span className="eyebrow">{formatModuleCode(mod.id)}</span>
          <h1>{mod.title}</h1>
          {mod.summary && <p className="lead">{mod.summary}</p>}
        </div>
        <div className="hero-stats">
          <span className="pill pill-neutral">
            {solvedCount} / {mod.exercises.length} resueltos
          </span>
        </div>
      </header>

      {mod.readings.length > 0 && (
        <section className="readings-bar" aria-label="Lecturas originales">
          <span className="readings-label">Lectura original:</span>
          {mod.readings.map((r) => (
            <a
              key={r.url}
              href={r.url}
              target="_blank"
              rel="noopener noreferrer"
              className="reading-link"
            >
              {r.title} ↗
            </a>
          ))}
        </section>
      )}

      <section className="card">
        <details open={solvedCount < mod.exercises.length || mod.exercises.length === 0}>
          <summary className="section-summary">Resumen teórico</summary>
          <div className="theory-content">
            <Markdown>{mod.theory}</Markdown>
          </div>
        </details>
      </section>

      <section className="card">
        <div className="section-header">
          <h2>Ejercicios ({mod.exercises.length})</h2>
        </div>
        {mod.exercises.length === 0 ? (
          <p className="muted">Todavía no hay ejercicios cargados en este módulo.</p>
        ) : (
          <ul className="exercise-list">
            {mod.exercises.map((ex, idx) => (
              <li key={ex.id}>
                <Link to={`/e/${ex.id}`} className="exercise-row">
                  <div className="exercise-row-main">
                    <span className="exercise-index">{idx + 1}.</span>
                    <span className="exercise-name">{ex.title}</span>
                    <span className={`badge type-${ex.type}`}>{TYPE_LABELS[ex.type]}</span>
                  </div>
                  <span className={`status-pill status-${ex.status}`}>
                    {ex.status === 'solved' ? '✔ ' : ex.status === 'in_progress' ? '● ' : '○ '}
                    {STATUS_LABELS[ex.status]}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>

      {mod.questions.length > 0 && (
        <section className="card">
          <div className="section-header">
            <h2>Preguntas de comprensión</h2>
            <span className="muted small">
              Pensá o escribí tu respuesta en voz alta antes de destaparla.
            </span>
          </div>
          <div className="questions-list">
            {mod.questions.map((q, i) => {
              const isOpen = !!openQuestions[q.id];
              return (
                <div key={q.id} className="question-item">
                  <div className="question-prompt">
                    <strong>
                      {i + 1}. {q.question}
                    </strong>
                    {!isOpen ? (
                      <button
                        type="button"
                        className="btn btn-secondary btn-sm"
                        onClick={() => handleRevealQuestion(q.id)}
                      >
                        Mostrar respuesta
                      </button>
                    ) : (
                      <button
                        type="button"
                        className="btn btn-ghost btn-sm"
                        onClick={() =>
                          setOpenQuestions((prev) => ({ ...prev, [q.id]: false }))
                        }
                      >
                        Ocultar
                      </button>
                    )}
                  </div>
                  {isOpen && (
                    <div className="question-answer">
                      <Markdown>{q.answer}</Markdown>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        </section>
      )}
    </div>
  );
}
