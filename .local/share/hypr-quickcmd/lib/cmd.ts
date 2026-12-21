import { execFile as execFileCB } from 'node:child_process'
import { promisify } from 'node:util'

const execFile = promisify(execFileCB)

export async function run(cmd: string, args: string[]): Promise<string> {
  const { stdout } = await execFile(cmd, args)
  return stdout.trim()
}

export async function runToJSON<T>(cmd: string, args: string[]): Promise<T> {
  const stdout = await run(cmd, args)
  return JSON.parse(stdout) as T
}
