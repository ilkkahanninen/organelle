import("stdfaust.lib");

freq = hslider("freq", 440, 20, 2000, 1) : si.smoo;
gain = hslider("gain", 0.5, 0, 1, 0.001) : si.smoo;
gate = button("gate");
cutoff = hslider("cutoff", 1200, 20, 12000, 1) : si.smoo;
resonance = hslider("resonance", 0.3, 0, 1, 0.001) : si.smoo;
mod = hslider("mod", 0.0, 0, 1, 0.001) : si.smoo;
shape = hslider("shape", 0.5, 0, 1, 0.001) : si.smoo;

osc = os.osc(freq * (1 + mod * 0.1));
env = en.adsr(0.01, 0.08, 0.8, 0.15, gate);
filtered = osc * env : fi.lowpass(1, cutoff);
output = filtered * gain;
process = output <: _,_;
