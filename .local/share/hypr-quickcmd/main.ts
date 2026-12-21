#!/usr/bin/env node

/* eslint-disable sort-imports */

import type { ExecException } from 'node:child_process'
import { run } from './lib/cmd.ts'

import { createNamedWorkspace, moveToNamedWorkspace } from './cmd/workspace.ts'
import { resizeActiveWindow } from './cmd/resize.ts'

const commands: Record<string, (commandLine: string) => Promise<void>> = {
  move: moveToNamedWorkspace,
  resize: resizeActiveWindow,
  ws: createNamedWorkspace,
}

async function runRofiPrompt(): Promise<string> {
  return await run('rofi', ['-dmenu', '-p', 'Command', '-theme-str', 'listview { enabled: false; }'])
}

async function main(): Promise<void> {
  let commandLine: string
  try {
    commandLine = await runRofiPrompt()
  } catch (err) {
    if ((err as ExecException).code === 1) {
      return
    }

    throw err
  }
  const command = commandLine.split(' ')[0]

  if (!Object.hasOwn(commands, command)) {
    throw new Error(`unknown command "${command}"`)
  }

  await commands[command](commandLine)
}

main().catch(err => {
  console.error(`[FATAL] ${err}`)
  process.exitCode = 1
})
