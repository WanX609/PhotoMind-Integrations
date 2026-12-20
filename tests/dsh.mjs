import assert from 'node:assert/strict'
import { existsSync } from 'node:fs'
import { join } from 'node:path'
import * as plugin from '../plugins/dsh/index.js'

let provider
plugin.apply({ skills: { registerProvider(factory) { provider = factory() } } })
const [row] = await provider.list()
assert.equal(row.name, 'photomind')
assert.equal(row.content, undefined)
assert.equal(row.invocation.modelInvocable, true)
assert.equal(await provider.get({ locator: 'other' }, {}), undefined)
const loaded = await provider.get(row, {})
assert.match(loaded.content, /--agent "DSH"/)
assert.doesNotMatch(loaded.content, /^---/)
assert.ok(existsSync(join(loaded.resourceBase.path, 'discover.ps1')))
await assert.rejects(provider.get(row, { signal: AbortSignal.abort() }), { name: 'AbortError' })
console.log('DSH catalog, resources, lazy load and cancellation passed')
