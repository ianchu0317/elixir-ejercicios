import { useCallback, useEffect, useState } from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { api } from './api';
import { Sidebar } from './components/Sidebar';
import { ExercisePage } from './pages/ExercisePage';
import { ModulePage } from './pages/ModulePage';
import type { ModulesResponse } from './types';

function initialDarkMode(): boolean {
  const saved = window.localStorage.getItem('dojo-theme');
  if (saved === 'dark') return true;
  if (saved === 'light') return false;
  return window.matchMedia?.('(prefers-color-scheme: dark)').matches ?? true;
}

export function App() {
  const [modulesData, setModulesData] = useState<ModulesResponse | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [dark, setDark] = useState<boolean>(initialDarkMode);

  useEffect(() => {
    document.documentElement.setAttribute('data-theme', dark ? 'dark' : 'light');
    window.localStorage.setItem('dojo-theme', dark ? 'dark' : 'light');
  }, [dark]);

  const refreshSummary = useCallback(() => {
    api
      .getModules()
      .then((res) => {
        setModulesData(res);
        setLoadError(null);
      })
      .catch((e) =>
        setLoadError(e instanceof Error ? e.message : 'No se pudo conectar con el servidor')
      );
  }, []);

  useEffect(() => {
    refreshSummary();
  }, [refreshSummary]);

  const firstModuleId = modulesData?.modules[0]?.id;

  return (
    <BrowserRouter>
      <div className="app-shell">
        <Sidebar
          data={modulesData}
          dark={dark}
          onToggleDark={() => setDark((d) => !d)}
          onRefresh={refreshSummary}
        />

        <main className="main-area">
          {loadError && (
            <div className="page-container">
              <div className="banner banner-failed">{loadError}</div>
            </div>
          )}

          <Routes>
            <Route
              path="/"
              element={
                firstModuleId ? (
                  <Navigate to={`/m/${firstModuleId}`} replace />
                ) : (
                  <div className="page-container muted">Cargando catálogo…</div>
                )
              }
            />
            <Route
              path="/m/:moduleId"
              element={<ModulePage onProgressChange={refreshSummary} />}
            />
            <Route
              path="/e/:moduleId/:slug"
              element={<ExercisePage dark={dark} onProgressChange={refreshSummary} />}
            />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </main>
      </div>
    </BrowserRouter>
  );
}
