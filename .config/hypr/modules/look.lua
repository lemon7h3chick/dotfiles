hl.config({
  general = {
    gaps_in     = 4,
    gaps_out    = 8,
    border_size = 2,
    layout      = "dwindle",
    col         = {
      active_border   = "rgba(89b4faff)",
      inactive_border = "rgba(595959aa)"
    },
 },

  decoration = {
    dim_inactive = true,
    dim_strength = 0.20,
    rounding     = 8,
    blur         = { enabled = false },
    shadow       = { enabled = false },
  },

  animations = { enabled = true },  
  dwindle    = { preserve_split = true },
})
