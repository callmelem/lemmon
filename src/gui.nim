import owlkettle
import dummy
import components

const css = staticRead("style.css")
viewable App:
  activePage: Page = SystemPage

method view(app: AppState): Widget =
  proc handleSelection(page: Page) =
    app.activePage = page
    echo "selected page -> ", page

  result = gui:
    Window:
      title = "Component Preview"
      defaultSize = (350, -1)

      Box:
        orient = OrientY

        insert(menu(handleSelection))

        case app.activePage
        of SystemPage:
          insert(infoCard("System", systemStats))

        of CpuPage:
          insert(infoCard("CPU", cpuStats))

        of MemoryPage:
          insert(infoCard("Memory", memoryStats))
proc runGui*() =
  brew(gui(App()), stylesheets = [newStylesheet(css)])

when isMainModule:
  runGui()
