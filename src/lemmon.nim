import reader
import std/[os, strformat]

when isMainModule:
  echo("Hello, World!")
  let cpu = readCpuInfo()
  cpu.displayCpuInfo()

  let snapshotA = readCpuSnapshot()
  os.sleep(1000)
  let snapshotB = readCpuSnapshot()

  let cpuUsagePercent = cpuUsage(snapshotA, snapshotB)

  echo fmt "{cpuUsagePercent:.2f}%"
