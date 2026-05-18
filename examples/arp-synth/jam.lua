local controls = {cutoff = 1200, resonance = 0.3, mod = 0.0, shape = 0.5}
local held = {}
local order = {}
local index = 1

function init(jam)
  jam.bpm = 100
  jam.tpb = 120
  held = {}
  order = {}
  index = 1
end

function notein(jam, note, velocity)
  if velocity > 0 then
    held[note] = velocity
  else
    held[note] = nil
  end
  order = {}
  for n, _ in pairs(held) do
    table.insert(order, n)
  end
  table.sort(order)
  if index > #order then
    index = 1
  end
end

function msgin(jam, command, value)
  if command == "knob1" then
    controls.cutoff = 80 + (value or 0) * 11800
    jam.msgout("cutoff", controls.cutoff)
  elseif command == "knob2" then
    controls.resonance = value or 0
    jam.msgout("resonance", controls.resonance)
  elseif command == "knob3" then
    controls.mod = value or 0
    jam.msgout("mod", controls.mod)
  elseif command == "knob4" then
    controls.shape = value or 0
    jam.msgout("shape", controls.shape)
  end
end

function tick(jam)
  if #order > 0 and jam.every(1/8) then
    local note = order[index]
    local velocity = held[note]
    if note and velocity then
      jam.noteout(note, velocity, 1/16)
      index = index % #order + 1
    end
  end
end
