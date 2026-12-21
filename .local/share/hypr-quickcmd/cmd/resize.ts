import { run } from '../lib/cmd.ts'

const matcher = /^resize (?:(?<mode>[0-9]+)p|(?<w>[0-9]+) (?<h>[0-9]+))$/

export async function resizeActiveWindow(commandLine: string): Promise<void> {
  const match = commandLine.match(matcher)
  if (match === null || !match.groups) {
    throw new Error(`syntax: resize (<height>p | <width> <height>)`)
  }

  let w: number, h: number
  if (match.groups.mode) {
    [w, h] = [Math.round(Number(match.groups.mode) * (16 / 9)), Number(match.groups.mode)]
  } else if (match.groups.w && match.groups.h) {
    [w, h] = [Number(match.groups.w), Number(match.groups.h)]
  } else {
    throw new Error(`syntax: resize (<height>p | <width> <height>)`)
  }

  await run('hyprctl', ['dispatch', `hl.dsp.window.resize({ x=${w}, y=${h} })`])
}
