import { useRef, useState } from 'react';
import { NavLink } from 'react-router-dom';
import { api } from '../api';
import { formatModuleCode } from '../labels';
import type { ModulesResponse } from '../types';

interface Props {
  data: ModulesResponse | null;
  dark: boolean;
  onToggleDark: () => void;
  onRefresh: () => void;
}

export function Sidebar({ data, dark, onToggleDark, onRefresh }: Props) {
  const fileRef = useRef<HTMLInputElement | null>(null);
  const [confirmReset, setConfirmReset] = useState(false);
  const [feedback, setFeedback] = useState<string | null>(null);

  const solved = data?.solved ?? 0;
  const total = data?.total ?? 0;
  const pct = total > 0 ? Math.round((solved / total) * 100) : 0;

  async function handleImportFile(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;

    try {
      const text = await file.text();
      const parsed = JSON.parse(text);
      const res = await api.importProgress(parsed);
      setFeedback(`Progreso importado (${res.imported} ejercicios).`);
      onRefresh();
    } catch (err) {
      setFeedback(err instanceof Error ? err.message : 'No se pudo importar el archivo.');
    }
  }

  async function handleResetAll() {
    try {
      await api.resetAllProgress();
      setConfirmReset(false);
      setFeedback('Se reinició todo el progreso.');
      onRefresh();
    } catch (err) {
      setFeedback(err instanceof Error ? err.message : 'Error al reiniciar.');
    }
  }

  return (
    <aside className="sidebar" aria-label="Navegación de módulos">
      <div className="sidebar-header">
        <div className="brand-row">
          <NavLink to="/" className="brand">
            <span className="brand-dot" aria-hidden="true" />
            <span>Elixir Dojo</span>
          </NavLink>
          <button
            type="button"
            className="btn btn-ghost btn-sm"
            onClick={onToggleDark}
            title={dark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro'}
            aria-label={dark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro'}
          >
            {dark ? '☀ Claro' : '☾ Oscuro'}
          </button>
        </div>

        <div className="global-progress" aria-label="Progreso total">
          <div className="progress-meta">
            <span>Progreso global</span>
            <strong>
              {solved} / {total} ({pct}%)
            </strong>
          </div>
          <div className="progress-track" role="progressbar" aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100}>
            <div className="progress-fill" style={{ width: `${pct}%` }} />
          </div>
        </div>
      </div>

      <nav className="module-nav">
        {data?.modules.map((m) => {
          const done = m.total > 0 && m.solved === m.total;
          return (
            <NavLink
              key={m.id}
              to={`/m/${m.id}`}
              className={({ isActive }) => `module-link ${isActive ? 'active' : ''}`}
            >
              <div className="module-link-text">
                <span className="module-code">{formatModuleCode(m.id)}</span>
                <span className="module-title">{m.title}</span>
              </div>
              <span className={`module-count ${done ? 'done' : ''}`}>
                {m.solved}/{m.total}
              </span>
            </NavLink>
          );
        })}
      </nav>

      <div className="sidebar-footer">
        <div className="footer-actions">
          <a className="btn btn-secondary btn-sm" href="/api/progress/export" download>
            Exportar JSON
          </a>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => fileRef.current?.click()}
          >
            Importar
          </button>
          <button
            type="button"
            className="btn btn-ghost btn-sm danger-text"
            onClick={() => setConfirmReset(true)}
          >
            Borrar todo
          </button>
          <input
            ref={fileRef}
            type="file"
            accept="application/json,.json"
            style={{ display: 'none' }}
            onChange={handleImportFile}
          />
        </div>

        {feedback && (
          <div className="sidebar-notice" role="status">
            <span>{feedback}</span>
            <button type="button" className="link-btn" onClick={() => setFeedback(null)}>
              ×
            </button>
          </div>
        )}

        {confirmReset && (
          <div className="confirm-box" role="alertdialog" aria-label="Confirmar borrado de progreso">
            <p>
              ¿Seguro que querés borrar <strong>todo</strong> tu progreso e historial? Exportá antes un backup si querés conservarlo.
            </p>
            <div className="row-gap">
              <button type="button" className="btn btn-danger btn-sm" onClick={handleResetAll}>
                Sí, borrar todo
              </button>
              <button type="button" className="btn btn-secondary btn-sm" onClick={() => setConfirmReset(false)}>
                Cancelar
              </button>
            </div>
          </div>
        )}
      </div>
    </aside>
  );
}
