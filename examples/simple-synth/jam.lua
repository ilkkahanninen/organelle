local controls = {cutoff = 1200, resonance = 0.25, mod = 0.0, shape = 0.5}

function init(jam)
  jam.bpm = 110
  jam.tpb = 120
  held = {}
end

function notein(jam, note, velocity)
  if velocity > 0 then
    held[note] = velocity
    jam.noteout(note, velocity)
  else
    held[note] = nil
    jam.noteout(note, 0)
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
  if next(held) and jam.every(1/8) then
    for note, velocity in pairs(held) do
      jam.noteout(note, velocity, 1/8)
      break
    end
  end
end
