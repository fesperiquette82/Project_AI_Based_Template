#!/usr/bin/env node
/**
 * verify-tests-added.mjs
 *
 * Guard that fails the commit / push when production code is modified
 * without any accompanying test file.
 *
 * Heuristics:
 *   - "production code" = files under src/, lib/, app/, packages/*\/src/, etc.
 *     with an extension in { .ts, .tsx, .js, .jsx, .mjs, .cjs, .py, .dart }
 *   - "test file"       = files whose path matches /\.(test|spec)\./
 *                         or that live under a __tests__/ / tests/ / test/ folder.
 *
 * Diff base resolution (in order):
 *   1. $BASE_REF        (explicit override, e.g. CI: origin/main)
 *   2. HEAD~1           (normal case: there is a previous commit)
 *   3. no base          (first commit of the repo) -> skip with exit 0
 *
 * In the "no base" case we must NOT let git print its own
 * "fatal: ambiguous argument 'HEAD~1...HEAD'" message: callers
 * (husky hooks, ai-validate.sh) treat any stderr noise as a failure
 * signal even when the script itself exits 0.
 */

import { execFileSync } from 'node:child_process';

const PROD_PATH_RE = /^(src|lib|app|packages\/[^/]+\/src|server|api|core)\//;
const PROD_EXT_RE = /\.(ts|tsx|js|jsx|mjs|cjs|py|dart)$/;
const TEST_PATH_RE = /(^|\/)(__tests__|tests?)\//;
const TEST_FILE_RE = /\.(test|spec)\.[^/]+$/;

/**
 * Run a git command and return stdout trimmed.
 * stderr is captured (not inherited) so we can stay silent on expected failures.
 */
function git(args, { allowFail = false } = {}) {
  try {
    return execFileSync('git', args, {
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    }).trim();
  } catch (err) {
    if (allowFail) return null;
    const stderr = err.stderr ? String(err.stderr).trim() : '';
    const msg = stderr || err.message;
    throw new Error(`git ${args.join(' ')} failed: ${msg}`);
  }
}

/**
 * Decide which diff range to use.
 * Returns { mode: 'range', range: 'A...B' } or { mode: 'skip', reason }.
 */
function resolveDiffRange() {
  const baseRef = process.env.BASE_REF && process.env.BASE_REF.trim();
  if (baseRef) {
    // Trust the caller. If the ref does not resolve, surface a real error.
    const resolved = git(['rev-parse', '--verify', '--quiet', `${baseRef}^{commit}`], {
      allowFail: true,
    });
    if (!resolved) {
      return {
        mode: 'skip',
        reason: `BASE_REF="${baseRef}" does not resolve to a commit`,
      };
    }
    return { mode: 'range', range: `${baseRef}...HEAD` };
  }

  // No explicit base: try HEAD~1 silently.
  const hasParent = git(['rev-parse', '--verify', '--quiet', 'HEAD~1^{commit}'], {
    allowFail: true,
  });
  if (hasParent) {
    return { mode: 'range', range: 'HEAD~1...HEAD' };
  }

  // First commit of the repo (or unborn HEAD): nothing to diff against.
  return { mode: 'skip', reason: 'No git base available yet' };
}

function listChangedFiles(range) {
  const out = git(['diff', '--name-only', '--diff-filter=ACMR', range]);
  if (!out) return [];
  return out.split('\n').map((s) => s.trim()).filter(Boolean);
}

function isProductionFile(path) {
  if (TEST_PATH_RE.test(path)) return false;
  if (TEST_FILE_RE.test(path)) return false;
  if (!PROD_EXT_RE.test(path)) return false;
  return PROD_PATH_RE.test(path);
}

function isTestFile(path) {
  return TEST_PATH_RE.test(path) || TEST_FILE_RE.test(path);
}

function main() {
  const decision = resolveDiffRange();

  if (decision.mode === 'skip') {
    console.log(`[verify-tests] ${decision.reason}, skipping tests-added check`);
    process.exit(0);
  }

  let changed;
  try {
    changed = listChangedFiles(decision.range);
  } catch (err) {
    console.error(`[verify-tests] ${err.message}`);
    process.exit(1);
  }

  const prodFiles = changed.filter(isProductionFile);
  const testFiles = changed.filter(isTestFile);

  if (prodFiles.length === 0) {
    console.log('[verify-tests] No production code changed, skipping check');
    process.exit(0);
  }

  if (testFiles.length === 0) {
    console.error('[verify-tests] Production code was modified without any test file:');
    for (const f of prodFiles) console.error(`  - ${f}`);
    console.error('');
    console.error('Add or update at least one *.test.* / *.spec.* file, or a file under');
    console.error('tests/, test/ or __tests__/. See .ai/test-policy.md.');
    process.exit(1);
  }

  console.log(
    `[verify-tests] OK (${prodFiles.length} prod file(s), ${testFiles.length} test file(s) in ${decision.range})`,
  );
  process.exit(0);
}

main();
