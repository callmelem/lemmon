import std/strformat
import std/strutils


# MEMORY
type
  MemoryInfo* = object
    total*: int
    available*: int

proc used*(mem: MemoryInfo): int =
  return mem.total - mem.available

proc percentage*(mem: MemoryInfo): float =
  if mem.total == 0:
    return 0.0
  return mem.used / mem.total * 100

proc kbToGb(kb: int): float =
  return (kb / 1024) / 1024

proc displayMemoryCli*(mem: MemoryInfo) =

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
