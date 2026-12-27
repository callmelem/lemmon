import reader
import std/[os, strformat, terminal]

proc clearTerminal() =
  setCursorPos(0, 0)

when isMainModule:

  let cpu = readCpuInfo()
  var snapshotA = readCpuSnapshot()
  let hostname = readHostname()
  eraseScreen()
  while true:
    os.sleep(1000)
    let snapshotB = readCpuSnapshot()
    let cpuUsagePercent = cpuUsage(snapshotA, snapshotB)
    clearTerminal()
    echo """
  ============LEM-MON==========="""
    displayCpuInfo(cpu)
    echo fmt "  CPU UTILISATION -> {cpuUsagePercent:.2f}%"
    displayMemoryInfo(readMemoryInfo())
    readUptime().displayUptime()
    echo fmt """
  -------------------------------
  Operating System -> {hostname}
  ==============================="""

    stdout.flushFile()
    snapshotA = snapshotB
