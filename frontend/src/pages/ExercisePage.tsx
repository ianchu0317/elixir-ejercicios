import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../api';
import { CodeEditor } from '../components/CodeEditor';
import { Markdown } from '../components/Markdown';
import {
  formatDate,
  formatModuleCode,
  HINT_TITLES,
  STATUS_LABELS,
  TYPE_LABELS,
} from '../labels';
import type {
  AttemptItem,
  ExerciseDetail,
  ExerciseProgress,
  RunResult,
  TestEntry,
} from '../types';

interface Props {
  dark: boolean;
  onProgressChange: () => void;
}

export function ExercisePage({ dark, onProgressChange }: Props) {
  const { moduleId, slug } = useParams<{ moduleId: string; slug: string }>();
  const exerciseId = moduleId && slug ? `${moduleId}/${slug}` : '';

  const [ex, setEx] = useState<ExerciseDetail | null>(null);
  const [files, setFiles] = useState<Record<string, string>>({});
  const [activeTab, setActiveTab] = useState<string>('');
  const [progress, setProgress] = useState<ExerciseProgress | null>(null);
  const [hints, setHints] = useState<string[]>([]);
  const [solution, setSolution] = useState<{ path: string; content: string }[] | null>(null);
  const [activeSolTab, setActiveSolTab] = useState<string>('');
  const [attempts, setAttempts] = useState<AttemptItem[]>([]);
  const [result, setResult] = useState<RunResult | null>(null);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [running, setRunning] = useState(false);
  const [saveState, setSaveState] = useState<'idle' | 'saving' | 'saved' | 'error'>('idle');
  const [confirmSolution, setConfirmSolution] = useState(false);
  const [confirmReset, setConfirmReset] = useState(false);

  const saveTimer = useRef<number | null>(null);
  const latestFiles = useRef<Record<string, string>>({});
  latestFiles.current = files;

  // Carga del ejercicio al navegar
  useEffect(() => {
    if (!exerciseId) return;
    if (saveTimer.current) window.clearTimeout(saveTimer.current);

    setLoading(true);
    setError(null);
    setResult(null);
    setConfirmSolution(false);
    setConfirmReset(false);
    setSaveState('idle');

    api
      .getExercise(exerciseId)
      .then((data) => {
        setEx(data);
        const map: Record<string, string> = {};
        data.files.forEach((f) => {
          map[f.path] = f.content;
        });
        setFiles(map);
        setActiveTab(data.files[0]?.path ?? '');
        setProgress(data.progress);
        setHints(data.hints);
        setSolution(data.solution);
        setActiveSolTab(data.solution?.[0]?.path ?? '');
        setAttempts(data.attempts);
      })
      .catch((e) => setError(e instanceof Error ? e.message : 'Error al cargar el ejercicio'))
      .finally(() => setLoading(false));
  }, [exerciseId]);

  const allTabs = useMemo(() => {
    if (!ex) return [];
    const base = ex.files.map((f) => ({ path: f.path, readonly: !!f.readonly, isTest: false }));
    const vis = ex.visible_tests.map((t) => ({ path: t.path, readonly: true, isTest: true }));
    return [...base, ...vis];
  }, [ex]);

  const activeTabInfo = useMemo(
    () => allTabs.find((t) => t.path === activeTab) ?? allTabs[0],
    [allTabs, activeTab]
  );

  const activeContent = useMemo(() => {
    if (!ex || !activeTabInfo) return '';
    if (activeTabInfo.isTest) {
      return ex.visible_tests.find((t) => t.path === activeTabInfo.path)?.content ?? '';
    }
    return files[activeTabInfo.path] ?? '';
  }, [ex, activeTabInfo, files]);

  // Autoguardado con debounce (700 ms)
  const handleCodeChange = useCallback(
    (nextValue: string) => {
      if (!ex || !activeTabInfo || activeTabInfo.readonly) return;
      const path = activeTabInfo.path;

      setFiles((prev) => {
        if (prev[path] === nextValue) return prev;
        const updated = { ...prev, [path]: nextValue };
        latestFiles.current = updated;

        setSaveState('saving');
        if (saveTimer.current) window.clearTimeout(saveTimer.current);
        saveTimer.current = window.setTimeout(() => {
          api
            .saveFiles(ex.id, latestFiles.current)
            .then((res) => {
              setProgress(res.progress);
              setSaveState('saved');
              onProgressChange();
            })
            .catch(() => setSaveState('error'));
        }, 700);

        return updated;
      });
    },
    [ex, activeTabInfo, onProgressChange]
  );

  const handleRun = useCallback(async () => {
    if (!ex || running) return;
    if (saveTimer.current) {
      window.clearTimeout(saveTimer.current);
      saveTimer.current = null;
    }

    setRunning(true);
    try {
      const res = await api.runExercise(ex.id, latestFiles.current);
      setResult(res.result);
      setProgress(res.progress);
      setAttempts(res.attempts);
      setSaveState('saved');
      onProgressChange();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Error al ejecutar los tests');
    } finally {
      setRunning(false);
    }
  }, [ex, running, onProgressChange]);

  async function handleNextHint() {
    if (!ex) return;
    const res = await api.nextHint(ex.id);
    setHints(res.hints);
    setProgress(res.progress);
    onProgressChange();
  }

  async function handleRevealSolution(confirmed: boolean) {
    if (!ex) return;
    const res = await api.revealSolution(ex.id, confirmed);
    setSolution(res.solution);
    setActiveSolTab(res.solution[0]?.path ?? '');
    setProgress(res.progress);
    setConfirmSolution(false);
  }

  async function handleResetCode() {
    if (!ex) return;
    if (saveTimer.current) window.clearTimeout(saveTimer.current);
    const fresh = await api.resetExercise(ex.id);
    const map: Record<string, string> = {};
    fresh.files.forEach((f) => {
      map[f.path] = f.content;
    });
    setFiles(map);
    setProgress(fresh.progress);
    setConfirmReset(false);
    setSaveState('idle');
  }

  if (loading) {
    return <div className="page-container muted">Cargando ejercicio…</div>;
  }

  if (error || !ex || !progress) {
    return (
      <div className="page-container">
        <div className="banner banner-failed">{error ?? 'Ejercicio no encontrado'}</div>
      </div>
    );
  }

  const stagesPassed = result?.stages_passed ?? progress.stages_passed;

  return (
    <div className="exercise-layout">
      <header className="exercise-topbar">
        <div className="topbar-left">
          <Link to={`/m/${ex.module_id}`} className="crumb-link">
            ← {formatModuleCode(ex.module_id)}: {ex.module_title}
          </Link>
          <div className="title-row">
            <h1>{ex.title}</h1>
            <span className={`badge type-${ex.type}`}>{TYPE_LABELS[ex.type]}</span>
            <span className={`status-pill status-${progress.status}`}>
              {STATUS_LABELS[progress.status]}
            </span>
            {progress.solution_viewed_at && (
              <span className="pill pill-warn" title={`Vista el ${formatDate(progress.solution_viewed_at)}`}>
                Solución consultada
              </span>
            )}
          </div>
        </div>
        <div className="topbar-nav">
          {ex.prev ? (
            <Link to={`/e/${ex.prev}`} className="btn btn-secondary btn-sm">
              ← Anterior
            </Link>
          ) : (
            <button type="button" className="btn btn-secondary btn-sm" disabled>
              ← Anterior
            </button>
          )}
          {ex.next ? (
            <Link to={`/e/${ex.next}`} className="btn btn-secondary btn-sm">
              Siguiente →
            </Link>
          ) : (
            <button type="button" className="btn btn-secondary btn-sm" disabled>
              Siguiente →
            </button>
          )}
        </div>
      </header>

      <div className="exercise-panes">
        {/* Columna izquierda: enunciado, etapas, pistas, solución bloqueada, historial */}
        <div className="pane pane-left">
          {ex.stages.length > 0 && (
            <section className="stages-box" aria-label="Etapas del mini-proyecto">
              <div className="stages-title">
                Etapas ({stagesPassed}/{ex.stages.length} completadas — se desbloquean en orden)
              </div>
              <ol className="stages-stepper">
                {ex.stages.map((st, idx) => {
                  const passed = idx < stagesPassed;
                  const unlocked = idx <= stagesPassed;
                  return (
                    <li
                      key={st.id}
                      className={`stage-chip ${passed ? 'passed' : unlocked ? 'active' : 'locked'}`}
                    >
                      <span>{passed ? '✔' : unlocked ? idx + 1 : '🔒'}</span>
                      <span>{st.title}</span>
                    </li>
                  );
                })}
              </ol>
            </section>
          )}

          <section className="statement-section">
            <Markdown>{ex.statement}</Markdown>
          </section>

          {/* Pistas progresivas */}
          <section className="helper-section">
            <div className="helper-header">
              <h3>
                Pistas ({hints.length}/{ex.hints_total})
              </h3>
              {hints.length < ex.hints_total && (
                <button type="button" className="btn btn-secondary btn-sm" onClick={handleNextHint}>
                  Ver pista {hints.length + 1} de {ex.hints_total}
                </button>
              )}
            </div>

            {hints.length === 0 ? (
              <p className="muted small">
                Intentá encararlo primero por tu cuenta. Si te trabás, las pistas avanzan desde una
                orientación conceptual hasta un esqueleto casi completo.
              </p>
            ) : (
              <div className="hints-stack">
                {hints.map((h, i) => (
                  <div key={i} className="hint-card">
                    <div className="hint-title">{HINT_TITLES[i] ?? `Pista ${i + 1}`}</div>
                    <Markdown>{h}</Markdown>
                  </div>
                ))}
              </div>
            )}
          </section>

          {/* Solución de referencia bloqueada */}
          <section className="helper-section">
            <div className="helper-header">
              <h3>Solución de referencia</h3>
            </div>

            {solution ? (
              <div className="solution-box">
                <div className="tab-bar">
                  {solution.map((s) => (
                    <button
                      key={s.path}
                      type="button"
                      className={`tab-btn ${activeSolTab === s.path ? 'active' : ''}`}
                      onClick={() => setActiveSolTab(s.path)}
                    >
                      {s.path}
                    </button>
                  ))}
                </div>
                <div className="solution-editor">
                  <CodeEditor
                    path={`sol:${activeSolTab}`}
                    value={solution.find((s) => s.path === activeSolTab)?.content ?? ''}
                    readonly
                    dark={dark}
                  />
                </div>
              </div>
            ) : progress.solution_unlocked ? (
              <div className="locked-box">
                <p className="small">
                  Ya hiciste {progress.failed_attempts} intentos fallidos: la solución de referencia
                  está habilitada. Queda registrado si la abrís.
                </p>
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() => handleRevealSolution(true)}
                >
                  Mostrar solución de referencia
                </button>
              </div>
            ) : (
              <div className="locked-box">
                <p className="small">
                  🔒 Bloqueada para que practiques primero. Se habilita automáticamente después de{' '}
                  <strong>{progress.unlock_after} intentos fallidos</strong> (llevás{' '}
                  {progress.failed_attempts}/{progress.unlock_after}).
                </p>
                {!confirmSolution ? (
                  <button
                    type="button"
                    className="btn btn-ghost btn-sm"
                    onClick={() => setConfirmSolution(true)}
                  >
                    Destrabar igual…
                  </button>
                ) : (
                  <div className="confirm-inline" role="alertdialog">
                    <p className="small">
                      <strong>¿Seguro que querés ver la solución?</strong> Revisá primero las 3
                      pistas; va a quedar registrado que la consultaste.
                    </p>
                    <div className="row-gap">
                      <button
                        type="button"
                        className="btn btn-danger btn-sm"
                        onClick={() => handleRevealSolution(true)}
                      >
                        Sí, mostrar solución
                      </button>
                      <button
                        type="button"
                        className="btn btn-secondary btn-sm"
                        onClick={() => setConfirmSolution(false)}
                      >
                        Seguir intentando
                      </button>
                    </div>
                  </div>
                )}
              </div>
            )}
          </section>

          {/* Historial de intentos */}
          {attempts.length > 0 && (
            <section className="helper-section">
              <details>
                <summary className="helper-summary">
                  Historial de intentos ({attempts.length})
                </summary>
                <ul className="attempts-list">
                  {attempts.map((a) => (
                    <li key={a.id} className="attempt-row">
                      <span className={a.passed ? 'ok-text' : 'fail-text'}>
                        {a.passed ? '✔ Pasó' : `✘ ${a.status}`}
                      </span>
                      <span className="attempt-headline">{a.summary.headline}</span>
                      <span className="muted small">{formatDate(a.at)}</span>
                    </li>
                  ))}
                </ul>
              </details>
            </section>
          )}
        </div>

        {/* Columna derecha: pestañas de código, editor y resultados de tests */}
        <div className="pane pane-right">
          <div className="editor-toolbar">
            <div className="tab-bar" role="tablist" aria-label="Archivos del ejercicio">
              {allTabs.map((t) => (
                <button
                  key={t.path}
                  type="button"
                  role="tab"
                  aria-selected={activeTabInfo?.path === t.path}
                  className={`tab-btn ${activeTabInfo?.path === t.path ? 'active' : ''}`}
                  onClick={() => setActiveTab(t.path)}
                >
                  {t.readonly && <span title="Solo lectura">🔒 </span>}
                  {t.path}
                </button>
              ))}
            </div>

            <div className="toolbar-actions">
              <span className="save-indicator muted small" aria-live="polite">
                {saveState === 'saving'
                  ? 'Guardando…'
                  : saveState === 'saved'
                  ? 'Guardado'
                  : saveState === 'error'
                  ? 'Error al guardar'
                  : ''}
              </span>

              {!confirmReset ? (
                <button
                  type="button"
                  className="btn btn-ghost btn-sm"
                  onClick={() => setConfirmReset(true)}
                  disabled={running}
                >
                  Restaurar inicial
                </button>
              ) : (
                <span className="row-gap">
                  <button
                    type="button"
                    className="btn btn-danger btn-sm"
                    onClick={handleResetCode}
                  >
                    Confirmar reset
                  </button>
                  <button
                    type="button"
                    className="btn btn-secondary btn-sm"
                    onClick={() => setConfirmReset(false)}
                  >
                    Cancelar
                  </button>
                </span>
              )}

              <button
                type="button"
                className="btn btn-primary"
                onClick={handleRun}
                disabled={running}
                title="Atajo: Ctrl+Enter (o Cmd+Enter)"
              >
                {running ? 'Ejecutando…' : '▶ Ejecutar tests'}
              </button>
            </div>
          </div>

          <div className="editor-container">
            {activeTabInfo && (
              <CodeEditor
                path={activeTabInfo.path}
                value={activeContent}
                readonly={activeTabInfo.readonly}
                dark={dark}
                onChange={handleCodeChange}
                onRun={handleRun}
              />
            )}
          </div>

          <div className="results-panel" aria-live="polite">
            {running && (
              <div className="results-placeholder">
                Corriendo en una VM de Elixir aislada…
              </div>
            )}

            {!running && !result && (
              <div className="results-placeholder muted">
                Editá el código y presioná <strong>Ejecutar tests</strong> (o{' '}
                <kbd>Ctrl</kbd>+<kbd>Enter</kbd>) para ver el resultado detallado.
              </div>
            )}

            {!running && result && <ResultsView result={result} />}
          </div>
        </div>
      </div>
    </div>
  );
}

function ResultsView({ result }: { result: RunResult }) {
  const bannerClass =
    result.status === 'passed' || result.status === 'stage_passed'
      ? 'banner-passed'
      : result.status === 'compile_error'
      ? 'banner-warn'
      : 'banner-failed';

  return (
    <div className="results-content">
      <div className={`banner ${bannerClass}`}>
        <strong>{result.headline}</strong>
        <span className="small">{result.elapsed_ms} ms</span>
      </div>

      {result.compile_errors.length > 0 && (
        <div className="diag-list">
          {result.compile_errors.map((err, i) => (
            <div key={i} className="diag-card diag-error">
              <div className="diag-header">
                <strong>Error de compilación</strong>
                {err.where && <code>{err.where}</code>}
              </div>
              <p className="diag-explain">{err.explanation}</p>
              <pre className="code-output">{err.message}</pre>
            </div>
          ))}
        </div>
      )}

      {result.warnings.length > 0 && (
        <details className="warnings-box">
          <summary>Advertencias del compilador ({result.warnings.length})</summary>
          {result.warnings.map((w, i) => (
            <div key={i} className="diag-card diag-warn">
              {w.where && <code>{w.where}</code>}
              <p className="diag-explain">{w.explanation}</p>
              <pre className="code-output">{w.message}</pre>
            </div>
          ))}
        </details>
      )}

      {result.bug_results && result.bug_results.length > 0 && (
        <div className="bugs-box">
          <h4>Validación contra implementaciones con bugs</h4>
          <ul className="bugs-list">
            {result.bug_results.map((b) => (
              <li key={b.id} className={b.detected ? 'ok-text' : 'fail-text'}>
                <strong>{b.detected ? '✔ Detectado:' : '✘ No detectado:'}</strong> {b.title}
              </li>
            ))}
          </ul>
        </div>
      )}

      {result.module_failures.length > 0 && (
        <div className="diag-list">
          {result.module_failures.map((f, i) => (
            <div key={i} className="diag-card diag-error">
              <strong>Falla al iniciar el módulo de tests</strong>
              {f.explanation && <p className="diag-explain">{f.explanation}</p>}
              {f.message && <pre className="code-output">{f.message}</pre>}
            </div>
          ))}
        </div>
      )}

      {result.tests.length > 0 && (
        <ul className="tests-list">
          {result.tests.map((t) => (
            <TestCard key={t.id} test={t} />
          ))}
        </ul>
      )}

      {result.output && (
        <div className="io-box">
          <div className="io-label">Salida general (IO.puts / IO.inspect)</div>
          <pre className="code-output">{result.output}</pre>
        </div>
      )}

      {result.raw_output && (
        <details className="io-box">
          <summary className="io-label">Salida cruda de la VM</summary>
          <pre className="code-output">{result.raw_output}</pre>
        </details>
      )}
    </div>
  );
}

function TestCard({ test }: { test: TestEntry }) {
  const passed = test.status === 'passed';

  return (
    <li className={`test-card ${passed ? 'test-passed' : 'test-failed'}`}>
      <div className="test-header">
        <span className="test-icon" aria-hidden="true">
          {passed ? '✔' : '✘'}
        </span>
        <span className="test-title">
          {test.describe && <span className="test-describe">{test.describe} › </span>}
          {test.name}
        </span>
        {test.duration_ms !== null && (
          <span className="muted small">{test.duration_ms} ms</span>
        )}
      </div>

      {test.failures.map((f, idx) => (
        <div key={idx} className="failure-detail">
          {f.explanation && <p className="failure-explain">{f.explanation}</p>}

          {f.location && (
            <div className="small muted">
              En <code>{f.location.file}:{f.location.line}</code>
              {f.exception ? ` (${f.exception})` : ''}
            </div>
          )}

          {f.expr && (
            <pre className="code-output">
              <code>{f.expr}</code>
            </pre>
          )}

          {(f.left !== null && f.left !== undefined) ||
          (f.right !== null && f.right !== undefined) ? (
            <div className="diff-grid">
              {f.left !== null && f.left !== undefined && (
                <div>
                  <span className="diff-label">Obtuvo (izquierda)</span>
                  <pre className="code-output">{f.left}</pre>
                </div>
              )}
              {f.right !== null && f.right !== undefined && (
                <div>
                  <span className="diff-label">Esperaba (derecha)</span>
                  <pre className="code-output">{f.right}</pre>
                </div>
              )}
            </div>
          ) : (
            f.message && <pre className="code-output">{f.message}</pre>
          )}

          {f.raw && (
            <details className="raw-details">
              <summary className="small muted">Ver traza completa de ExUnit</summary>
              <pre className="code-output">{f.raw}</pre>
            </details>
          )}
        </div>
      ))}

      {test.output && (
        <div className="io-box">
          <div className="io-label">Salida capturada (IO.puts / IO.inspect)</div>
          <pre className="code-output">{test.output}</pre>
        </div>
      )}
    </li>
  );
}
