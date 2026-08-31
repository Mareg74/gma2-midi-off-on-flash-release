--[[
  midi_off_on_flash.lua
  grandMA2 onPC — Flash executor → MIDI Note On / Note Off (notes distinctes)

  Surveille des exécuteurs Flash. À l'appui : Note On.
  Au relâchement : Note Off d'une autre note (pour déclencher / stopper
  un clip Resolume Arena, en parallèle des strobes GMA2).

  Usage:
    Call / clic sur le plugin pour démarrer
    Off Plugin (cleanup) pour arrêter
]]

------------------------------------------------------------
-- CONFIG — modifie uniquement cette section
-- Voir README.md pour le détail de chaque paramètre
------------------------------------------------------------
local CONFIG = {
  -- Intervalle entre deux lectures (secondes). Défaut 0.03 ≈ 33 Hz.
  -- Plus bas = Flash plus nerveux, un peu plus de charge CPU.
  poll_interval = 0.03,

  -- Messages jaunes dans la cmdline à chaque appui / relâche.
  debug = false,

  -- Une entrée = un exécuteur Flash → une paire de notes MIDI.
  -- Champs :
  --   executor      : page.exec (ex. "1.201") ou "Executor 1.201"
  --   midi_channel  : canal MIDI 1–16
  --   note_on       : note MIDI 0–127 envoyée en Note On à l'appui
  --   velocity_on   : vélocité Note On (défaut 127)
  --   note_off      : note MIDI 0–127 envoyée au relâchement (peut être ≠ note_on)
  --   velocity_off  : vélocité au relâchement (0 = Note Off MIDI, défaut 0)
  -- Ajoute / commente / supprime des lignes, puis store + relance le plugin.
  mappings = {
    -- { executor = "1.201", midi_channel = 1, note_on = 36, note_off = 37 },
  },
}

------------------------------------------------------------
-- Internals
------------------------------------------------------------
local enabled = false
local last_on = {}

local function clamp(n, lo, hi)
  n = tonumber(n)
  if not n then
    return nil
  end
  if n < lo then
    return lo
  elseif n > hi then
    return hi
  end
  return n
end

local function normalize_executor(raw)
  if not raw then
    return nil
  end
  local s = tostring(raw)
  s = string.gsub(s, "^[Ee]xecutor%s+", "")
  s = string.gsub(s, "^[Ee]xec%s+", "")
  s = string.gsub(s, "%s+", "")
  if s == "" then
    return nil
  end
  return s
end

local function send_midi_note(channel, note, velocity)
  gma.cmd(string.format("MidiNote %d.%d %d", channel, note, velocity))
end

local function is_executor_on(exec)
  local h = gma.show.getobj.handle("Executor " .. exec .. " Cue")
  if not h then
    return false
  end
  return gma.show.getobj.class(h) == "CMD_CUE"
end

local function mapping_ok(map, exec)
  local ch = clamp(map.midi_channel, 1, 16)
  local note_on = clamp(map.note_on, 0, 127)
  local note_off = clamp(map.note_off, 0, 127)
  if not exec or not ch or not note_on or not note_off then
    return nil
  end
  return {
    executor = exec,
    midi_channel = ch,
    note_on = note_on,
    note_off = note_off,
    velocity_on = clamp(map.velocity_on or 127, 0, 127),
    velocity_off = clamp(map.velocity_off or 0, 0, 127),
  }
end

local function start()
  if #CONFIG.mappings == 0 then
    gma.echo("midi_off_on_flash: CONFIG.mappings is empty — nothing to do")
    return
  end

  local maps = {}
  for i, raw in ipairs(CONFIG.mappings) do
    local exec = normalize_executor(raw.executor)
    local map = mapping_ok(raw, exec)
    if map then
      maps[#maps + 1] = map
      last_on[#maps] = is_executor_on(map.executor)
      if last_on[#maps] then
        gma.echo(string.format(
          "midi_off_on_flash: executor %s already On at start — waiting for release",
          map.executor
        ))
      end
    else
      gma.echo(string.format(
        "midi_off_on_flash: invalid mapping #%d (executor='%s')",
        i,
        tostring(raw.executor)
      ))
    end
  end

  if #maps == 0 then
    gma.echo("midi_off_on_flash: no valid mapping — nothing to do")
    return
  end

  enabled = true
  gma.echo(string.format(
    "midi_off_on_flash: started (%d mapping(s), poll=%.3fs)",
    #maps,
    CONFIG.poll_interval
  ))

  while enabled do
    for i, map in ipairs(maps) do
      local on = is_executor_on(map.executor)
      if on ~= last_on[i] then
        if on then
          send_midi_note(map.midi_channel, map.note_on, map.velocity_on)
          if CONFIG.debug then
            gma.feedback(string.format(
              "midi_off_on_flash: %s PRESS  NoteOn  %d.%d vel %d",
              map.executor,
              map.midi_channel,
              map.note_on,
              map.velocity_on
            ))
          end
        else
          send_midi_note(map.midi_channel, map.note_off, map.velocity_off)
          if CONFIG.debug then
            gma.feedback(string.format(
              "midi_off_on_flash: %s RELEASE NoteOff %d.%d vel %d",
              map.executor,
              map.midi_channel,
              map.note_off,
              map.velocity_off
            ))
          end
        end
        last_on[i] = on
      end
    end
    gma.sleep(CONFIG.poll_interval)
  end
end

local function stop()
  enabled = false
  gma.echo("midi_off_on_flash: stopped")
end

return start, stop
