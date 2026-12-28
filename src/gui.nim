import owlkettle
import components
import reader
import formatters


const css = staticRead("style.css")
viewable App:
  activePage: Page = SystemPage
  memory: MemoryInfo
  timerStarted: bool = false
  cpu: CpuInfo
  previousSnapshot: CpuSnapshot
  cpuUtilisation: float
  cpuFrequency: float
  systemInfo: SystemInfo
  uptime: int

method view(app: AppState): Widget =
  proc handleSelection(page: Page) =
    app.activePage = page

  if not app.timerStarted:
    app.timerStarted = true

    proc tick(): bool =
      app.memory = readMemoryInfo()
      let snap = readCpuSnapshot()
      app.cpuUtilisation = cpuUsage(app.previousSnapshot, snap)
      app.previousSnapshot = snap
      app.cpuFrequency = readCpuFrequency()
      app.uptime = readUptime()

      discard app.redraw()
      return true
    discard addGlobalTimeout(1000, tick)

  result = gui:
    Window:
      title = "LEM-MON"
      defaultSize = (350, -1)

      Box:
        orient = OrientY

        insert(menu(handleSelection))

        case app.activePage
        of SystemPage:
          insert(infoCard("System", app.systemInfo.toStats(app.uptime)))

        of CpuPage:
          insert(infoCard("CPU", app.cpu.toStats(app.cpuFrequency, app.cpuUtilisation)))

        of MemoryPage:
          insert(infoCard("Memory", app.memory.toStats()))

proc runGui*() =
  brew(gui(App(memory = readMemoryInfo(),
    cpu = readCpuInfo(),
    previousSnapshot = readCpuSnapshot(),
    cpuFrequency = readCpuFrequency(),
    systemInfo = readSystemInfo(),
    uptime = readUptime()

  )), stylesheets = [newStylesheet(css)])

when isMainModule:
  runGui()
