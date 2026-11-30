#!/usr/bin/env node
// Đồng bộ shared/ vào từng skill, kiểm tra hợp lệ, đóng gói dist/<skill>.zip.
//   node scripts/build.mjs           đồng bộ + kiểm tra + đóng gói
//   node scripts/build.mjs --check   chỉ kiểm tra, không ghi gì
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs'
import { createHash } from 'node:crypto'
import { deflateRawSync } from 'node:zlib'
import { dirname, join, posix } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..')
const SKILLS = ['onboarding', 'local-setup', 'architecture-discovery']
// Mỗi zip phải tự đủ khi cài riêng, nên file dùng chung được chép vào từng skill.
const SHARED = {
  'references/principles.md': SKILLS,
  'references/output-location.md': SKILLS,
  'scripts/workspace.sh': SKILLS,
  'scripts/recon.sh': SKILLS,
  'scripts/check-citations.sh': SKILLS,
}
const check = process.argv.includes('--check')
const errors = []
const read = (p) => readFileSync(p, 'utf8').replace(/\r\n/g, '\n')

function walk(dir, prefix = '') {
  return readdirSync(dir, { withFileTypes: true })
    .flatMap((e) => (e.isDirectory() ? walk(join(dir, e.name), `${prefix}${e.name}/`) : [prefix + e.name]))
    .sort()
}

for (const [file, skills] of Object.entries(SHARED)) {
  const src = read(join(ROOT, 'shared', file))
  for (const skill of skills) {
    const dest = join(ROOT, 'skills', skill, file)
    if (existsSync(dest) && read(dest) === src) continue
    if (check) errors.push(`${skill}/${file} lệch với shared/, hãy chạy build`)
    else { mkdirSync(dirname(dest), { recursive: true }); writeFileSync(dest, src) }
  }
}

function validate(skill) {
  const dir = join(ROOT, 'skills', skill)
  const fail = (m) => errors.push(`${skill}: ${m}`)
  const md = read(join(dir, 'SKILL.md'))
  const fm = md.match(/^---\n([\s\S]*?)\n---\n/)
  if (!fm) return fail('SKILL.md thiếu frontmatter')
  const field = (k) => fm[1].match(new RegExp(`^${k}: (.+)$`, 'm'))?.[1] ?? ''
  const desc = field('description')
  if (field('name') !== skill) fail(`name "${field('name')}" khác tên thư mục`)
  if (!desc || desc.length > 1024) fail(`description dài ${desc.length}, cần 1-1024 ký tự`)
  if (/[<>]/.test(desc)) fail('description không được chứa < hoặc >')
  if (/: | #/.test(desc)) fail('description chứa ": " hoặc " #", YAML sẽ hiểu sai')
  if (md.split('\n').length > 500) fail('SKILL.md dài hơn 500 dòng')

  const files = walk(dir)
  for (const f of files.filter((f) => f.endsWith('.md'))) {
    const text = read(join(dir, f))
    for (const [, link] of text.matchAll(/\]\(([^)#\s]+)\)/g)) {
      if (/^[a-z]+:/i.test(link)) continue
      if (!files.includes(posix.normalize(posix.join(posix.dirname(f), link)))) fail(`${f} trỏ tới file không có: ${link}`)
    }
    for (const [, s] of text.matchAll(/<skill-dir>\/([\w./-]+\.sh)/g)) {
      if (!files.includes(s)) fail(`${f} gọi script không có: ${s}`)
    }
    if ((text.match(/^ *```/gm) ?? []).length % 2) fail(`${f} có khối code chưa đóng`)
  }
}
SKILLS.forEach(validate)

const extra = readdirSync(join(ROOT, 'skills')).filter((d) => !SKILLS.includes(d))
if (extra.length) errors.push(`skills/ có mục chưa khai báo trong build.mjs: ${extra.join(', ')}`)

if (errors.length) {
  console.error(errors.map((e) => `✗ ${e}`).join('\n'))
  process.exit(1)
}
if (check) { console.log('✓ Hợp lệ'); process.exit(0) }

// ZIP writer tối giản: timestamp cố định để cùng nội dung luôn cho cùng file.
const CRC = Array.from({ length: 256 }, (_, n) => {
  for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1
  return n >>> 0
})
const crc32 = (b) => { let c = ~0; for (const x of b) c = CRC[(c ^ x) & 255] ^ (c >>> 8); return ~c >>> 0 }

function zip(entries) {
  const local = [], central = []
  let offset = 0
  for (const { name, data, mode } of entries) {
    const nameBuf = Buffer.from(name), body = deflateRawSync(data, { level: 9 })
    const common = Buffer.alloc(26)
    common.writeUInt16LE(20, 0)      // version needed
    common.writeUInt16LE(0x0800, 2)  // tên file UTF-8
    common.writeUInt16LE(8, 4)       // deflate
    common.writeUInt16LE(0, 6)       // 00:00
    common.writeUInt16LE(0x21, 8)    // 1980-01-01
    common.writeUInt32LE(crc32(data), 10)
    common.writeUInt32LE(body.length, 14)
    common.writeUInt32LE(data.length, 18)
    common.writeUInt16LE(nameBuf.length, 22)
    local.push(Buffer.from('PK\x03\x04', 'latin1'), common, nameBuf, body)
    const tail = Buffer.alloc(14)
    tail.writeUInt32LE((mode << 16) >>> 0, 6) // quyền Unix
    tail.writeUInt32LE(offset, 10)
    central.push(Buffer.from('PK\x01\x02\x14\x03', 'latin1'), common, tail, nameBuf)
    offset += 4 + common.length + nameBuf.length + body.length
  }
  const dir = Buffer.concat(central), end = Buffer.alloc(22)
  end.write('PK\x05\x06', 0, 'latin1')
  end.writeUInt16LE(entries.length, 8)
  end.writeUInt16LE(entries.length, 10)
  end.writeUInt32LE(dir.length, 12)
  end.writeUInt32LE(offset, 16)
  return Buffer.concat([...local, dir, end])
}

mkdirSync(join(ROOT, 'dist'), { recursive: true })
for (const skill of SKILLS) {
  const dir = join(ROOT, 'skills', skill)
  const entries = walk(dir).map((f) => ({
    name: `${skill}/${f}`,
    data: Buffer.from(read(join(dir, f))),
    mode: f.endsWith('.sh') ? 0o100755 : 0o100644,
  }))
  const buf = zip(entries)
  writeFileSync(join(ROOT, 'dist', `${skill}.zip`), buf)
  const sha = createHash('sha256').update(buf).digest('hex').slice(0, 12)
  console.log(`✓ dist/${skill}.zip  ${entries.length} file  ${(buf.length / 1024).toFixed(1)} KB  sha256 ${sha}`)
}
