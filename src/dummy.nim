import components

let systemStats*: seq[Stat] = @[
  ("Operating System", "Fedora Linux 45"),
  ("Kernel", "6.18.2"),
  ("Hostname", "fedora"),
  ("Architecture", "x86_64"),
  ("Manufacturer", "Dell"),
  ("Device", "Latitude 7390"),
  ("Uptime", "3h 21m 45s")
]

let cpuStats*: seq[Stat] = @[
  ("Model", "Intel Core i7-8650U"),
  ("Physical Cores", "4"),
  ("Logical Processors", "8"),
  ("Base Frequency", "1.90 GHz"),
  ("Current Frequency", "2.45 GHz"),
  ("Cache", "8 MiB"),
  ("Utilisation", "15.32%")
]

let memoryStats*: seq[Stat] = @[
  ("Total", "15.48 GiB"),
  ("Available", "11.23 GiB"),
  ("Used", "4.25 GiB"),
  ("Cached", "2.43 GiB"),
  ("Swap Total", "8.00 GiB"),
  ("Swap Used", "0.12 GiB"),
  ("Utilisation", "27.45%")
]
