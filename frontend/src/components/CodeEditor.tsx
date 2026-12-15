import { useEffect, useRef } from 'react';
import { Compartment, EditorState } from '@codemirror/state';
import { EditorView, keymap } from '@codemirror/view';
import { basicSetup } from 'codemirror';
import { indentWithTab } from '@codemirror/commands';
import { indentUnit, StreamLanguage } from '@codemirror/language';
import { oneDark } from '@codemirror/theme-one-dark';
import { elixir } from 'codemirror-lang-elixir';

interface Props {
  path: string;
  value: string;
  readonly?: boolean;
  dark: boolean;
  onChange?: (next: string) => void;
  onRun?: () => void;
}

const lightTheme = EditorView.theme({
  '&': {
    backgroundColor: '#ffffff',
    color: '#1e293b',
  },
  '.cm-gutters': {
    backgroundColor: '#f8fafc',
    color: '#94a3b8',
    borderRight: '1px solid #e2e8f0',
  },
  '.cm-activeLineGutter': {
    backgroundColor: '#f1f5f9',
  },
  '.cm-activeLine': {
    backgroundColor: '#f8fafc',
  },
});

const baseStyle = EditorView.theme({
  '&': {
    fontSize: '13.5px',
    height: '100%',
  },
  '.cm-scroller': {
    fontFamily: '"JetBrains Mono", "Fira Code", ui-monospace, SFMono-Regular, Menlo, monospace',
    lineHeight: '1.55',
    overflow: 'auto',
  },
});

export function CodeEditor({ path, value, readonly = false, dark, onChange, onRun }: Props) {
  const hostRef = useRef<HTMLDivElement | null>(null);
  const viewRef = useRef<EditorView | null>(null);
  const themeComp = useRef(new Compartment());
  const readComp = useRef(new Compartment());
  const langComp = useRef(new Compartment());
  const onChangeRef = useRef(onChange);
  const onRunRef = useRef(onRun);
  onChangeRef.current = onChange;
  onRunRef.current = onRun;

  const isElixir = path.endsWith('.ex') || path.endsWith('.exs');

  useEffect(() => {
    if (!hostRef.current) return;

    const runKeymap = keymap.of([
      {
        key: 'Mod-Enter',
        run: () => {
          onRunRef.current?.();
          return true;
        },
      },
      indentWithTab,
    ]);

    const state = EditorState.create({
      doc: value,
      extensions: [
        runKeymap,
        basicSetup,
        indentUnit.of('  '),
        EditorState.tabSize.of(2),
        baseStyle,
        langComp.current.of(isElixir ? StreamLanguage.define(elixir) : []),
        themeComp.current.of(dark ? oneDark : lightTheme),
        readComp.current.of([
          EditorState.readOnly.of(readonly),
          EditorView.editable.of(!readonly),
        ]),
        EditorView.updateListener.of((update) => {
          if (update.docChanged) {
            onChangeRef.current?.(update.state.doc.toString());
          }
        }),
      ],
    });

    const view = new EditorView({ state, parent: hostRef.current });
    viewRef.current = view;

    return () => {
      view.destroy();
      viewRef.current = null;
    };
    // Solo recreamos la instancia si cambia el archivo activo (path).
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [path]);

  // Si el contenido cambia desde afuera (reset de código), sincronizamos el doc.
  useEffect(() => {
    const view = viewRef.current;
    if (!view) return;
    const current = view.state.doc.toString();
    if (current !== value) {
      view.dispatch({
        changes: { from: 0, to: current.length, insert: value },
      });
    }
  }, [value]);

  useEffect(() => {
    viewRef.current?.dispatch({
      effects: themeComp.current.reconfigure(dark ? oneDark : lightTheme),
    });
  }, [dark]);

  useEffect(() => {
    viewRef.current?.dispatch({
      effects: readComp.current.reconfigure([
        EditorState.readOnly.of(readonly),
        EditorView.editable.of(!readonly),
      ]),
    });
  }, [readonly]);

  return <div ref={hostRef} className="cm-host" aria-label={`Editor de ${path}`} />;
}
