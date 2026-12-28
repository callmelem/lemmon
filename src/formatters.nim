import std/strformat
import reader
import components


proc toStats*(mem: MemoryInfo): seq[Stat] =
  result.add(("Total", fmt "{mem.total.kibToGib():.2f} GiB"))
  result.add(("Available", fmt "{mem.available.kibToGib():.2f} GiB"))
  result.add(("Used", fmt "{mem.usedMem().kibToGib():.2f} GiB"))
  result.add(("Cached", fmt "{mem.cached.kibToGib():.2f} GiB"))
  result.add(("Swap Total", fmt "{mem.swapTotal.kibToGib():.2f} GiB"))
  result.add(("Swap Used", fmt "{mem.usedSwap().kibToGib():.2f} GiB"))
  result.add(("Swap Utilisation", fmt "{mem.swapPercentage():.2f}%"))
  result.add(("Memory Utilisation", fmt "{mem.memPercentage():.2f}%"))


proc toStats*(cpu: CpuInfo, frequency: float, utilisation: float): seq[Stat] =
  result.add(("Model", cpu.model))
  result.add(("Physical Cores", fmt "{cpu.cores}"))
  result.add(("Logical Processors", fmt "{cpu.logicalProcessors}"))
  result.add(("Base Frequency", fmt "{cpu.baseFrequencyKHz.khzToghz():.2f} GHz"))
  result.add(("Current Frequency", fmt "{frequency.mhzToghz:.2f} GHz"))
  result.add(("Cache", fmt "{cpu.cacheKib / 1024:.2f} MiB"))

  result.add(("Utilisation", fmt "{utilisation:.2f}%"))

proc toStats*(sys: SystemInfo, uptime: int): seq[Stat] =
  result.add(("Operating System", sys.operatingSystem))
  result.add(("Kernel", sys.kernel))
  result.add(("Architecture", sys.architecture))
  result.add(("Manufacturer", sys.manufacturer))
  result.add(("Device", sys.device))
  result.add(("Hostname", sys.hostname))
  result.add(("Uptime", uptime.formatUptime()))


when isMainModule:
  let memory = readMemoryInfo()
  for stat in memory.toStats():
    echo stat
