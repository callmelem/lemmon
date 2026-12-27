import std/strformat
import std/strutils


# MEMORY
type
  MemoryInfo* = object
    total*: int
    available*: int

  CpuInfo* = object
    model*: string
    cores*: int
    siblings*: int

  CpuSnapshot* = object
    total*: int64
    idle*: int64

proc used*(mem: MemoryInfo): int =
  return mem.total - mem.available

proc percentage*(mem: MemoryInfo): float =
  if mem.total == 0:
    return 0.0
  return mem.used / mem.total * 100

proc kbToGb(kb: int): float =
  return (kb / 1024) / 1024

proc displayMemoryInfo*(mem: MemoryInfo) =

  echo fmt """
  ------------
  MEMORY STATS
  ------------
  Total -> {kbToGb(mem.total):.2f} GB
  Available -> {kbToGb(mem.available):.2f} GB
  Used -> {kbToGb(mem.used()):.2f} GB
  Percentage Used -> {mem.percentage:.2f}%
  """


proc readMemoryInfo*(): MemoryInfo =
  var foundTotal = false
  var foundAvailable = false

  for line in lines("/proc/meminfo"):
    let splitLine = line.splitWhitespace()
    if splitLine.len < 2:
      continue
    case splitLine[0]:
    of "MemTotal:":
      result.total = splitLine[1].parseInt()
      foundTotal = true
    of "MemAvailable:":
      result.available = splitLine[1].parseInt()
      foundAvailable = true
    else:
      continue
    if foundTotal and foundAvailable:
      return result
  raise newException(ValueError, "missing required mem fields")


#CPU

proc readCpuInfo*(): CpuInfo =
  var foundModelName = false
  var foundCores = false
  var foundSiblings = false
  for line in lines("/proc/cpuinfo"):
    let splitLine = line.split(":")
    if splitLine.len < 2:
      continue

    case splitLine[0].strip():
    of "model name":
      result.model = splitLine[1].strip
      foundModelName = true

    of "cpu cores":
      result.cores = splitLine[1].strip().parseInt()
      foundCores = true

    of "siblings":
      result.siblings = splitLine[1].strip().parseInt()
      foundSiblings = true

    else:
      continue
    if foundModelName and foundCores and foundSiblings:
      return result
  raise newException(ValueError, "missing required cpuinfo fields")

proc displayCpuInfo*(cpu: CpuInfo) =
  echo fmt """
  --------
  CPU INFO
  --------
  Model -> {cpu.model}
  Cores -> {cpu.cores}
  Siblings -> {cpu.siblings}
  """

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

  #UPTIME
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


proc displayUptime*(uptime: int) =
  let formattedString = formatUptime(uptime)
  echo fmt """
  ------
  UPTIME
  ------
  Total Seconds -> {uptime}s
  {formattedString}
    """

proc readHostname*(): string =
  return readFile("/proc/sys/kernel/hostname")
