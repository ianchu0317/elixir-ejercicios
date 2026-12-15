export type ExerciseStatus = 'pending' | 'in_progress' | 'solved';
export type ExerciseType =
  | 'predict'
  | 'complete'
  | 'implement'
  | 'find_bug'
  | 'project'
  | 'write_tests';

export interface ModuleSummaryItem {
  id: string;
  title: string;
  total: number;
  solved: number;
  in_progress: number;
}

export interface ModulesResponse {
  modules: ModuleSummaryItem[];
  total: number;
  solved: number;
}

export interface Reading {
  title: string;
  url: string;
}

export interface Question {
  id: string;
  question: string;
  answer: string;
  revealed: boolean;
}

export interface ModuleExerciseItem {
  id: string;
  title: string;
  type: ExerciseType;
  status: ExerciseStatus;
}

export interface ModuleDetail {
  id: string;
  title: string;
  summary?: string;
  readings: Reading[];
  theory: string;
  exercises: ModuleExerciseItem[];
  questions: Question[];
}

export interface ExerciseFile {
  path: string;
  content: string;
  initial?: string;
  readonly?: boolean;
}

export interface ExerciseProgress {
  exercise_id: string;
  status: ExerciseStatus;
  hints_used: number;
  failed_attempts: number;
  attempts_count: number;
  stages_passed: number;
  solution_viewed_at: string | null;
  solved_at: string | null;
  updated_at: string | null;
  solution_unlocked: boolean;
  unlock_after: number;
}

export interface AttemptItem {
  id: number;
  at: string;
  passed: boolean;
  status: string;
  summary: {
    headline: string;
    summary: { total: number; passed: number; failed: number };
    stages_passed?: number | null;
  };
}

export interface StageInfo {
  id: string;
  title: string;
  unlocked?: boolean;
  passed?: boolean;
}

export interface ExerciseDetail {
  id: string;
  module_id: string;
  module_title: string;
  title: string;
  type: ExerciseType;
  statement: string;
  files: ExerciseFile[];
  visible_tests: { path: string; content: string }[];
  hints_total: number;
  hints: string[];
  stages: StageInfo[];
  bugs_total: number;
  progress: ExerciseProgress;
  solution: { path: string; content: string }[] | null;
  attempts: AttemptItem[];
  prev: string | null;
  next: string | null;
}

export interface CompileDiagnostic {
  file: string | null;
  line: number | null;
  column: number | null;
  message: string;
  severity: string;
  where: string | null;
  explanation: string;
}

export interface TestFailure {
  kind: string;
  exception?: string | null;
  message?: string;
  explanation?: string | null;
  expr?: string | null;
  left?: string | null;
  right?: string | null;
  location?: { file: string; line: number } | null;
  stacktrace?: string;
  raw?: string;
}

export interface TestEntry {
  id: string;
  name: string;
  describe: string | null;
  file: string | null;
  status: 'passed' | 'failed' | 'skipped' | 'timeout' | 'crashed';
  duration_ms: number | null;
  output: string;
  logs: string;
  failures: TestFailure[];
}

export interface BugResult {
  id: string;
  title: string;
  detected: boolean;
  headline: string;
}

export interface RunResult {
  status:
    | 'passed'
    | 'stage_passed'
    | 'failed'
    | 'compile_error'
    | 'timeout'
    | 'memory'
    | 'crashed';
  headline: string;
  summary: { total: number; passed: number; failed: number };
  tests: TestEntry[];
  compile_errors: CompileDiagnostic[];
  warnings: CompileDiagnostic[];
  module_failures: TestFailure[];
  output: string;
  raw_output: string;
  elapsed_ms: number;
  stages?: StageInfo[];
  stages_passed?: number;
  bug_results?: BugResult[];
}
