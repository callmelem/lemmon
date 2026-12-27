import owlkettle

type
  Stat* = tuple[label: string, value: string]

  Page* = enum
    SystemPage
    CpuPage
    MemoryPage

proc infoCard*(title: string, stats: seq[Stat]): Widget =
  result = gui:
    Box:
      orient = OrientY
      spacing = 8
      margin = 10
      style = StyleClass("info-card")
      Label {.expand: false.}:
        text = title
        style = StyleClass("card-title")

      for (label, value) in stats:
        Box {.expand: false.}:
          orient = OrientX
          spacing = 30
          Label:
            text = label
            xAlign = 0.0
            style = StyleClass("stat-label")
          Label:
            text = value
            xAlign = 1.0
            style = StyleClass("stat-value")

proc menu*(onSelect: proc(page: Page)): Widget =
  result = gui:
    Grid:
      homogeneous = true
      style = StyleClass("menu-style")
      Button {.x: 0, y: 0, hExpand: true.}:
        text = "SYS"
        style = StyleClass("menu-button")
        proc clicked() =
          onSelect(SystemPage)

      Button {.x: 1, y: 0, hExpand: true.}:
        text = "CPU"
        style = StyleClass("menu-button")
        proc clicked() =
          onSelect(CpuPage)

      Button {.x: 2, y: 0, hExpand: true.}:
        text = "MEM"
        style = StyleClass("menu-button")
        proc clicked() =
          onSelect(MemoryPage)
