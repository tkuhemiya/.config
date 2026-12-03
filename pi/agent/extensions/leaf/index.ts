/**
 * leaf in Rex, driven from Pi.
 *
 * Each /leaf-* command opens leaf in a Rex pane beside this Pi pane.
 * - Reviews (/leaf-annotate-last, /leaf-annotate-file, /leaf-review): S sends
 *   the review straight into Pi.
 * - Everything else leaf sends with @ goes into the leaf inbox. Nothing reaches
 *   the agent until you pick notes with /leaf-inbox and press Enter.
 *
 * rex-shim.sh does the catching: leaf panes run it as their `rex` (LEAF_REX).
 */

import type { FSWatcher } from 'node:fs';
import {
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  rmSync,
  statSync,
  watch,
  writeFileSync,
} from 'node:fs';
import { homedir } from 'node:os';
import { basename, delimiter, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import type {
  ExtensionAPI,
  ExtensionContext,
} from '@earendil-works/pi-coding-agent';

const SHIM = join(dirname(fileURLToPath(import.meta.url)), 'rex-shim.sh');
const WORK = join(homedir(), '.pi', 'agent', 'tmp', 'leaf');
const INBOX_ROOT = join(WORK, 'inbox');
const REX_APP =
  'Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex';

/** A note leaf sent with @, waiting in the inbox. */
type Note = { file: string; time: number; text: string; summary: string };

function onPath(name: string): string | undefined {
  for (const dir of (process.env.PATH ?? '').split(delimiter)) {
    const candidate = join(dir, name);
    if (dir && candidate !== SHIM && existsSync(candidate)) return candidate;
  }
  return undefined;
}

function realRex(): string | undefined {
  const bundled = join(homedir(), REX_APP);
  return onPath('rex') ?? (existsSync(bundled) ? bundled : undefined);
}

/** The inbox folder for a Rex pane. The shim builds the same name. */
function inboxFor(block: string): string {
  return join(INBOX_ROOT, block.replace(/[^A-Za-z0-9_-]/g, '_'));
}

/** leaf's text without the bracketed paste and Enter around it. */
function unwrap(raw: string): string {
  let data: unknown;
  try {
    data = JSON.parse(raw).data;
  } catch {
    return raw.trim();
  }
  return String(data ?? '')
    .replace(/^\x1b\[200~/, '')
    .replace(/\r$/, '')
    .replace(/\x1b\[201~$/, '')
    .trim();
}

function cut(text: string, max: number): string {
  const flat = text.replace(/\s+/g, ' ').trim();
  return flat.length > max ? `${flat.slice(0, max - 1)}…` : flat;
}

/**
 * One row for the inbox, question first, so notes on the same file differ:
 * `Why? · "the selected text" · paper.pdf, page 1, line 15`.
 * leaf starts each note with "From <path> (<title>), <place>. …", puts the
 * selection in a "Selected:" fence, and ends with the question.
 */
function summarize(text: string): string {
  const lines = text
    .split('\n')
    .map((line) => line.trim())
    .filter(Boolean);
  const first = lines[0] ?? '';
  const last = lines.length > 1 ? (lines[lines.length - 1] ?? '') : '';
  const question = last.startsWith('```') ? '' : last;
  const source = first.startsWith('From ')
    ? (first.slice(5).split(/\.(?:\s|$)/)[0] ?? '')
    : '';
  const file = basename(source.split(/ \(|, /)[0] ?? '');
  const place = source.match(/\b(?:pages?|lines?|cells) [^,.()]+/g) ?? [];
  const where = [file, ...place].filter(Boolean).join(', ');
  const selected = text.match(/Selected:\n```[^\n]*\n([\s\S]*?)\n```/)?.[1];
  const parts = [
    question && cut(question, 60),
    selected && `"${cut(selected, 40)}"`,
    where,
  ].filter(Boolean);
  return cut(parts.length ? parts.join(' · ') : first, 120);
}

function readNotes(inbox: string): Note[] {
  if (!existsSync(inbox)) return [];
  return readdirSync(inbox)
    .filter((name) => name.startsWith('msg-') && name.endsWith('.json'))
    .flatMap((name) => {
      const file = join(inbox, name);
      try {
        const text = unwrap(readFileSync(file, 'utf8'));
        return [
          {
            file,
            time: statSync(file).mtimeMs,
            text,
            summary: summarize(text),
          },
        ];
      } catch {
        return [];
      }
    })
    .sort((a, b) => a.time - b.time || a.file.localeCompare(b.file));
}

/** Splits command arguments on spaces, keeping quoted parts together. */
function splitArgs(text: string): string[] {
  const out: string[] = [];
  let current = '';
  let quote: string | null = null;
  for (const ch of text.trim()) {
    if (quote) {
      if (ch === quote) quote = null;
      else current += ch;
    } else if ((ch === '"' || ch === "'") && current === '') {
      quote = ch;
    } else if (/\s/.test(ch)) {
      if (current) out.push(current);
      current = '';
    } else {
      current += ch;
    }
  }
  if (current) out.push(current);
  return out;
}

function lastAssistantText(ctx: ExtensionContext): string | undefined {
  const branch = ctx.sessionManager.getBranch();
  for (let i = branch.length - 1; i >= 0; i--) {
    const entry = branch[i] as {
      type?: string;
      message?: { role?: string; content?: unknown };
    };
    if (entry.type !== 'message' || entry.message?.role !== 'assistant')
      continue;
    const content = entry.message.content;
    const text = Array.isArray(content)
      ? content
          .filter(
            (part): part is { type: 'text'; text: string } =>
              part?.type === 'text',
          )
          .map((part) => part.text)
          .join('\n\n')
      : typeof content === 'string'
        ? content
        : '';
    if (text.trim()) return text;
  }
  return undefined;
}

export default function (pi: ExtensionAPI) {
  const block = process.env.REX_BLOCK;
  let watcher: FSWatcher | undefined;

  function showCount(ctx: ExtensionContext) {
    if (!block || !ctx.hasUI) return;
    const count = readNotes(inboxFor(block)).length;
    ctx.ui.setWidget(
      'leaf-inbox',
      count
        ? [
            `leaf: ${count} note${count === 1 ? '' : 's'} waiting. /leaf-inbox to choose what to send.`,
          ]
        : undefined,
    );
  }

  /** Opens `leaf <args>` in a Rex pane to the right of this one. */
  async function openLeaf(ctx: ExtensionContext, args: string[]) {
    const rex = realRex();
    const leaf = onPath('leaf');
    const missing = !block
      ? "Pi isn't running in a Rex pane."
      : !rex
        ? "Can't find rex."
        : !leaf
          ? "Can't find leaf. Install it: brew install deepanshumishraa/tap/leaf"
          : undefined;
    if (missing || !block || !rex || !leaf) {
      ctx.ui.notify(missing ?? "leaf can't open.", 'error');
      return;
    }
    const result = await pi.exec(rex, [
      'split',
      '-b',
      block,
      '--split=right',
      '--focus=true',
      '-c',
      ctx.cwd,
      '--label',
      'leaf',
      '--json',
      '--',
      '/usr/bin/env',
      `LEAF_REX=${SHIM}`,
      `PI_LEAF_REAL_REX=${rex}`,
      `PI_LEAF_QUEUE_ROOT=${INBOX_ROOT}`,
      `LEAF_AGENT_PANE=${block}`,
      leaf,
      ...args,
    ]);
    if (result.code !== 0)
      ctx.ui.notify(
        `Opening leaf failed: ${(result.stderr || result.stdout).trim()}`,
        'error',
      );
  }

  pi.on('session_start', async (_event, ctx) => {
    if (!block) return;
    const inbox = inboxFor(block);
    mkdirSync(inbox, { recursive: true });
    writeFileSync(join(inbox, 'owner.pid'), String(process.pid));
    watcher?.close();
    watcher = watch(inbox, () => showCount(ctx));
    showCount(ctx);
  });

  pi.on('session_shutdown', async () => {
    watcher?.close();
    watcher = undefined;
    if (!block) return;
    const owner = join(inboxFor(block), 'owner.pid');
    try {
      if (readFileSync(owner, 'utf8').trim() === String(process.pid))
        rmSync(owner);
    } catch {
      // No inbox was opened.
    }
  });

  pi.registerCommand('leaf-annotate-last', {
    description:
      'Annotate the last assistant message in leaf. S sends the notes here.',
    handler: async (_args, ctx) => {
      const text = lastAssistantText(ctx);
      if (!text) {
        ctx.ui.notify("There's no assistant message with text yet.", 'warning');
        return;
      }
      mkdirSync(WORK, { recursive: true });
      const file = join(WORK, `last-message-${Date.now()}.md`);
      writeFileSync(file, text);
      await openLeaf(ctx, [
        'plan',
        '--title',
        'last message',
        '--reply-to',
        block ?? '',
        file,
      ]);
    },
  });

  pi.registerCommand('leaf-annotate-file', {
    description: 'Annotate a Markdown file in leaf. S sends the notes here.',
    handler: async (args, ctx) => {
      const [file] = splitArgs(args);
      if (!file) {
        ctx.ui.notify('Name a file: /leaf-annotate-file plan.md', 'warning');
        return;
      }
      await openLeaf(ctx, [
        'plan',
        '--reply-to',
        block ?? '',
        resolve(ctx.cwd, file),
      ]);
    },
  });

  pi.registerCommand('leaf-review', {
    description:
      'Review changes in leaf: [--staged | --branch | main...HEAD | PR url]. S sends the review here.',
    handler: async (args, ctx) =>
      openLeaf(ctx, ['review', '--reply-to', block ?? '', ...splitArgs(args)]),
  });

  const viewers: Array<
    [name: string, description: string, leafArgs: (args: string[]) => string[]]
  > = [
    [
      'leaf-open',
      'Open a file, URL or database in leaf. @ notes go to the leaf inbox.',
      (a) => ['open', ...a],
    ],
    [
      'leaf-diff',
      'Open a diff in leaf: [--staged | --branch | range | PR url]. Notes go to the leaf inbox.',
      (a) => ['diff', ...a],
    ],
    [
      'leaf-pr',
      'Open pull requests in leaf: [number | owner/repo#n | url]. Notes go to the leaf inbox.',
      (a) => ['pr', ...a],
    ],
    [
      'leaf-board',
      'Open a whiteboard in leaf: [file.excalidraw]. @ notes go to the leaf inbox.',
      (a) => ['board', ...a],
    ],
    [
      'leaf-browser',
      'Open the leaf browser: [url]. Notes from alt+p go to the leaf inbox.',
      (a) => ['browser', ...a],
    ],
  ];
  for (const [name, description, leafArgs] of viewers) {
    pi.registerCommand(name, {
      description,
      handler: async (args, ctx) => openLeaf(ctx, leafArgs(splitArgs(args))),
    });
  }

  pi.registerCommand('leaf-inbox', {
    description: 'Choose leaf notes to put in the editor, or drop them.',
    handler: async (_args, ctx) => {
      if (!block) {
        ctx.ui.notify(
          "Pi isn't running in a Rex pane, so there's no leaf inbox.",
          'error',
        );
        return;
      }
      const notes = readNotes(inboxFor(block));
      if (!notes.length) {
        ctx.ui.notify('The leaf inbox is empty.', 'info');
        return;
      }
      const checked = new Set(notes.map((note) => note.file));
      while (true) {
        const rows = notes.map(
          (note, i) =>
            `${checked.has(note.file) ? '[x]' : '[ ]'} ${i + 1}. ${note.summary}`,
        );
        const send = `Put ${checked.size} checked in the editor`;
        const drop = `Drop ${checked.size} checked`;
        const choice = await ctx.ui.select(
          'leaf inbox: pick a note to check or uncheck it',
          [...rows, send, drop, 'Close'],
        );
        if (choice === undefined || choice === 'Close') return;
        const row = rows.indexOf(choice);
        if (row >= 0) {
          const file = notes[row].file;
          if (checked.has(file)) checked.delete(file);
          else checked.add(file);
          continue;
        }
        const picked = notes.filter((note) => checked.has(note.file));
        if (!picked.length) {
          ctx.ui.notify('No notes are checked.', 'warning');
          continue;
        }
        if (choice === send) {
          const body = picked.map((note) => note.text).join('\n\n---\n\n');
          const draft = ctx.ui.getEditorText().trim();
          ctx.ui.setEditorText(draft ? `${draft}\n\n${body}` : body);
        }
        for (const note of picked) rmSync(note.file, { force: true });
        showCount(ctx);
        ctx.ui.notify(
          choice === send
            ? `${picked.length} note${picked.length === 1 ? ' is' : 's are'} in the editor. Press Enter to send.`
            : `Dropped ${picked.length} note${picked.length === 1 ? '' : 's'}.`,
          'info',
        );
        return;
      }
    },
  });
}
