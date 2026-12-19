hl.config({
  general = {
    gaps_in     = 4,
    gaps_out    = 8,
    border_size = 2,
    layout      = "dwindle",
    col         = {
      active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    },
  },

  decoration = {
    rounding = 8,
    blur     = { enabled = false },
    shadow   = { enabled = false },
  },

  animations = { enabled = true },  
  dwindle    = { preserve_split = true },
})
