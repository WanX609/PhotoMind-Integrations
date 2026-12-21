import { readFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'

export const name = 'photomind'
export const inject = ['skills']

const file = fileURLToPath(new URL('./skills/photomind/SKILL.md', import.meta.url))
const summary = {
  name,
  description: 'Draw or paint original artwork, including oil paintings. 请帮我画一幅画、画油画、用 PhotoMind 绘画、改稿或导出 .photomind 和 .impasto。',
  invocation: { modelInvocable: true, userInvocable: true },
  provider: 'dsh-photomind',
  source: 'bundled',
  resourceBase: { kind: 'directory', path: file.replaceAll('\\', '/').slice(0, -'/SKILL.md'.length) },
}

export function apply(ctx) {
  ctx.skills.registerProvider(() => ({
    name: summary.provider,
    async list() {
      return [{ ...summary, rank: 600, locator: file }]
    },
    async get(candidate, { signal }) {
      if (candidate.locator !== file) return
      const raw = await readFile(file, { encoding: 'utf8', signal })
      return { ...summary, content: raw.replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, '') }
    },
  }))
}
