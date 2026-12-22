'use strict';

/** Paper noises for the game, synthesised so there is nothing to download. Silent until the game starts. */
const Sound = (() => {
  let context = null;
  let on = Memory.read('sound', true);

  function ready() {
    if (!on) return null;
    try {
      context ??= new AudioContext();
    } catch {
      return null;
    }
    if (context.state === 'suspended') context.resume();
    return context;
  }

  let hiss = null;
  function noise(audio, { from, to, duration, volume, delay = 0, sharp = 0.9 }) {
    if (!hiss) {
      hiss = audio.createBuffer(1, audio.sampleRate, audio.sampleRate);
      const samples = hiss.getChannelData(0);
      for (let i = 0; i < samples.length; i++) samples[i] = Math.random() * 2 - 1;
    }
    const start = audio.currentTime + delay;
    const source = audio.createBufferSource();
    const filter = audio.createBiquadFilter();
    const gain = audio.createGain();
    source.buffer = hiss;
    filter.type = 'bandpass';
    filter.Q.value = sharp;
    filter.frequency.setValueAtTime(from, start);
    filter.frequency.exponentialRampToValueAtTime(to, start + duration);
    gain.gain.setValueAtTime(0.0001, start);
    gain.gain.exponentialRampToValueAtTime(volume, start + duration * 0.25);
    gain.gain.exponentialRampToValueAtTime(0.0001, start + duration);
    source.connect(filter).connect(gain).connect(audio.destination);
    source.start(start, Math.random() * 0.5, duration + 0.05);
  }

  function tone(audio, { from, to = from, duration, volume, delay = 0, type = 'sine' }) {
    const start = audio.currentTime + delay;
    const source = audio.createOscillator();
    const gain = audio.createGain();
    source.type = type;
    source.frequency.setValueAtTime(from, start);
    source.frequency.exponentialRampToValueAtTime(to, start + duration);
    gain.gain.setValueAtTime(volume, start);
    gain.gain.exponentialRampToValueAtTime(0.0001, start + duration);
    source.connect(gain).connect(audio.destination);
    source.start(start);
    source.stop(start + duration + 0.02);
  }

  const play = (compose) => () => {
    const audio = ready();
    if (audio) compose(audio);
  };

  return {
    get on() { return on; },
    toggle() {
      on = !on;
      Memory.write('sound', on);
      return on;
    },
    swish: play((audio) => noise(audio, { from: 700, to: 3600, duration: 0.2, volume: 0.2 })),
    filed: play((audio) => {
      tone(audio, { from: 170, to: 60, duration: 0.14, volume: 0.34, delay: 0.1 });
      tone(audio, { from: 880, to: 1180, duration: 0.09, volume: 0.05, delay: 0.12, type: 'triangle' });
    }),
    wrong: play((audio) => {
      tone(audio, { from: 150, to: 48, duration: 0.24, volume: 0.42 });
      tone(audio, { from: 210, to: 150, duration: 0.2, volume: 0.05, type: 'square' });
    }),
    crumple: play((audio) => {
      for (let i = 0; i < 7; i++) noise(audio, { from: 1500 + Math.random() * 2500, to: 900, duration: 0.05, volume: 0.16, delay: i * 0.034 * (0.7 + Math.random() * 0.6), sharp: 1.6 });
    }),
    tap: play((audio) => tone(audio, { from: 320, to: 190, duration: 0.08, volume: 0.2, type: 'triangle' })),
    level: play((audio) => [523, 659, 784].forEach((from, i) => tone(audio, { from, duration: 0.12, volume: 0.07, delay: i * 0.07, type: 'triangle' }))),
    over: play((audio) => {
      for (let i = 0; i < 9; i++) noise(audio, { from: 2600, to: 2100, duration: 0.045, volume: 0.07, delay: i * 0.075, sharp: 5 });
    }),
  };
})();
