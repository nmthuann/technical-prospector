// Chạy: node --test tests/*.test.mjs   (cần git và sh; trên Windows chạy trong Git Bash)
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { appendFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..')
const SH = {
  workspace: join(ROOT, 'shared/scripts/workspace.sh'),
  recon: join(ROOT, 'shared/scripts/recon.sh'),
  hotspots: join(ROOT, 'skills/onboarding/scripts/hotspots.sh'),
  env: join(ROOT, 'skills/local-setup/scripts/check-env.sh'),
  cite: join(ROOT, 'shared/scripts/check-citations.sh'),
}
const tmp = () => realpathSync.native(mkdtempSync(join(tmpdir(), 'tp-')))
const sh = (script, args, env = {}) => {
  const r = spawnSync('sh', [script, ...args].map((a) => a.replaceAll('\\', '/')), {
    encoding: 'utf8', env: { ...process.env, GIT_CONFIG_GLOBAL: '/dev/null', ...env },
  })
  return { code: r.status, out: r.stdout ?? '', err: r.stderr ?? '' }
}
const git = (cwd, ...args) => {
  const r = spawnSync('git', ['-C', cwd, '-c', 'user.name=T', '-c', 'user.email=t@example.com', '-c', 'commit.gpgsign=false', ...args], { encoding: 'utf8' })
  assert.equal(r.status, 0, r.stderr)
  return r.stdout
}
function repo(t, remote) {
  const d = tmp()
  t.after(() => rmSync(d, { recursive: true, force: true }))
  const r = join(d, 'my repo') // có dấu cách, để bắt lỗi quote
  mkdirSync(r)
  git(r, 'init', '-q')
  writeFileSync(join(r, 'a.txt'), 'a\n')
  git(r, 'add', '.')
  git(r, 'commit', '-qm', 'init')
  if (remote) git(r, 'remote', 'add', 'origin', remote)
  return { r, home: join(d, 'home'), d }
}
const val = (out, key) => out.match(new RegExp(`^${key}=(.*)$`, 'm'))?.[1]

test('slug giống nhau cho mọi dạng remote và không chứa credential', (t) => {
  for (const url of [
    'https://github.com/Org/App.git',
    'https://user:ghp_SECRET@github.com/Org/App.git',
    'git@github.com:Org/App.git',
    'ssh://git@github.com:22/Org/App',
    'https://github.com/Org/App/',
  ]) {
    const { r, home } = repo(t, url)
    const { out, err } = sh(SH.workspace, ['path', r], { TECHNICAL_PROSPECTOR_HOME: home })
    assert.equal(val(out, 'PROJECT'), 'github.com__org__app', `${url}\n${err}`)
    assert.doesNotMatch(out, /secret/i)
  }
})

test('không có remote hoặc remote là đường dẫn local thì dùng slug local', (t) => {
  for (const url of [undefined, 'D:/repos/app.git', '/srv/app.git', 'file:///srv/app']) {
    const { r, home } = repo(t, url)
    const { out } = sh(SH.workspace, ['path', r], { TECHNICAL_PROSPECTOR_HOME: home })
    assert.match(val(out, 'PROJECT'), /^local__my-repo-\d+$/)
  }
})

test('worktree dùng chung thư mục với repo gốc', (t) => {
  const { r, home, d } = repo(t)
  git(r, 'worktree', 'add', '-q', join(d, 'wt'), '-b', 'x')
  const env = { TECHNICAL_PROSPECTOR_HOME: home }
  assert.equal(val(sh(SH.workspace, ['path', join(d, 'wt')], env).out, 'PROJECT'), val(sh(SH.workspace, ['path', r], env).out, 'PROJECT'))
})

test('path không tạo gì; init mode home không đụng repo và giữ NOTES.md', (t) => {
  const { r, home } = repo(t, 'https://github.com/o/a')
  const env = { TECHNICAL_PROSPECTOR_HOME: home }
  sh(SH.workspace, ['path', r], env)
  assert.equal(existsSync(home), false)
  const out = val(sh(SH.workspace, ['init', r], env).out, 'OUTPUT')
  appendFileSync(join(out, 'NOTES.md'), 'của tôi')
  sh(SH.workspace, ['init', r], env)
  assert.match(readFileSync(join(out, 'NOTES.md'), 'utf8'), /của tôi/)
  assert.equal(git(r, 'status', '--porcelain'), '')
})

test('từ chối thư mục cá nhân nằm trong repo hoặc là đường dẫn tương đối', (t) => {
  const { r } = repo(t)
  for (const p of [r, join(r, 'docs', 'x')]) {
    const res = sh(SH.workspace, ['init', r], { TECHNICAL_PROSPECTOR_HOME: p })
    assert.equal(res.code, 1, res.out)
  }
  assert.equal(sh(SH.workspace, ['init', r], { TECHNICAL_PROSPECTOR_HOME: 'rel' }).code, 1)
  assert.equal(git(r, 'status', '--porcelain'), '')
})

test('mode repo ẩn bằng info/exclude, giữ rule cũ, được nhận lại ở lần sau', (t) => {
  const { r, home } = repo(t)
  const ex = join(r, '.git/info/exclude')
  writeFileSync(ex, 'old-rule') // thiếu newline cuối
  const env = { TECHNICAL_PROSPECTOR_HOME: home }
  assert.equal(sh(SH.workspace, ['init', r, 'repo'], env).code, 0)
  sh(SH.workspace, ['init', r, 'repo'], env)
  assert.deepEqual(readFileSync(ex, 'utf8').trim().split('\n'), ['old-rule', '/.technical-prospector/'])
  assert.equal(git(r, 'status', '--porcelain'), '')
  assert.equal(val(sh(SH.workspace, ['path', r], env).out, 'MODE'), 'repo')
})

test('mode repo từ chối khi .technical-prospector đã được track', (t) => {
  const { r, home } = repo(t)
  mkdirSync(join(r, '.technical-prospector'))
  writeFileSync(join(r, '.technical-prospector/x.md'), 'x')
  git(r, 'add', '.'); git(r, 'commit', '-qm', 'x')
  const env = { TECHNICAL_PROSPECTOR_HOME: home }
  assert.equal(sh(SH.workspace, ['init', r, 'repo'], env).code, 1)
  assert.equal(val(sh(SH.workspace, ['path', r], env).out, 'MODE'), 'home')
})

test('recon liệt kê đúng nhóm, bỏ file bị ignore, không sửa repo', (t) => {
  const { r } = repo(t)
  mkdirSync(join(r, 'docs')); mkdirSync(join(r, 'node_modules'))
  for (const f of ['AGENTS.md', 'package.json', 'pnpm-lock.yaml', 'compose.yaml', '.env.example', 'docs/kiến-trúc.md', 'node_modules/package.json']) writeFileSync(join(r, f), '')
  writeFileSync(join(r, '.env'), 'TOKEN=s3cr3t'); writeFileSync(join(r, '.gitignore'), 'node_modules\n.env\n')
  const before = git(r, 'status', '--porcelain')
  const { code, out, err } = sh(SH.recon, [r])
  assert.equal(code, 0, err)
  for (const s of ['AGENTS.md', 'package.json', 'pnpm-lock.yaml', 'compose.yaml', '.env.example', 'docs/kiến-trúc.md']) assert.ok(out.includes(`\n${s}`), s)
  assert.doesNotMatch(out, /node_modules|s3cr3t/)
  assert.equal(git(r, 'status', '--porcelain'), before)
})

test('hotspots đếm churn và bug-fix, bỏ lock file', (t) => {
  const { r } = repo(t)
  for (const [i, m] of ['feat: x', 'fix: y', 'chore: prefix z', 'sửa lỗi w'].entries()) {
    writeFileSync(join(r, 'a.txt'), `${i}`); writeFileSync(join(r, 'pnpm-lock.yaml'), `${i}`)
    git(r, 'add', '.'); git(r, 'commit', '-qm', m)
  }
  const { code, out, err } = sh(SH.hotspots, [r])
  assert.equal(code, 0, err)
  assert.match(out, / 5 a\.txt/)
  assert.match(out, /bugfix_commits: 2/) // "prefix" không được tính
  assert.match(out, /1 \| 100% \| a\.txt/)
  assert.doesNotMatch(out, /pnpm-lock/)
})

test('check-env báo trạng thái và không bao giờ in giá trị', (t) => {
  const { r } = repo(t)
  const ex = join(r, '.env.example'), env = join(r, '.env')
  writeFileSync(ex, 'PORT=3000\nDB_URL=\nJWT="changeme"\nKEY=\nEMPTY=\nMISS=\nQ=\n')
  writeFileSync(env, [
    'PORT=3000', 'export DB_URL=postgres://u:LEAKpw@h/db', 'JWT="changeme"',
    'KEY="-----BEGIN', 'LEAKabc==', 'END-----"', 'EMPTY= # chú thích', "Q='LEAK#x'", 'LEAKEXTRA=1', 'LEAKgarbage', '',
  ].join('\r\n'))
  let res = sh(SH.env, [ex, env])
  assert.equal(res.code, 1)
  assert.match(res.out, /GIT=NOT_IGNORED/)
  assert.doesNotMatch(res.out + res.err, /LEAK/)
  for (const [s, k] of [['SAME_AS_EXAMPLE', 'PORT'], ['SET', 'DB_URL'], ['PLACEHOLDER', 'JWT'], ['SET', 'KEY'], ['EMPTY', 'EMPTY'], ['MISSING', 'MISS'], ['SET', 'Q']])
    assert.match(res.out, new RegExp(`^${s} +${k}$`, 'm'))
  assert.match(res.out, /extra_keys=1 unparsed_lines=1/)

  writeFileSync(join(r, '.git/info/exclude'), '.env\n')
  writeFileSync(ex, 'PORT=3000\n')
  res = sh(SH.env, [ex, env])
  assert.equal(res.code, 0, res.out + res.err)
  assert.match(res.out, /GIT=IGNORED/)

  git(r, 'add', '-f', '.env')
  assert.match(sh(SH.env, [ex, env]).out, /GIT=TRACKED/)
})

test('check-env chịu được file mẫu rỗng', (t) => {
  const { r } = repo(t)
  writeFileSync(join(r, 'e'), ''); writeFileSync(join(r, '.env'), 'LEAK=1\n')
  assert.doesNotMatch(sh(SH.env, [join(r, 'e'), join(r, '.env')]).out, /LEAK/)
})

test('check-citations bắt file thiếu, dòng ngoài phạm vi, đường dẫn rút gọn mơ hồ', (t) => {
  const { r } = repo(t)
  for (const p of ['x/auth', 'y', 'y/(group)/[id]']) mkdirSync(join(r, p), { recursive: true })
  for (const p of ['x/auth/s.ts', 'x/dup.ts', 'y/dup.ts', 'y/(group)/[id]/page.tsx']) writeFileSync(join(r, p), '1\n2\n3\n')
  const doc = join(r, '..', 'd.md')
  writeFileSync(doc, 'Đúng: `x/auth/s.ts:1-3`, [Verified: auth/s.ts:2], `y/(group)/[id]/page.tsx:3`, http://127.0.0.1:3600, home:9432, example.com:443\n')
  let res = sh(SH.cite, [r, doc])
  assert.equal(res.code, 0, res.out + res.err)
  assert.match(res.out, /citations=3 bad=0/)
  writeFileSync(doc, '`x/auth/s.ts:2,4` `no/file.ts:1` `dup.ts:1`\n')
  res = sh(SH.cite, [r, doc])
  assert.equal(res.code, 1)
  for (const s of [/OUT_OF_RANGE +x\/auth\/s\.ts/, /MISSING +no\/file\.ts/, /AMBIGUOUS\(2\) dup\.ts/, /citations=3 bad=3/]) assert.match(res.out, s)
})
