import { run, runToJSON } from '../lib/cmd.ts'

const createMatcher = /^ws (?<wsName>[a-z]+)$/
const moveMatcher = /^move (?<wsName>[a-z]+)$/

const minWsId = 50000
const maxWsId = 60000

type Workspace = {
  id?: number
  name?: string
}

async function getOrGenerateWorkspaceId(name: string): Promise<number> {
  const workspaces = await runToJSON<Workspace[]>('hyprctl', ['workspaces', '-j'])

  const ws = workspaces
    .find(ws => ws.name === name)
  if (ws?.id !== undefined) {
    // We found a WS, return its id
    return ws.id
  }

  // No workspace found, get the highest present id in range and add one
  return Math.max(minWsId, ...workspaces
    .filter(ws => ws.id !== undefined && ws.id > minWsId && ws.id < maxWsId)
    .map(ws => ws.id!)) + 1
}

export async function createNamedWorkspace(commandLine: string): Promise<void> {
  const match = commandLine.match(createMatcher)
  if (!match || !match.groups || !match.groups.wsName) {
    throw new Error(`syntax: ws <namespace>`)
  }

  const myid = await getOrGenerateWorkspaceId(match.groups.wsName)
  await run('hyprctl', [
    '--batch', [
      `dispatch hl.dsp.focus({ workspace="${myid}" })`,
      `dispatch hl.dsp.workspace.rename({ workspace="${myid}", name="${match.groups.wsName}" })`,
    ].join(';'),
  ])
}

export async function moveToNamedWorkspace(commandLine: string): Promise<void> {
  const match = commandLine.match(moveMatcher)
  if (!match || !match.groups || !match.groups.wsName) {
    throw new Error(`syntax: move <namespace>`)
  }

  const myid = await getOrGenerateWorkspaceId(match.groups.wsName)
  await run('hyprctl', [
    '--batch', [
      `dispatch hl.dsp.window.move({ workspace="${myid}", follow=true })`,
      `dispatch hl.dsp.workspace.rename({ workspace="${myid}", name="${match.groups.wsName}" })`,
    ].join(';'),
  ])
}
