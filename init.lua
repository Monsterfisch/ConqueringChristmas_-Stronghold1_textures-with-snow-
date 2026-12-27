-- Snowfall for Map Weather (preset format: the Map Weather README).
-- Flakes are white dots in three depths; near ones are bigger, softer, faster and sway more.
-- The snow drifts at random between eight strengths, from none to a storm with gusts, eddies and
-- brief updrafts. In peace it stays mostly at half or less, with snow-free spells and now and
-- then a heavier one. Enemy lords attacking the player tilt the drift: the more of them, the more
-- likely and the longer the heavy snow, but it still eases off at times. Density and wind vary
-- slightly across the map.
-- Low ground fog gathers in still, freezing weather and in light snow; snow clouds drift over
-- the map when zoomed out, grey and thick in heavy snow, a few high ones on clear days.
-- Speeds, wind, gust and turbulence are pixels per 1/60 s; dwell, fade and linger times are seconds.
local DIR = "ucp/plugins/ConqueringChristmas/weather/"

-- at night (Map Weather's experimental night): buildings lit in 3D, with their own few lights where
-- somebody is home or at work or on the walls, and the shapes of walls, goods, rocks and plants
local NIGHT = { models = DIR .. "night/buildings.depth", sprites = DIR .. "night/small.sprites" }

local SNOW = {
  night = NIGHT,
  -- on calm nights now and then an owl (made for these packs, see weather/sounds/CREDITS.md)
  sounds = {
    { name = "owl", file = { DIR .. "sounds/owl1.wav", DIR .. "sounds/owl2.wav" }, volume = 0.7, time = "night",
      zoom = { 0.6, 2 }, far = 0.15 },
  },
  particles = {
    color = { 255, 255, 255 },
    per = 150,
    max = 16384,
    layers = {
      { share = 40, size = { 1.6, 2.2 }, speed = { 0.45, 0.7 }, alpha = 0.9, sway = 1, swayTime = 5, wind = 0.6, depth = 0.85 },
      { share = 38, size = { 2.8, 3.8 }, speed = { 0.85, 1.2 }, alpha = 1, sway = 1, swayTime = 4, wind = 0.8, soft = 0.35, depth = 0.85 },
      { share = 22, size = { 4.5, 6.5 }, speed = { 1.4, 2.0 }, alpha = 1, sway = 2, swayTime = 3.5, wind = 1, soft = 0.45, depth = 0.85 },
    },
  },
  sheets = {
    -- cloud shadows: dark patches on the snow that drift with the wind on clear days
    { name = "shadows", image = DIR .. "clouds.tga", color = { 20, 28, 50 }, alpha = 0.2, cover = 1.5,
      texel = 9, depth = 1, wind = 1 },
    -- ground fog in three layers: a soft base, long wisps drifting one way and small patches
    -- another; thick on and around rivers, marsh and moats, none on high ground
    { name = "fog", image = DIR .. "fog.tga", color = { 222, 228, 238 }, alpha = 0.38, texel = 3,
      depth = 1, wind = 0.3, drift = { 0.15, 0.05 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    { name = "fogWisps", image = DIR .. "fog2.tga", color = { 222, 228, 238 }, alpha = 0.34, texel = 5,
      depth = 1, wind = 0.5, drift = { -0.12, 0.03 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    { name = "fogPatches", image = DIR .. "fog3.tga", color = { 222, 228, 238 }, alpha = 0.28, texel = 2,
      depth = 1, wind = 0.2, drift = { 0.06, -0.1 },
      terrain = { wet = 1.6, near = 6, high = { 40, 90 } } },
    -- snow clouds: white and thin on clear days, heavy grey in a blizzard; zooming in they swell and
    -- fade as the view sinks through them
    { name = "cloudsLow", image = DIR .. "clouds.tga", color = { 240, 243, 248 }, dark = { 112, 118, 132 },
      alpha = 0.5, cover = 2.5, texel = 6, wind = 1, zoom = { 0.5, 1 } },
    { name = "cloudsHigh", image = DIR .. "clouds.tga", color = { 250, 251, 254 }, dark = { 140, 146, 160 },
      alpha = 0.45, cover = 2.5, texel = 10, wind = 1.5, zoom = { 0.4, 0.9 } },
  },
  -- drawn and timed as Map Weather 1.0.1 to 1.0.3 did
  draw = "screen", blend = "dither", timing = "game", pause = "wait", windTurn = "round", newGame = "fresh",
  states = {
    -- clear and cold: a few high clouds, no fog
    { name = "none", density = 0, speed = 0.85, wind = 0.1, dwell = { 150, 400 }, fade = { 15, 30 },
      sheets = { shadows = 1, cloudsHigh = 0.25 }, sounds = { owl = 1 },
      next = { frost = 0.3, flurries = 0.7 } },
    -- still freezing fog: no snow, thick ground fog
    { name = "frost", density = 0, speed = 0.85, wind = 0.05, cover = 0.2, shade = 0.1, dwell = { 60, 150 },
      fade = { 20, 40 }, sheets = { fog = 1, cloudsLow = 0.4, cloudsHigh = 0.3 }, sounds = { owl = 1 },
      next = { none = 0.7, flurries = 0.3 } },
    { name = "flurries", density = 0.1, haze = 0.05, speed = 0.85, wind = 0.25, cover = 0.25, shade = 0.15,
      dwell = { 120, 300 }, fade = { 8, 15 },
      sheets = { shadows = 0.4, fog = 0.35, cloudsLow = 0.6, cloudsHigh = 0.5 }, sounds = { owl = 0.5 },
      next = { none = 0.45, frost = 0.1, light = 0.45 } },
    { name = "light", density = 0.25, haze = 0.08, speed = 0.9, wind = 0.3, cover = 0.4, shade = 0.3,
      dwell = { 150, 360 }, fade = { 10, 20 },
      sheets = { fog = 0.5, cloudsLow = 0.8, cloudsHigh = 0.7 },
      next = { none = 0.2, flurries = 0.35, steady = 0.45 } },
    { name = "steady", density = 0.42, haze = 0.12, speed = 1, size = 1.05, wind = 0.4, cover = 0.6, shade = 0.5,
      dwell = { 120, 300 }, fade = { 10, 20 },
      sheets = { fog = 0.35, cloudsLow = 1, cloudsHigh = 0.8 },
      next = { none = 0.1, flurries = 0.15, light = 0.25, thick = 0.3, heavy = 0.2 } },
    { name = "thick", density = 0.58, haze = 0.16, speed = 1.1, size = 1.1, wind = 0.5, gust = 0.5, turbulence = 0.25,
      cover = 0.75, shade = 0.65, sheets = { fog = 0.25, cloudsLow = 1, cloudsHigh = 1 },
      dwell = { 60, 150 }, fade = { 8, 15 }, next = { light = 0.15, steady = 0.4, heavy = 0.45 } },
    { name = "heavy", density = 0.72, haze = 0.2, speed = 1.15, size = 1.15, wind = 0.6, gust = 0.8, turbulence = 0.35,
      lift = 0.3, cover = 0.85, shade = 0.8, sheets = { fog = 0.2, cloudsLow = 1, cloudsHigh = 1 },
      dwell = { 60, 120 }, fade = { 8, 15 }, next = { light = 0.1, steady = 0.35, thick = 0.45, blizzard = 0.1 } },
    { name = "blizzard", density = 0.86, haze = 0.26, speed = 1.2, size = 1.2, wind = 0.75, gust = 1.2, turbulence = 0.5,
      lift = 0.6, cover = 0.95, shade = 0.9, sheets = { fog = 0.15, cloudsLow = 1, cloudsHigh = 1 },
      dwell = { 45, 90 }, fade = { 8, 12 }, next = { thick = 0.35, heavy = 0.6, storm = 0.05 } },
    { name = "storm", density = 1, haze = 0.3, speed = 1.3, size = 1.3, wind = 0.9, gust = 1.7, turbulence = 0.65, lift = 1,
      cover = 1, shade = 1, sheets = { fog = 0.1, cloudsLow = 1, cloudsHigh = 1 },
      dwell = { 45, 90 }, fade = 6, fadeOut = { 15, 20 }, next = { heavy = 0.3, blizzard = 0.7 } },
  },
  start = "flurries",
  motionStart = 0.6,
  variation = 0.15,
  pressure = { attacks = { 1.8, 2.6, 7 }, linger = { 15, 30 } },
  windChange = { 20, 40 },
  windEase = 3,
}

-- The options besides "normal" (the values above): how often the drift climbs to heavy snow and
-- storms, how strongly attacks tilt it, and how strong storm motion is.
local SNOWINESS = {
  calm = { thick = 0.15, heavy = 0.02, storm = 0.02 },
  snowy = { thick = 0.45, heavy = 0.3, storm = 0.15 },
}
local ATTACK_STORMS = { off = { 1 }, mild = { 1.4, 1.9, 3.5 }, strong = { 2.4, 3.6, 12 } }
local STORM_STRENGTH = { gentle = 0.6, wild = 1.4 }

local function state(name)
  for i = 1, #SNOW.states do
    if SNOW.states[i].name == name then return SNOW.states[i] end
  end
end

-- Takes a sheet out of the weather and out of every state.
-- The fog is three layers with their own shapes, sizes and drift, so where they overlap its
-- shape keeps changing; the wisps and patches follow the main layer's weight in every state.
for _, st in ipairs(SNOW.states) do
  if st.sheets and st.sheets.fog then
    st.sheets.fogWisps = st.sheets.fog
    st.sheets.fogPatches = st.sheets.fog
  end
end

local function dropSheet(name)
  for i = #SNOW.sheets, 1, -1 do
    if SNOW.sheets[i].name == name then table.remove(SNOW.sheets, i) end
  end
  for _, st in ipairs(SNOW.states) do
    if st.sheets then st.sheets[name] = nil end
  end
end

local function configure(config)
  local snowiness = SNOWINESS[config.snowiness]
  if snowiness then
    state("steady").next.thick = snowiness.thick
    state("steady").next.heavy = snowiness.heavy
    state("blizzard").next.storm = snowiness.storm
  end
  SNOW.pressure.attacks = ATTACK_STORMS[config.attackStorms] or SNOW.pressure.attacks
  if config.fog == false then
    dropSheet("fog")
    dropSheet("fogWisps")
    dropSheet("fogPatches")
  end
  if config.clouds == false then
    dropSheet("shadows")
    dropSheet("cloudsLow")
    dropSheet("cloudsHigh")
  end
  local strength = STORM_STRENGTH[config.stormStrength] or 1
  for i = 1, #SNOW.states do
    local st = SNOW.states[i]
    if st.gust then st.gust = st.gust * strength end
    if st.turbulence then st.turbulence = st.turbulence * strength end
    if st.lift then st.lift = st.lift * strength > 1 and 1 or st.lift * strength end
  end
end

return {
  enable = function(self, config)
    modules.files:registerFileSource('ucp/plugins/ConqueringChristmas/resources/')
    if type(config) ~= "table" then config = {} end
    if config.snowfall ~= false then
      configure(config)
      modules["map-weather"]:setWeather(SNOW)
    end
  end,

  disable = function(self, config)

  end,
}