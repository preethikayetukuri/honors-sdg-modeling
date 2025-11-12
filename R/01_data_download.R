indicators <- c(
  # Coverage-heavy core set
  population_total     = "SP.POP.TOTL",          # SDG 11/17 context
  gdp_per_capita       = "NY.GDP.PCAP.KD",       # SDG 8
  urban_pop_share      = "SP.URB.TOTL.IN.ZS",    # SDG 11
  primary_enrollment   = "SE.PRM.ENRR",          # SDG 4
  access_electricity   = "EG.ELC.ACCS.ZS",       # SDG 7
  renewable_energy     = "EG.FEC.RNEW.ZS",       # SDG 7
  internet_users       = "IT.NET.USER.ZS",       # SDG 9
  gini_index           = "SI.POV.GINI",          # SDG 10
  under5_mortality     = "SH.DYN.MORT",          # SDG 3
  forest_area_share    = "AG.LND.FRST.ZS"        # SDG 15
  # (Temporarily omit EN.ATM.CO2E.PC; we can re-add later or use EN.ATM.CO2E.KT)
)
