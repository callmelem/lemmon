import std/[strformat, strutils, osproc]


# MEMORY ------------------------------------------------------
type
  MemoryInfo* = object
    total*: int
    available*: int
    cached*: int
    swapTotal*: int
    swapFree*: int

  MemoryField = enum
    MemTotal
    MemAvailable
    MemCached
    MemSwapTotal
    MemSwapFree


proc usedMem*(mem: MemoryInfo): int =
  return mem.total - mem.available

proc usedSwap*(mem: MemoryInfo): int =
  return mem.swapTotal - mem.swapFree

proc memPercentage*(mem: MemoryInfo): float =
  if mem.total == 0:
    return 0.0
  return mem.usedMem() / mem.total * 100

proc swapPercentage*(mem: MemoryInfo): float =
  if mem.swapTotal == 0:
    return 0.0
  return mem.usedSwap() / mem.swapTotal * 100

proc kibToGib*(kb: int): float =
  return (kb / 1024) / 1024

proc readMemoryInfo*(): MemoryInfo =
  const required = {low(MemoryField)..high(MemoryField)}

  var found: set[MemoryField]

  for line in lines("/proc/meminfo"):
    let splitLine = line.splitWhitespace()
    if splitLine.len < 2:
      continue
    case splitLine[0]:
    of "MemTotal:":
      result.total = splitLine[1].parseInt()
      found.incl(MemTotal)
    of "MemAvailable:":
      result.available = splitLine[1].parseInt()
      found.incl(MemAvailable)
    of "Cached:":
      result.cached = splitLine[1].parseInt()
      found.incl(MemCached)
    of "SwapTotal:":
      result.swapTotal = splitLine[1].parseInt()
      found.incl(MemSwapTotal)
    of "SwapFree:":
      result.swapFree = splitLine[1].parseInt()
      found.incl(MemSwapFree)
    else:
      continue
    if required == found:
      return result
  let missing = required - found
  raise newException(ValueError, fmt "Missing required memory fields: {missing}")


#CPU -------------------------------------------------------------

type
  CpuInfo* = object
    model*: string
    cores*: int
    logicalProcessors*: int
    cacheKib*: int
    baseFrequencyKHz*: int

  CpuSnapshot* = object
    total*: int64
    idle*: int64

  CpuField = enum
    ModelName
    Cores
    LogicalProcessors
    Cache


proc readCpuInfo*(): CpuInfo =
  var found: set[CpuField]
  const required = {low(CpuField)..high(CpuField)}

  result.baseFrequencyKHz = readFile("/sys/devices/system/cpu/cpu0/cpufreq/base_frequency").strip().parseInt()

  for line in lines("/proc/cpuinfo"):
    let splitLine = line.split(":")
    if splitLine.len < 2:
      continue

    case splitLine[0].strip():
    of "model name":
      result.model = splitLine[1].strip
      found.incl(ModelName)

    of "cpu cores":
      result.cores = splitLine[1].strip().parseInt()
      found.incl(Cores)

    of "siblings":
      result.logicalProcessors = splitLine[1].strip().parseInt()
      found.incl(LogicalProcessors)

    of "cache size":
      let parts = splitLine[1].splitWhitespace()
      if parts.len < 2:
        continue
      result.cacheKib = parts[0].parseInt()
      found.incl(Cache)

    else:
      continue
    if required == found:
      return result
  let missing = required - found
  raise newException(ValueError, fmt "missing required fields: {missing}")



proc readCpuSnapshot*(): CpuSnapshot =
  for line in lines("/proc/stat"):
    let splitLine = line.splitWhitespace()
    if splitLine.len < 9:
      continue
    if splitLine[0] == "cpu":
      for chunk in splitLine[1..8]:
        result.total += chunk.parseInt()
      result.idle = splitLine[4].parseInt() + splitLine[5].parseInt()
      return result

  raise newException(ValueError, "Can't find cpu line")

proc cpuUsage*(previous, current: CpuSnapshot): float =
  let totalDifference = current.total - previous.total
  let idleDifference = current.idle - previous.idle
  let busyDifference = totalDifference - idleDifference

  if totalDifference == 0:
    return 0.0

  return busyDifference / totalDifference * 100

proc readCpuFrequency*(): float =
  var total: float = 0
  var count: int  = 0
  for line in lines("/proc/cpuinfo"):
    let splitLine = line.split(":")
    if splitLine.len < 2:
      continue
    if splitLine[0].strip() == "cpu MHz":
      total += splitLine[1].strip().parseFloat()
      count += 1

  if count == 0:
    return 0.0
  result = total / count.float

proc khzToghz*(speedKHz: int): float =
  return speedKHz / 1000000

proc mhzToghz*(speedMHz: float): float =
  return speedMHz / 1000



  #SYSTEM INFO --------------------------------------------------

type
  SystemInfo* = object
    operatingSystem*: string
    kernel*: string
    architecture*: string
    manufacturer*: string
    device*: string
    hostname*: string

proc readSystemInfo*(): SystemInfo =
  for line in lines("/etc/os-release"):
    let splitLine = line.split("=", maxsplit = 1)
    if splitline.len < 2:
      continue
    if splitLine[0] == "PRETTY_NAME":
      result.operatingSystem = splitLine[1].strip(chars = {'"'})
      break

  result.kernel = readFile("/proc/sys/kernel/osrelease").strip()
  result.architecture = execProcess("uname -m").strip()
  result.manufacturer = readFile("/sys/class/dmi/id/sys_vendor").strip()
  result.device = readFile("/sys/class/dmi/id/product_name").strip()
  result.hostname = readFile("/proc/sys/kernel/hostname").strip()






proc readUptime*(): int =
  let contents = readFile("/proc/uptime")
  result = contents.splitWhitespace()[0].parseFloat().int()

proc formatUptime*(uptime: int): string =
  var remaining = uptime
  let days = uptime div 86400
  remaining = uptime mod 86400
  let hours = remaining div 3600
  remaining = remaining mod 3600
  let minutes = remaining div 60
  let seconds = remaining mod 60

  fmt "{days} days, {hours} hrs, {minutes} mins, {seconds} sec"
